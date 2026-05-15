# fuleco-shell

Personal Hyprland + Quickshell desktop environment configuration.

## Stack

| Layer | Tool |
|---|---|
| Compositor | [Hyprland](https://hyprland.org/) |
| Shell | [Quickshell](https://quickshell.outfoxxed.me/) (Qt/QML) |
| Plugins | C++ (Hyprland API, Qt) |
| Shell scripting | [Nushell](https://www.nushell.sh/) |

## Structure

```
fuleco-shell/
├── dotfiles/        # configs symlinked to ~/.config
│   ├── hypr/        # Hyprland compositor config
│   └── quickshell/  # Quickshell QML shell config
├── plugins/
│   ├── hyprland/    # C++ Hyprland plugin
│   └── qt/          # C++ Qt plugin
└── themes/
    ├── hypr/        # Hyprland color variables
    ├── gtk/         # GTK theming (future)
    ├── qt/          # Qt/KDE theming (future)
    └── apps/        # App-specific theming (future)
```

## Install

### Requirements

- Nushell (preferred) or Bash
- Hyprland
- Quickshell
- Qt6, CMake, clang (for plugins)

### Dotfiles

```nushell
# dry run
nu install.nu --dry-run

# install (symlinks dotfiles to ~/.config)
nu install.nu
```

Or with bash:

```bash
bash install.sh --dry-run
bash install.sh
```

### Plugins

```bash
cd plugins/hyprland && cmake -B build && cmake --build build
cd plugins/qt      && cmake -B build && cmake --build build
```

## Versioning

See [CHANGELOG.md](./CHANGELOG.md). Follows [SemVer](https://semver.org/).
Current version is in [VERSION](./VERSION).
