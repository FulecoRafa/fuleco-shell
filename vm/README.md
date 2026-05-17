# VM — CachyOS dev environment

Hyper-V virtual machine for iterating on the fuleco-shell configuration before deploying
to real hardware.

## Requirements

- Windows 11 with **Hyper-V enabled** (Pro/Enterprise/Education)
- Git Bash or WSL for running `.sh` scripts
- The CachyOS ISO (downloaded via `download-iso.sh`)

Enable Hyper-V if not already on (requires reboot):
```powershell
# Run as Administrator
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -NoRestart
```

## Quick start

```bash
# 1. Download CachyOS ISO (~2 GB)
bash vm/download-iso.sh

# 2. Create the Hyper-V VM (run as Administrator in PowerShell)
powershell -ExecutionPolicy Bypass -File vm\create-vm.ps1

# 3. Install CachyOS in the VM
vmconnect.exe localhost fuleco-shell-dev
# Follow the CachyOS installer. Create user: user / set a password.

# 4. Inside the VM, run the provisioner
bash ~/fuleco-shell/vm/provision.sh   # clones repo + installs everything

# 5. Reboot the VM, then start Hyprland
sudo reboot
# after reboot, log in on TTY1:
Hyprland
```

## Daily workflow

Edit files on the host, push to the VM with:

```bash
# Sync only
bash vm/sync.sh

# Sync + restart quickshell
bash vm/sync.sh --restart
```

The VM host is resolved in this order:
1. `VM_HOST` environment variable
2. `~/.config/fuleco-vm` file (put the VM's IP there)
3. `cachyos-dev.local` via mDNS (works after avahi is running in the VM)

```bash
# One-time setup: save the VM's IP
echo "172.x.x.x" > ~/.config/fuleco-vm
```

## Finding the VM's IP

After the VM boots and is connected to the Default Switch:

```powershell
Get-VMNetworkAdapter -VMName "fuleco-shell-dev" | Select-Object IPAddresses
```

Or check inside the VM with `ip addr`.

## SSH access

```bash
ssh user@cachyos-dev.local   # via mDNS (after avahi is running)
# or
ssh user@<vm-ip>
```

## Display

**VMConnect** (built-in console — always works):
```
vmconnect.exe localhost fuleco-shell-dev
```

**VNC** (full Wayland desktop — requires Hyprland running):
```bash
# Inside the VM:
wayvnc 0.0.0.0 5900

# From Windows, connect any VNC client to <vm-ip>:5900
# e.g. TigerVNC: tvnviewer <vm-ip>::5900
```

## Teardown

```powershell
# Stop VM
Stop-VM -Name "fuleco-shell-dev" -Force

# Delete VM + disk (irreversible)
Remove-VM -Name "fuleco-shell-dev" -Force
Remove-Item vm\cachyos.vhdx
```
