# Fuleco Icon Theme

Biblioteca de ícones do Fuleco Shell, derivada da linguagem visual do **Marathon Shell**:
cantos duros, grade visível, tinta `#f1f1e3` sobre preto, acento lime.

Toda a geometria é autorada numa grade 16×16 de retângulos inteiros — a mesma fonte serve
o desenho pixel de 16 px e o SVG symbolic escalável, sem redução automática. 16/32/48/64
saem exatos; 22 e 24 arredondam para pixel inteiro sem borrar.

**241 ícones** · P0 (shell + launcher) → P1 (estados, ações GTK/Qt, janelas, Gradia) → P2 (lugares, dispositivos, MIME).

## Uso rápido

```sh
sh validate.sh     # checa integridade da árvore
sh install.sh      # instala em ~/.local (ou /usr/local como root)
```

Instruções completas e determinísticas para automação: **[AGENT.md](AGENT.md)**.

## Conteúdo

| Caminho | O que é |
|---|---|
| `icons.js` | **a fonte** — geometria de todos os ícones |
| `Fuleco/scalable/<cat>/*.svg` | SVG `currentColor`, um arquivo por nome Freedesktop **e** por alias KDE/legado |
| `Fuleco/<size>x<size>/` | PNG assado em `#f1f1e3` (gerado por `build-png.sh`) |
| `Fuleco-Light/` | mesmo tema com tinta `#14140e` |
| `manifest.yaml` / `icons.json` | ID semântico, categoria, nomes GTK e Qt, aliases, RTL, fallback |
| `FIcon.qml` | resolvedor QtQuick 6 para o Quickshell |
| `install.sh` `uninstall.sh` `build-png.sh` `validate.sh` `Makefile` | ferramental |
| `default.nix` `flake.nix` | empacotamento Nix |

## Sistema de estados

| Mecanismo | Significado |
|---|---|
| Barra diagonal | desligado pelo usuário — `.off`, `.disabled`, microfone `.muted` |
| Selo `×` no canto | sem conexão — `.disconnected` |
| Selo de cadeado | protegido — `.locked` |
| Selo de check | conectado/confirmado — `.connected` |
| Preenchimento | nível — bateria, sinal Wi-Fi, volume, sensibilidade |

Nenhum estado depende de cor. Contraste validado sobre `#000000`, `#0a0a07` e `#14140e`.

## Cor

Os SVGs usam `currentColor`. O GTK recolore ícones `*-symbolic` automaticamente; o
`QSvgRenderer` não — por isso o Qt/KDE deve consumir os PNGs dos diretórios de tamanho fixo,
ou o QML deve usar `FIcon`, que aplica a cor via `MultiEffect`.

## Nomenclatura

IDs públicos são semânticos (`status.audio.high`, `action.edit.copy`, `place.folder.downloads`).
Os nomes Freedesktop e KDE existem como arquivos irmãos para que `QIcon::fromTheme()` e o
`gtk4-icon-browser` encontrem o tema sem tradução. Aliases legados (`volume`, `x`, `net`, `bt`)
existem para a migração do `PixIcon.qml` e não devem ser usados por código novo.

## Licença

CC-BY-SA-4.0 · Fuleco Shell. Ícones de aplicativos de terceiros, bandeja do sistema e marcas
permanecem externos: use o recurso fornecido pelo próprio aplicativo.
