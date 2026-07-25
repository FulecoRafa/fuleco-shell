# Fuleco Icon Library — relatório de escopo

> Especificação dos ícones necessários para o Fuleco Shell, suas aplicações-alvo
> e a integração com GTK, Libadwaita, Qt e KDE.

## 1. Objetivo

Criar uma biblioteca de ícones coerente com a linguagem visual do Fuleco Shell,
substituindo os glifos provisórios e reduzindo a dependência visual direta de
`breeze-dark` e Adwaita.

O catálogo cobre:

- Quickshell: barra, launcher, OSD, notificações e central de controle;
- estados do sistema: rede, áudio, bateria, brilho, sessão e recursos;
- aplicações GTK/Libadwaita, especialmente Gradia;
- aplicações Qt/KDE, especialmente Dolphin;
- ações, lugares, tipos de arquivo, janelas e diálogos comuns;
- aliases compatíveis com o padrão Freedesktop, GTK e KDE.

O objetivo não é redesenhar marcas de terceiros. Ícones de aplicativos, bandeja
e MIME em cores devem continuar usando o recurso fornecido pelo aplicativo quando
não houver uma versão Fuleco explicitamente aprovada.

## 2. Estado atual

O componente `dotfiles/quickshell/components/PixIcon.qml` contém 20 desenhos em
grade 16×16:

`wifi`, `bt`, `battery`, `volume`, `mic`, `power`, `search`, `bell`, `vpn`,
`play`, `pause`, `next`, `prev`, `brightness`, `cpu`, `ram`, `net`, `lock`,
`check` e `x`.

Problemas encontrados:

- `x` representa fechar, silenciar, limpar notificações e encerrar sessão;
- `power` representa reiniciar e desligar;
- `net` não distingue cabo, tráfego, desconexão ou VPN;
- Wi-Fi, volume, microfone e bateria não têm variantes suficientes;
- o launcher usa caracteres tipográficos no lugar de ícones;
- não há fallback central, manifesto, metadados de licença ou suporte RTL;
- componentes QML, GTK e Qt resolvem ícones por mecanismos diferentes.

## 3. Legenda de prioridade

| Prioridade | Significado |
|---|---|
| **P0** | Necessário para substituir a interface atual sem regressão |
| **P1** | Necessário para estados completos e aplicações principais |
| **P2** | Cobertura ampliada de desktop, MIME e dispositivos |
| **EXT** | Deve permanecer externo: marca, tray ou ícone fornecido pelo app |

## 4. Convenções de desenho

### 4.1 Formatos

Cada ícone semântico deve ter uma fonte SVG e, quando fizer parte da estética
pixelada do shell, uma versão ajustada manualmente à grade 16×16.

| Rendering | Uso |
|---|---|
| `pixel` | Barra, OSD e controles compactos do Quickshell |
| `symbolic` | GTK, Qt, menus, botões e tamanhos variáveis |
| `full-color` | Aplicativos, MIME, pastas especiais e dispositivos |
| `brand` | Marcas externas; não recolorir automaticamente |

Tamanhos mínimos: `16`, `22`, `24`, `32` e SVG escalável. O desenho de 16 px
deve ser validado separadamente; não deve ser apenas uma redução automática.

### 4.2 Estados visuais

- `normal`: foreground padrão;
- `hover`: foreground lime, sem alterar a semântica;
- `active`/`selected`: pode receber fundo lime e foreground escuro;
- `disabled`: mantém a silhueta, usando a cor `dim`, sem opacidade excessiva;
- `warning`: amarelo/off-white;
- `critical`: vermelho;
- `symbolic`: herda a cor do consumidor;
- `full-color`: preserva as cores originais.

### 4.3 Nomenclatura

IDs públicos usam domínio semântico e não o nome do arquivo de origem:

```text
status.audio.high
status.battery.charging
action.edit.copy
place.folder.downloads
window.close
dialog.warning
app.files
```

Aliases como `volume`, `x` e `net` podem existir durante a migração, mas não
devem ser usados por código novo.

## 5. Catálogo P0 — shell existente

| ID novo | Legado | Prioridade | Observação |
|---|---|---:|---|
| `status.wifi.connected` | `wifi` | P0 | Desenho atual pode servir como ponto de partida |
| `status.bluetooth.active` | `bt` | P0 | Separar ativo de conectado |
| `status.battery.good` | `battery` | P0 | A forma atual não representa nível |
| `status.audio.high` | `volume` | P0 | Criar família de volume |
| `status.microphone.high` | `mic` | P0 | Criar família de entrada |
| `session.shutdown` | `power` | P0 | Não reutilizar para reboot |
| `action.search` | `search` | P0 | Uso no launcher e aplicativos |
| `notification.active` | `bell` | P0 | Criar empty/disabled/critical |
| `status.vpn.connected` | `vpn` | P0 | Diferenciar locked/unlocked |
| `media.play` | `play` | P0 | Manter |
| `media.pause` | `pause` | P0 | Manter |
| `media.next` | `next` | P0 | Prever RTL apenas se a ação for direcional |
| `media.previous` | `prev` | P0 | Prever RTL apenas se a ação for direcional |
| `status.brightness.display` | `brightness` | P0 | Separar display e teclado |
| `resource.cpu` | `cpu` | P0 | Manter |
| `resource.memory` | `ram` | P0 | Renomear semanticamente |
| `status.network.activity` | `net` | P0 | Criar wired/rx/tx/disconnected |
| `session.lock` | `lock` | P0 | Manter |
| `action.confirm` | `check` | P0 | Não usar como indicador genérico de foco |
| `action.close` | `x` | P0 | Criar ícones separados para mute/logout/clear |

## 6. Catálogo P0 — launcher

Os glifos tipográficos do launcher devem ser substituídos pelos seguintes IDs:

| ID | Categoria | Prioridade | Fallback sugerido |
|---|---|---:|---|
| `app.terminal` | app | P0 | `utilities-terminal` |
| `app.files` | app | P0 | `system-file-manager` |
| `app.web` | app | P0 | `web-browser` |
| `app.code` | app | P0 | `text-editor` |
| `app.video` | app | P0 | `applications-multimedia` |
| `app.music` | app | P0 | `multimedia-audio-player` |
| `app.image` | app | P0 | `applications-graphics` |
| `app.mail` | app | P0 | `internet-mail` |
| `app.calculator` | app | P0 | `accessories-calculator` |
| `app.settings` | app | P0 | `preferences-system` |
| `app.wallpaper` | app | P0 | `preferences-desktop-wallpaper` |
| `app.appearance.dark` | app/action | P0 | `weather-clear-night` |
| `app.generic` | app | P0 | `application-x-executable` |

Aplicativos encontrados dinamicamente por desktop entry devem continuar usando
seu ícone real. O catálogo acima representa categorias e atalhos do shell, não
uma substituição obrigatória de marcas.

## 7. Estados de sistema

### 7.1 Rede e Wi-Fi

| ID | Prioridade | GTK/Freedesktop | KDE/Breeze |
|---|---:|---|---|
| `status.wifi.off` | P0 | `network-wireless-offline-symbolic` | `network-wireless-off` |
| `status.wifi.disconnected` | P0 | `network-wireless-offline-symbolic` | `network-wireless-disconnected` |
| `status.wifi.acquiring` | P1 | `network-wireless-acquiring-symbolic` | `network-wireless-acquiring` |
| `status.wifi.weak` | P1 | `network-wireless-signal-weak-symbolic` | `network-wireless-connected-25` |
| `status.wifi.ok` | P1 | `network-wireless-signal-ok-symbolic` | `network-wireless-connected-50` |
| `status.wifi.good` | P1 | `network-wireless-signal-good-symbolic` | `network-wireless-connected-75` |
| `status.wifi.excellent` | P1 | `network-wireless-signal-excellent-symbolic` | `network-wireless-connected-100` |
| `status.wifi.hotspot` | P1 | `network-wireless-hotspot-symbolic` | `network-wireless-hotspot` |
| `status.wifi.locked` | P1 | `network-wireless-encrypted-symbolic` | `network-wireless-secure` |
| `status.network.wired` | P0 | `network-wired-symbolic` | `network-wired` |
| `status.network.connected` | P1 | `network-wired-symbolic` | `network-connect` |
| `status.network.disconnected` | P0 | `network-wired-disconnected-symbolic` | `network-disconnect` |
| `status.network.transmit` | P1 | `network-transmit-symbolic` | `network-transmit` |
| `status.network.receive` | P1 | `network-receive-symbolic` | `network-receive` |
| `status.network.activity` | P0 | `network-transmit-receive-symbolic` | `network-transmit-receive` |

### 7.2 VPN

| ID | Prioridade | Fallback |
|---|---:|---|
| `status.vpn.off` | P1 | `network-vpn-disconnected-symbolic` |
| `status.vpn.connecting` | P1 | `network-vpn-acquiring-symbolic` |
| `status.vpn.connected` | P0 | `network-vpn-symbolic` |
| `status.vpn.locked` | P1 | `network-vpn-symbolic` + lock |
| `status.vpn.unlocked` | P1 | `network-vpn-symbolic` + unlocked |

### 7.3 Bluetooth

| ID | Prioridade | Fallback |
|---|---:|---|
| `status.bluetooth.off` | P0 | `bluetooth-disabled-symbolic` |
| `status.bluetooth.inactive` | P1 | `bluetooth-symbolic` |
| `status.bluetooth.active` | P0 | `bluetooth-active-symbolic` |
| `status.bluetooth.connected` | P1 | `bluetooth-active-symbolic` |
| `status.bluetooth.locked` | P2 | bluetooth + lock |
| `status.bluetooth.battery` | P2 | bluetooth + battery |

### 7.4 Áudio

| ID | Prioridade | Fallback |
|---|---:|---|
| `status.audio.muted` | P0 | `audio-volume-muted-symbolic` |
| `status.audio.low` | P1 | `audio-volume-low-symbolic` |
| `status.audio.medium` | P1 | `audio-volume-medium-symbolic` |
| `status.audio.high` | P0 | `audio-volume-high-symbolic` |
| `status.audio.warning` | P2 | volume + warning |
| `status.audio.danger` | P2 | volume + critical |
| `device.audio.speaker` | P1 | `audio-speakers-symbolic` |
| `device.audio.headphones` | P1 | `audio-headphones-symbolic` |
| `device.audio.headset` | P1 | `audio-headset-symbolic` |
| `device.audio.output` | P1 | `audio-card-symbolic` |

### 7.5 Microfone

| ID | Prioridade | Fallback |
|---|---:|---|
| `status.microphone.muted` | P0 | `microphone-disabled-symbolic` |
| `status.microphone.low` | P1 | `microphone-sensitivity-low-symbolic` |
| `status.microphone.medium` | P1 | `microphone-sensitivity-medium-symbolic` |
| `status.microphone.high` | P0 | `audio-input-microphone-symbolic` |
| `device.microphone.input` | P1 | `audio-input-microphone-symbolic` |

### 7.6 Bateria e energia

| ID | Prioridade | Fallback |
|---|---:|---|
| `status.battery.missing` | P1 | `battery-missing-symbolic` |
| `status.battery.empty` | P1 | `battery-empty-symbolic` |
| `status.battery.caution` | P1 | `battery-caution-symbolic` |
| `status.battery.low` | P0 | `battery-low-symbolic` |
| `status.battery.good` | P0 | `battery-good-symbolic` |
| `status.battery.full` | P0 | `battery-full-symbolic` |
| `status.battery.charging` | P0 | `battery-good-charging-symbolic` |
| `status.battery.charged` | P1 | `battery-full-charged-symbolic` |
| `status.power.ac` | P1 | `ac-adapter-symbolic` |
| `profile.power.powersave` | P1 | `power-profile-power-saver-symbolic` |
| `profile.power.balanced` | P1 | `power-profile-balanced-symbolic` |
| `profile.power.performance` | P1 | `power-profile-performance-symbolic` |

Além dos estados nomeados, exportar bateria em faixas `0`, `10`, `20`, `30`,
`40`, `50`, `60`, `70`, `80`, `90` e `100`, com variante `charging`.

### 7.7 Brilho e recursos

| ID | Prioridade | Fallback |
|---|---:|---|
| `status.brightness.display.low` | P1 | `display-brightness-low-symbolic` |
| `status.brightness.display.high` | P0 | `display-brightness-symbolic` |
| `status.brightness.keyboard.low` | P2 | `keyboard-brightness-symbolic` |
| `status.brightness.keyboard.high` | P2 | `keyboard-brightness-symbolic` |
| `resource.cpu` | P0 | `utilities-system-monitor-symbolic` |
| `resource.memory` | P0 | `memory-symbolic` |
| `resource.disk` | P1 | `drive-harddisk-symbolic` |
| `resource.temperature` | P1 | `temperature-symbolic` |
| `resource.network` | P0 | `network-transmit-receive-symbolic` |

### 7.8 Notificações

| ID | Prioridade | Fallback |
|---|---:|---|
| `notification.empty` | P1 | `notifications-disabled-symbolic` |
| `notification.active` | P0 | `preferences-system-notifications-symbolic` |
| `notification.unread` | P0 | bell com indicador |
| `notification.disabled` | P1 | `notifications-disabled-symbolic` |
| `notification.critical` | P1 | bell + critical |
| `notification.clear` | P0 | `edit-clear-all-symbolic` |

## 8. Sessão e energia

| ID | Prioridade | GTK/Freedesktop | KDE/Breeze |
|---|---:|---|---|
| `session.lock` | P0 | `system-lock-screen-symbolic` | mesmo nome |
| `session.logout` | P0 | `system-log-out-symbolic` | `application-exit-symbolic` |
| `session.suspend` | P1 | `system-suspend-symbolic` | mesmo nome |
| `session.hibernate` | P2 | `system-hibernate-symbolic` | mesmo nome |
| `session.reboot` | P0 | `system-reboot-symbolic` | mesmo nome |
| `session.shutdown` | P0 | `system-shutdown-symbolic` | mesmo nome |

## 9. Mídia

| ID | Prioridade | Fallback |
|---|---:|---|
| `media.play` | P0 | `media-playback-start-symbolic` |
| `media.pause` | P0 | `media-playback-pause-symbolic` |
| `media.stop` | P1 | `media-playback-stop-symbolic` |
| `media.next` | P0 | `media-skip-forward-symbolic` |
| `media.previous` | P0 | `media-skip-backward-symbolic` |
| `media.seek-forward` | P1 | `media-seek-forward-symbolic` |
| `media.seek-backward` | P1 | `media-seek-backward-symbolic` |
| `media.shuffle` | P2 | `media-playlist-shuffle-symbolic` |
| `media.repeat` | P2 | `media-playlist-repeat-symbolic` |
| `media.album` | P2 | `media-optical-symbolic` |
| `media.artist` | P2 | `avatar-default-symbolic` |

## 10. Ações comuns GTK e Qt

### 10.1 Navegação e busca

`action.navigation.back`, `action.navigation.forward`, `action.navigation.up`,
`action.navigation.home`, `action.navigation.refresh`, `action.navigation.stop`,
`action.search`, `action.search.next`, `action.search.previous`,
`action.search.clear`.

Fallbacks: `go-previous`, `go-next`, `go-up`, `go-home`, `view-refresh`,
`process-stop`, `edit-find`, `go-down`, `go-up` e `edit-clear`.

Setas de navegação, undo, redo e avanço devem fornecer metadado RTL.

### 10.2 Documento

`action.document.new`, `action.document.open`, `action.document.save`,
`action.document.save-as`, `action.document.export`, `action.document.share`,
`action.document.send`, `action.document.print`, `action.document.properties`.

Fallbacks: `document-new`, `document-open`, `document-save`,
`document-save-as`, `document-export`, `document-share`, `document-send`,
`document-print`, `document-properties`.

### 10.3 Edição

`action.edit.undo`, `action.edit.redo`, `action.edit.cut`, `action.edit.copy`,
`action.edit.paste`, `action.edit.duplicate`, `action.edit.rename`,
`action.edit.delete`, `action.edit.clear`, `action.edit.select-all`,
`action.edit.confirm`, `action.edit.cancel`.

Fallbacks: `edit-undo`, `edit-redo`, `edit-cut`, `edit-copy`, `edit-paste`,
`edit-duplicate`, `edit-rename`, `edit-delete`, `edit-clear-all`,
`edit-select-all`, `dialog-ok`, `dialog-cancel`.

### 10.4 Visualização

`view.grid`, `view.list`, `view.details`, `view.tree`, `view.preview`,
`view.sort`, `view.filter`, `view.sidebar`, `view.split`, `view.fullscreen`,
`view.compact`.

Fallbacks: `view-grid`, `view-list`, `view-list-details`, `view-list-tree`,
`view-preview`, `view-sort`, `view-filter`, `view-sidebar`, `view-split-left-right`,
`view-fullscreen`, `view-list-compact`.

### 10.5 Zoom e imagem

`action.zoom.in`, `action.zoom.out`, `action.zoom.original`, `action.zoom.fit`,
`action.image.crop`, `action.image.rotate-left`, `action.image.rotate-right`,
`action.image.flip-horizontal`, `action.image.flip-vertical`,
`action.image.color-picker`, `action.image.fill`, `action.image.gradient`,
`action.image.transparent`, `action.image.missing`.

## 11. Janelas, abas e diálogos

| ID | Prioridade | Fallback |
|---|---:|---|
| `window.close` | P0 | `window-close-symbolic` |
| `window.minimize` | P1 | `window-minimize-symbolic` |
| `window.maximize` | P1 | `window-maximize-symbolic` |
| `window.restore` | P1 | `window-restore-symbolic` |
| `window.fullscreen` | P1 | `view-fullscreen-symbolic` |
| `tab.new` | P1 | `tab-new-symbolic` |
| `tab.close` | P1 | `tab-close-symbolic` |
| `dialog.information` | P0 | `dialog-information-symbolic` |
| `dialog.question` | P1 | `dialog-question-symbolic` |
| `dialog.warning` | P0 | `dialog-warning-symbolic` |
| `dialog.error` | P0 | `dialog-error-symbolic` |
| `dialog.success` | P1 | `emblem-ok-symbolic` |
| `action.confirm` | P0 | `object-select-symbolic` / `dialog-ok-symbolic` |
| `action.cancel` | P0 | `dialog-cancel-symbolic` |

## 12. Lugares, arquivos e dispositivos

### 12.1 Pastas e lugares

`place.folder`, `place.folder.open`, `place.home`, `place.desktop`,
`place.documents`, `place.downloads`, `place.pictures`, `place.music`,
`place.videos`, `place.public`, `place.templates`, `place.recent`,
`place.network`, `place.trash`, `place.trash.full`.

### 12.2 Dispositivos

`device.disk`, `device.disk.system`, `device.disk.external`, `device.usb`,
`device.optical`, `device.phone`, `device.camera`, `device.removable`,
`device.mount`, `device.unmount`, `device.eject`.

### 12.3 Tipos de arquivo essenciais

`mime.generic`, `mime.text`, `mime.code`, `mime.image`, `mime.audio`,
`mime.video`, `mime.archive`, `mime.pdf`, `mime.document`, `mime.spreadsheet`,
`mime.presentation`, `mime.executable`, `mime.font`, `mime.link`,
`mime.unknown`.

Ícones MIME podem ser P2 e full-color. A primeira versão pode herdar Breeze.

## 13. Gradia

Nomes encontrados no Gradia 1.9.0 instalado na VM:

| ID Fuleco | Nome usado pelo Gradia | Prioridade |
|---|---|---:|
| `tool.pointer` | `pointer-primary-click-symbolic` | P1 |
| `tool.draw` | `edit-symbolic` | P1 |
| `tool.text` | `text-insert2-symbolic` | P1 |
| `tool.line` | `draw-line-symbolic` | P1 |
| `tool.arrow` | `arrow1-top-right-symbolic` | P1 |
| `tool.rectangle` | `box-small-outline-symbolic` | P1 |
| `tool.ellipse` | `circle-outline-thick-symbolic` | P1 |
| `tool.marker` | `marker-symbolic` | P1 |
| `tool.censor` | `checkerboard-big-symbolic` | P1 |
| `tool.counter` | `one-circle-symbolic` | P1 |
| `action.confirm` | `object-select-symbolic` | P0 |
| `action.document.send` | `document-send-symbolic` | P1 |
| `action.image.missing` | `image-missing-symbolic` | P1 |
| `dialog.error` | `dialog-error-symbolic` | P0 |
| `dialog.information` | `dialog-information-symbolic` | P0 |
| `action.navigation.forward` | `go-next-symbolic` | P1 |
| `app.engineering` | `applications-engineering-symbolic` | P2 |
| `place.home` | `house-symbolic` | P1 |
| `action.external-link` | `adw-external-link-symbolic` | P1 |
| `mime.text` | `text-x-generic-symbolic` | P2 |
| `view.grid` | `view-grid-symbolic` | P1 |
| `action.image.color-picker` | `color-symbolic` | P1 |
| `action.image.aspect-ratio` | `aspect-ratio-symbolic` | P1 |
| `action.image.aspect.free` | `aspect-ratio-free-symbolic` | P2 |
| `action.image.aspect.square` | `aspect-ratio-square-symbolic` | P2 |
| `action.image.aspect.4-3` | `aspect-ratio-4to3-symbolic` | P2 |
| `action.image.aspect.3-2` | `aspect-ratio-3to2-symbolic` | P2 |
| `action.image.aspect.5-4` | `aspect-ratio-5to4-symbolic` | P2 |
| `action.image.aspect.16-9` | `aspect-ratio-16to9-symbolic` | P2 |
| `action.image.crop` | `crop-symbolic` | P1 |
| `action.image.crop-reset` | `crop-reset-symbolic` | P1 |
| `action.zoom.in` | `zoom-plus-symbolic` | P1 |
| `action.zoom.out` | `zoom-minus-symbolic` | P1 |
| `action.zoom.original` | `zoom-original-symbolic` | P1 |
| `action.edit.undo` | `edit-undo-symbolic` | P1 |
| `action.edit.redo` | `edit-redo-symbolic` | P1 |
| `action.edit.clear` | `user-trash-symbolic` | P1 |
| `action.image.rotate-left` | `object-rotate-left-symbolic` | P1 |
| `action.image.rotate-right` | `object-rotate-right-symbolic` | P1 |

Os swatches de cor não são ícones. Eles devem continuar exibindo a cor dinâmica
do aplicativo e não podem receber um background fixo da biblioteca.

## 14. Dolphin e KDE

Superfície mínima para o Dolphin:

- navegação: `go-previous`, `go-next`, `go-up`, `go-home`, `view-refresh`;
- busca: `edit-find`, `edit-clear`;
- visualização: `view-list-icons`, `view-list-details`, `view-list-tree`,
  `view-preview`, `view-sort`, `view-filter`;
- arquivos: `folder-new`, `document-open`, `document-properties`;
- edição: `edit-cut`, `edit-copy`, `edit-paste`, `edit-rename`, `edit-delete`;
- abas: `tab-new`, `tab-close`;
- lixo: `user-trash`, `user-trash-full`;
- lugares: família `folder-*`, rede, discos e removíveis;
- interface: `configure`, `application-menu`, `window-close`,
  `window-minimize`, `window-maximize`, `window-restore`.

O tema Fuleco deve herdar Breeze Dark para nomes ainda não desenhados.

## 15. Mapeamentos GTK ↔ Qt/KDE prioritários

| ID Fuleco | GTK/Freedesktop | Qt/KDE/Breeze |
|---|---|---|
| `status.wifi.connected` | `network-wireless-symbolic` | `network-wireless` |
| `status.wifi.excellent` | `network-wireless-signal-excellent-symbolic` | `network-wireless-connected-100-symbolic` |
| `status.bluetooth.active` | `bluetooth-active-symbolic` | `network-bluetooth-activated-symbolic` |
| `status.audio.high` | `audio-volume-high-symbolic` | `audio-volume-high` |
| `status.audio.muted` | `audio-volume-muted-symbolic` | `audio-volume-muted` |
| `status.microphone.high` | `audio-input-microphone-symbolic` | `audio-input-microphone` |
| `status.microphone.muted` | `microphone-disabled-symbolic` | `microphone-sensitivity-muted-symbolic` |
| `status.brightness.display.high` | `display-brightness-symbolic` | `video-display-brightness-symbolic` |
| `status.battery.good` | `battery-good-symbolic` | `battery-good` |
| `status.vpn.connected` | `network-vpn-symbolic` | `network-vpn` |
| `notification.active` | `preferences-system-notifications-symbolic` | `notifications-symbolic` |
| `action.search` | `system-search-symbolic` | `edit-find-symbolic` |
| `action.confirm` | `object-select-symbolic` | `dialog-ok-symbolic` |
| `session.lock` | `system-lock-screen-symbolic` | `system-lock-screen` |
| `session.logout` | `system-log-out-symbolic` | `application-exit-symbolic` |
| `session.reboot` | `system-reboot-symbolic` | `system-reboot` |
| `session.shutdown` | `system-shutdown-symbolic` | `system-shutdown` |
| `media.play` | `media-playback-start-symbolic` | `media-playback-start` |
| `media.previous` | `media-skip-backward-symbolic` | `media-skip-backward` |
| `place.trash` | `user-trash-symbolic` | `user-trash` |
| `window.close` | `window-close-symbolic` | `window-close` |

## 16. Ícones externos

| Tipo | Tratamento |
|---|---|
| Desktop entries | Usar o ícone fornecido pelo aplicativo |
| Bandeja do sistema | Usar o ícone fornecido; aplicar máscara apenas se ele for symbolic |
| Firefox, Ghostty, Dolphin, Gradia etc. | Manter marca oficial ou criar apenas um atalho categórico genérico |
| MIME não coberto | Herdar Breeze e depois hicolor |
| Dispositivo desconhecido | Usar `device.generic` |
| Nome desconhecido | Usar `status.icon-missing` e registrar telemetria/log de desenvolvimento |

## 17. Estrutura proposta

```text
icons/
├── manifest.yaml
├── src/
│   ├── actions/
│   ├── apps/
│   ├── devices/
│   ├── dialogs/
│   ├── media/
│   ├── mimetypes/
│   ├── places/
│   ├── status/
│   └── window/
├── pixel/
│   └── 16x16/
└── generated/
    └── Fuleco/
        ├── index.theme
        ├── scalable/
        ├── 16x16/
        ├── 22x22/
        ├── 24x24/
        └── 32x32/
```

Instalação:

```text
$out/share/icons/Fuleco/index.theme
$out/share/icons/Fuleco/scalable/{actions,apps,devices,mimetypes,places,status}/*.svg
$out/share/icons/Fuleco/{16x16,22x22,24x24,32x32}/...
$out/share/fuleco-shell/icons/manifest.yaml
```

O `index.theme` deve declarar:

```ini
[Icon Theme]
Name=Fuleco
Comment=Fuleco Shell icon theme
Inherits=breeze-dark,Adwaita,hicolor
Hidden=false
```

## 18. Manifesto sugerido

```yaml
schema: 1
theme: Fuleco
inherits:
  - breeze-dark
  - Adwaita
  - hicolor

icons:
  status.audio:
    intent: audio-output
    category: status
    rendering: symbolic
    source: src/status/audio.svg
    pixelSource: pixel/16x16/audio.json
    gtk: audio-volume-high-symbolic
    qt: audio-volume-high
    aliases: [volume]
    states:
      muted: status.audio.muted
      low: status.audio.low
      medium: status.audio.medium
      high: status.audio.high
    sizes: [16, 22, 24, 32]
    rtl: false
    fallback: audio-volume-high-symbolic
    consumers: [bar, osd, control-center]
    license: CC-BY-SA-4.0
    author: Fuleco Shell
```

Campos obrigatórios:

- ID semântico estável;
- intenção e categoria;
- modo de rendering;
- fonte e tamanhos gerados;
- aliases GTK, Qt/KDE e legado;
- estados e direção RTL;
- fallback;
- consumidores;
- licença, autor e procedência.

## 19. API sugerida

QML:

```qml
FIcon {
    name: "status.audio"
    state: AudioService.muted ? "muted" : "high"
    size: 16
    color: Appearance.lime
}
```

Resolver comum:

```text
Icon.resolve(id, backend, state, direction, symbolic)
```

Resultados por backend:

- QML: `image://fuleco/<id>?state=<state>` ou URL do SVG;
- GTK: nome Freedesktop `*-symbolic`;
- Qt/KDE: `QIcon::fromTheme()` com aliases e fallbacks;
- web/export: caminho SVG;
- pixel: matriz 16×16 compatível com `PixIcon`.

## 20. Ordem de produção

### Fase 1 — P0 do shell

1. Migrar os 20 desenhos de `PixIcon` para IDs semânticos.
2. Desenhar logout, reboot, shutdown, mute, clear e close separadamente.
3. Substituir os 13 glifos do launcher.
4. Criar estados mínimos de Wi-Fi, volume, microfone e bateria.
5. Criar manifesto e fallback `icon-missing`.

### Fase 2 — P1 do desktop

1. Completar estados de rede, VPN, Bluetooth, bateria e energia.
2. Cobrir ações comuns GTK/Qt.
3. Cobrir Gradia e Dolphin.
4. Implementar RTL.
5. Gerar o tema Freedesktop instalável.

### Fase 3 — P2

1. MIME, dispositivos e pastas especiais.
2. Perfis de energia e recursos avançados.
3. Variantes full-color aprovadas.
4. Auditoria de ícones ausentes em todas as aplicações instaladas na VM.

## 21. Critérios de aceite

- nenhum glifo tipográfico é usado como ícone no launcher;
- nenhum ID semântico é reutilizado para ações diferentes;
- todos os P0 possuem SVG, versão 16 px e fallback;
- `gtk4-icon-browser` e aplicações GTK encontram o tema `Fuleco`;
- `QIcon::fromTheme()` e Dolphin encontram os aliases KDE;
- estados muted/off/disconnected/disabled continuam distinguíveis sem depender
  exclusivamente da cor;
- ícones têm contraste adequado nos fundos `#000000`, `#0a0a07` e `#14140e`;
- direções RTL são testadas;
- desktop entries e tray icons externos continuam funcionando;
- todos os arquivos têm licença e origem declaradas;
- um teste automatizado falha para IDs ausentes, aliases duplicados ou SVGs
  inválidos.

## 22. Checklist por ícone

```text
[ ] ID semântico aprovado
[ ] Intenção única
[ ] Categoria Freedesktop definida
[ ] SVG mestre validado
[ ] Pixel art 16×16 validada, quando aplicável
[ ] Versões 16/22/24/32 verificadas
[ ] Estado normal
[ ] Estado active/selected
[ ] Estado disabled
[ ] Estados específicos do domínio
[ ] Variante RTL, quando aplicável
[ ] Nome GTK/Freedesktop
[ ] Nome Qt/KDE
[ ] Fallback
[ ] Consumidores registrados
[ ] Licença e autoria
[ ] Teste em fundo preto, surface e card
[ ] Teste no Quickshell
[ ] Teste em aplicação GTK
[ ] Teste em aplicação Qt/KDE
```
