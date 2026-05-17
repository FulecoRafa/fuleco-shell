#Requires -RunAsAdministrator
# Creates and configures the fuleco-shell-dev Hyper-V VM.
# Run once before installing CachyOS.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File vm\create-vm.ps1

param(
    [string]$VmName   = "fuleco-shell-dev",
    [int]   $RamGB    = 8,
    [int]   $CpuCount = 4,
    [int]   $DiskGB   = 40
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$vhdxPath  = Join-Path $scriptDir "cachyos.vhdx"
$isoPath   = Join-Path $scriptDir "cachyos.iso"

# --- Hyper-V check ---
$hv = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -ErrorAction SilentlyContinue
if ((-not $hv) -or ($hv.State -ne "Enabled")) {
    Write-Error "Hyper-V is not enabled. Run as Admin: Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All"
    exit 1
}

# --- ISO check ---
if (-not (Test-Path $isoPath)) {
    Write-Error "CachyOS ISO not found at $isoPath. Run: bash vm/download-iso.sh"
    exit 1
}

# --- VHDX ---
if (Test-Path $vhdxPath) {
    Write-Host "VHDX already exists: $vhdxPath"
} else {
    New-VHD -Path $vhdxPath -SizeBytes ($DiskGB * 1GB) -Dynamic | Out-Null
    Write-Host "Created VHDX: $vhdxPath ($DiskGB GB)"
}

# --- VM ---
$existingVm = Get-VM -Name $VmName -ErrorAction SilentlyContinue
if ($existingVm) {
    Write-Host "VM '$VmName' already exists -- skipping creation."
} else {
    New-VM -Name $VmName -Generation 2 -MemoryStartupBytes ($RamGB * 1GB) -NoVHD | Out-Null
    Set-VM -Name $VmName -ProcessorCount $CpuCount -DynamicMemory:$false

    # Secure Boot must be off for Linux
    Set-VMFirmware -VMName $VmName -EnableSecureBoot Off

    # Attach disk and DVD
    Add-VMHardDiskDrive -VMName $VmName -Path $vhdxPath
    $dvd  = Add-VMDvdDrive -VMName $VmName -Path $isoPath -Passthru
    $disk = Get-VMHardDiskDrive -VMName $VmName

    # Boot from DVD first
    Set-VMFirmware -VMName $VmName -BootOrder $dvd, $disk

    # Network: Default Switch (built-in NAT, always present on Windows 11)
    $sw = Get-VMSwitch | Where-Object { $_.Name -eq "Default Switch" }
    if ($sw) {
        Add-VMNetworkAdapter -VMName $VmName -SwitchName $sw.Name
    } else {
        Write-Warning "Default Switch not found. Add a network adapter manually in Hyper-V Manager."
    }

    # Grant Hyper-V VMMS read access to the ISO (required when ISO is in user dir)
    $vmId = (Get-VM -Name $VmName).Id
    icacls $isoPath /grant "NT VIRTUAL MACHINE\$($vmId):(R)" | Out-Null

    Write-Host "VM '$VmName' created."
}

# --- Start ---
Start-VM -Name $VmName

Write-Host ""
Write-Host "VM started. Open the console to install CachyOS:"
Write-Host "  vmconnect.exe localhost '$VmName'"
Write-Host ""
Write-Host "After installation, find the VM IP with:"
Write-Host "  Get-VMNetworkAdapter -VMName '$VmName' | Select-Object IPAddresses"
Write-Host ""
Write-Host "Save the IP for sync:"
Write-Host "  `"172.x.x.x`" | Set-Content `"`$env:USERPROFILE\.config\fuleco-vm`""
