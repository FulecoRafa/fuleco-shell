# NixOS development VM on Hyper-V

This VM installs the `fuleco-shell-vm` host from the sibling `nix-config`
repository and consumes the flake exported by this repository.

## Requirements

- Windows 11 Pro/Enterprise/Education with Hyper-V enabled
- Git Bash or WSL to run the shell helpers
- Both repositories pushed to URLs accessible by the NixOS installer

Enable Hyper-V from an Administrator PowerShell and reboot if necessary:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -NoRestart
```

## Create and install

```bash
# Download the current NixOS unstable minimal ISO.
bash vm/download-iso.sh
```

```powershell
# Run from an Administrator PowerShell.
powershell -ExecutionPolicy Bypass -File vm\create-vm.ps1
vmconnect.exe localhost fuleco-shell-nixos
```

In the NixOS installer console:

```bash
nix-shell -p git
git clone https://github.com/fulecorafa/fuleco-shell /tmp/fuleco-shell-bootstrap
sudo bash /tmp/fuleco-shell-bootstrap/vm/provision.sh
```

Set `NIX_CONFIG_URL` or `FULECO_SHELL_URL` before running the provisioner when
testing forks. The provisioner asks for an explicit `/dev/sda` confirmation
before partitioning, installs `.#fuleco-shell-vm`, and never touches host disks.

After installation, eject `vm/nixos.iso` from the VM's DVD drive and reboot.
The desktop starts automatically as user `fuleco`; its initial password is
`fuleco`.

## Access and iteration

Find the guest address from PowerShell:

```powershell
Get-VMNetworkAdapter -VMName "fuleco-shell-nixos" | Select-Object IPAddresses
```

Save that address for the sync helper:

```bash
mkdir -p ~/.config
printf '%s\n' '172.x.x.x' > ~/.config/fuleco-vm
bash vm/sync.sh --restart
```

SSH is enabled. `wayvnc` is installed for cases where VMConnect cannot render
Hyprland through Hyper-V's synthetic framebuffer:

```bash
# Run inside the Hyprland session, then connect a VNC client to port 5900.
wayvnc 0.0.0.0 5900
```

The VM profile enables software rendering because Hyper-V does not expose a
normal accelerated Linux GPU. This is intended for interface testing, not
performance measurements.
