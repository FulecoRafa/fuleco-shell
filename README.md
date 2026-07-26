# fuleco-shell

Personal Hyprland + Quickshell desktop environment configuration.

## Interface

O Marathon Shell combina uma barra compacta e interativa com um desktop de
telemetria, fundo animado e painéis laterais integrados ao Quickshell.

![Visão geral do desktop Marathon Shell](./docs/screenshots/desktop-overview.png)

### Painéis laterais

| Dashboard | Quick Toggles | Inbox |
|---|---|---|
| Perfil, mídia e telemetria do sistema. | Controles rápidos de conectividade, áudio e sessão. | Notificações organizadas por origem e prioridade. |
| ![Dashboard](./docs/screenshots/dashboard.png) | ![Quick Toggles](./docs/screenshots/quick-toggles.png) | ![Inbox](./docs/screenshots/inbox.png) |

### Time / Chrono

O relógio abre um painel próprio com calendário navegável, timer, cronômetro com
voltas e alarmes configuráveis.

![Painel Time / Chrono na aba Timer](./docs/screenshots/time-chrono.png)

### Session Menu

O menu de força centraliza as ações de encerramento da sessão. A seleção padrão
é o bloqueio; ações são executadas somente após confirmação, e o desligamento
recebe destaque destrutivo em vermelho.

| Lock selecionado | Shutdown selecionado |
|---|---|
| ![Menu de sessão com Lock selecionado](./docs/screenshots/session-menu.png) | ![Menu de sessão com Shutdown selecionado](./docs/screenshots/session-menu-shutdown-preview.png) |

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

### NixOS / Home Manager

The flake exports the package and separate NixOS and Home Manager modules. This
keeps the desktop reusable without depending on this repository's VM setup.

```nix
{
  inputs.fuleco-shell.url = "github:fulecorafa/fuleco-shell";
  inputs.fuleco-shell.inputs.nixpkgs.follows = "nixpkgs";

  # In a NixOS configuration:
  imports = [ inputs.fuleco-shell.nixosModules.default ];
  programs.fuleco-shell.enable = true;

  # In the user's Home Manager configuration:
  imports = [ inputs.fuleco-shell.homeManagerModules.default ];
  programs.fuleco-shell.enable = true;
}
```

For local development, use `path:../fuleco-shell` as the input URL. See
[`vm/README.md`](./vm/README.md) for the Hyper-V installation workflow.

### Plugins

```bash
cd plugins/hyprland && cmake -B build && cmake --build build
cd plugins/qt      && cmake -B build && cmake --build build
```

## Versioning

See [CHANGELOG.md](./CHANGELOG.md). Follows [SemVer](https://semver.org/).
Current version is in [VERSION](./VERSION).
