# VM — CachyOS test environment

QEMU/KVM virtual machine for testing the fuleco-shell on CachyOS before deploying to real hardware.

## How it works

- CachyOS runs inside QEMU with a virtio GPU (good enough for Hyprland on Wayland)
- The repo is mounted via **virtiofs** at `/home/user/fuleco-shell` inside the VM
- Edits on the host (macOS) reflect immediately — no file copy needed
- `quickshell` hot-reloads on QML changes, so the UI updates live

## Requirements (macOS host)

```bash
brew install qemu
```

QEMU on macOS uses HVF (Hypervisor.framework) for acceleration — no KVM, but fast enough.

## Quick start

```bash
# 1. Download CachyOS ISO
bash vm/download-iso.sh

# 2. Create disk image
bash vm/create-disk.sh

# 3. Boot installer
bash vm/boot-install.sh

# 4. After install, boot with shared folder
bash vm/boot.sh
```

## Inside the VM (post-install)

```bash
# Mount the shared repo (run once, or add to /etc/fstab)
sudo mount -t virtiofs fuleco-shell /home/user/fuleco-shell

# Run the dotfile installer
cd /home/user/fuleco-shell
nu install.nu

# Launch quickshell manually (or it starts via hyprland.lua autostart)
quickshell -c fuleco
```

## Ports forwarded

| Host  | Guest | Purpose |
|-------|-------|---------|
| 2222  | 22    | SSH into VM |

```bash
ssh -p 2222 user@localhost
```
