# Fuleco Icon Theme — instruções de instalação para agentes

Contrato determinístico. Não há acesso à rede em nenhuma etapa.

## Identidade

```
name        Fuleco (escuro) · Fuleco-Light (claro)
version     2.0.0
icons       241 IDs semânticos · 471 arquivos SVG (nome Freedesktop + aliases KDE/legado)
grid        16×16, retângulos inteiros, shape-rendering=crispEdges
colour      SVG usa fill="currentColor"; PNG é assado por tema
inherits    breeze-dark → Adwaita → hicolor
license     CC-BY-SA-4.0
```

## Instalação (caminho feliz)

```sh
cd icons
sh validate.sh          # 0 = árvore íntegra
sh install.sh           # ~/.local  (ou /usr/local se rodando como root)
```

Variações:

```sh
sh install.sh --system                 # /usr
sh install.sh --prefix /opt/fuleco     # prefixo arbitrário
sh install.sh --dark-only              # só o tema escuro
sh install.sh --no-png                 # só SVG escalável (mais rápido)
DESTDIR=/tmp/pkgroot sh install.sh --system   # staging para empacotamento
```

Códigos de saída: `0` sucesso · `2` opção inválida · `3` sem rasterizador (só em `build-png.sh`) · `4` árvore de origem incompleta.

## Nix

```sh
nix build ./icons#fuleco-icon-theme
# ou, em uma configuração:  environment.systemPackages = [ (pkgs.callPackage ./icons {}) ];
```

## O que é escrito

```
$PREFIX/share/icons/Fuleco/index.theme
$PREFIX/share/icons/Fuleco/scalable/{actions,apps,devices,mimetypes,places,status}/*.svg
$PREFIX/share/icons/Fuleco/{16,22,24,32,48,64}x{...}/<categoria>/*.png   (se houver rasterizador)
$PREFIX/share/icons/Fuleco-Light/…                                       (idem, tinta escura)
$PREFIX/share/fuleco-shell/icons/manifest.yaml
$PREFIX/share/fuleco-shell/icons/icons.json
$PREFIX/share/fuleco-shell/qml/FIcon.qml
```

A instalação é idempotente: cada tema é removido e recopiado.

## Dependências opcionais

| Ferramenta | Efeito se ausente |
|---|---|
| `rsvg-convert` \| `magick` \| `convert` \| `inkscape` | PNGs não são gerados; o SVG escalável ainda funciona no GTK |
| `gtk-update-icon-cache` | cache não é atualizado; apps podem precisar de relogin |
| `xmllint` | `validate.sh` pula a checagem de XML |

## Ativação

```sh
gsettings set org.gnome.desktop.interface icon-theme Fuleco
kwriteconfig6 --file kdeglobals --group Icons --key Theme Fuleco && kbuildsycoca6
export QT_ICON_THEME=Fuleco
```

## Verificação

```sh
test -f "$PREFIX/share/icons/Fuleco/index.theme"
gtk4-icon-browser                       # procurar "battery-good-symbolic"
python3 - <<'PY'
import gi; gi.require_version("Gtk","4.0")
from gi.repository import Gtk, Gdk
Gtk.init()
t = Gtk.IconTheme.get_for_display(Gdk.Display.get_default())
t.set_theme_name("Fuleco")
assert t.has_icon("battery-good-symbolic")
assert t.has_icon("network-wireless-signal-excellent-symbolic")
print("ok")
PY
```

## Quickshell

`FIcon.qml` resolve ID semântico → arquivo e recolore via `MultiEffect` (Qt 6).

```qml
FIcon {
    name: "status.audio"
    state: AudioService.muted ? "muted" : "high"
    size: 16
    color: Appearance.lime
    themeRoot: "file:///usr/share/icons/Fuleco"
}
```

IDs desconhecidos caem em `status.icon-missing` e emitem `console.warn`.

## Regenerar a arte

Toda a geometria vive em `icons/icons.js` (um array de retângulos por ícone).
Os SVGs, o `manifest.yaml`, o `icons.json` e o `FIcon.qml` são derivados dele —
edite `icons.js`, nunca os SVGs à mão.
