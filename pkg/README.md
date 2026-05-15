# fuleco-shell package

Arch package that installs all dependencies and the shell config in one go.

## Install on a fresh CachyOS / Arch machine

```bash
# Clone the repo
git clone https://github.com/fulecorafa/fuleco-shell
cd fuleco-shell

# Build and install the package (pulls in all deps via pacman)
cd pkg
makepkg -si

# Run the user setup (links dotfiles, installs AUR extras, builds plugins)
fuleco-shell-setup
```

## What gets installed

| Category | Packages |
|---|---|
| Compositor | hyprland, hypridle, hyprpaper, hyprlock |
| Shell | quickshell-git (AUR), qt6 runtime |
| Terminal | ghostty |
| File manager | dolphin |
| Audio | pipewire, wireplumber, playerctl |
| Screenshot | grim, slurp, wl-clipboard, gradia |
| Fonts | JetBrains Mono Nerd, Oswald (AUR), Noto |
| Dev tools | git, helix, jujutsu, code (VSCode OSS) |
| AUR helper | paru (installed by provision.sh) |

## AUR packages

`fuleco-shell-setup` installs these via paru automatically:

- `quickshell-git` — latest quickshell build
- `ttf-oswald` — Oswald display font (Marathon Shell design)
- `gradia` — screenshot editor
- `visual-studio-code-bin` — proprietary VSCode (optional)

## Upgrade

```bash
cd fuleco-shell && git pull
cd pkg && makepkg -si
fuleco-shell-setup
```
