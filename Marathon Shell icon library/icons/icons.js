/* Fuleco Icon Library — master geometry
 * Every icon is authored on a 16x16 integer grid. The same geometry serves the
 * pixel (16px) and the scalable symbolic export: whole-unit rects stay crisp at
 * any integer multiple and never need a separate hand-tuned 16px drawing.
 *
 * icon = { on: [[x,y,w,h]...], cut: [...], over: [...] }
 *   on   — masked by `cut` (negative-space carving)
 *   over — drawn after the mask (badges, slashes, overlays)
 *
 * License: CC-BY-SA-4.0 · Author: Fuleco Shell
 */

/* ---------- primitives ---------- */
const dl = (x, y, dx, dy, n, s) => {
  const o = [];
  for (let i = 0; i < n; i++) o.push([x + dx * i, y + dy * i, s, s]);
  return o;
};
const grow = (a, k) => a.map((r) => [r[0] - k, r[1] - k, r[2] + 2 * k, r[3] + 2 * k]);

const SLASH = dl(12, 2, -1, 1, 10, 2);
const SLASH_CUT = dl(12, 0, -1, 1, 12, 4);
const XBADGE = dl(10, 10, 1, 1, 4, 2).concat(dl(13, 10, -1, 1, 4, 2));
const XBADGE_CUT = [[9, 9, 7, 7]];

const RING12 = [[6,2,4,1],[4,3,2,1],[10,3,2,1],[3,4,1,1],[12,4,1,1],[2,5,1,6],[13,5,1,6],[3,11,1,1],[12,11,1,1],[4,12,2,1],[10,12,2,1],[6,13,4,1]];
const DISC12 = [[6,2,4,1],[4,3,8,1],[3,4,10,1],[2,5,12,1],[2,6,12,1],[2,7,12,1],[2,8,12,1],[2,9,12,1],[2,10,12,1],[3,11,10,1],[4,12,8,1],[6,13,4,1]];

/* Wi-Fi: four tiers on one fan, so signal strength is shape, never colour */
const W_A3 = [[3,2,10,1],[2,3,1,1],[13,3,1,1]];
const W_A2 = [[5,5,6,1],[4,6,1,1],[11,6,1,1]];
const W_A1 = [[6,8,4,1],[5,9,1,1],[10,9,1,1]];
const W_DOT = [[7,11,2,2]];
const WIFI = W_DOT.concat(W_A1, W_A2, W_A3);

const SPEAKER = [[2,6,3,4],[5,5,1,6],[6,4,1,8],[7,3,1,10]];
/* speaker waves: three concentric arcs = three volume tiers */
const AW1 = [[9,6,1,4]];
const AW2 = [[10,4,1,2],[11,6,1,1],[12,7,1,2],[11,9,1,1],[10,10,1,2]];
const AW3 = [[12,2,1,2],[13,4,1,2],[14,6,1,1],[15,7,1,2],[14,9,1,1],[13,10,1,2],[12,12,1,2]];

const CHECK_BADGE = dl(9,11,1,1,2,2).concat(dl(11,12,1,-1,3,2));
const CHECK_BADGE_CUT = [[8,9,8,7]];
const LOCK_BADGE = [[11,8,3,1],[11,9,1,1],[13,9,1,1],[10,10,5,4]];
const LOCK_BADGE_CUT = [[9,7,7,9]];
const MIC = [[6,2,4,7],[4,8,1,2],[11,8,1,2],[5,10,6,1],[7,11,2,2],[5,13,6,1]];
const WIRED = { on: [[2,3,12,6],[7,9,2,3],[4,12,8,2]], cut: [[4,5,3,2],[9,5,3,2]] };
const BT = [[7,2,2,12]]
  .concat(dl(8,2,1,1,4,2), dl(11,5,-1,1,4,2), dl(8,7,1,1,4,2), dl(11,10,-1,1,4,2));

const BATT_SHELL = [[1,4,12,1],[1,11,12,1],[1,5,1,6],[12,5,1,6],[13,6,2,4]];
/* bolt lives strictly inside the cell area so the shell outline stays intact */
const BOLT = [[7,5,2,1],[6,6,2,1],[5,7,4,1],[7,8,2,1],[6,9,2,1],[5,10,2,1]];
const clipCell = (a) => a
  .map((r) => {
    const x0 = Math.max(r[0], 2), y0 = Math.max(r[1], 5);
    const x1 = Math.min(r[0] + r[2], 12), y1 = Math.min(r[1] + r[3], 11);
    return [x0, y0, x1 - x0, y1 - y0];
  })
  .filter((r) => r[2] > 0 && r[3] > 0);
const BOLT_CUT = clipCell(grow(BOLT, 1));

const BELL = [[7,2,2,1],[5,3,6,1],[4,4,8,4],[3,8,10,2],[2,10,12,1],[7,12,2,2]];
const SHIELD = [[3,2,10,1],[3,3,1,5],[12,3,1,5],[3,8,1,1],[12,8,1,1],[4,9,1,1],[11,9,1,1],[5,10,1,1],[10,10,1,1],[6,11,1,1],[9,11,1,1],[7,12,2,1]];

const triR = (x0, rows) => rows.map((w, i) => [x0, i, w, 1]);
const arrowHeadR = (x, yc) => [[x,yc-3,1,1],[x,yc-2,2,1],[x,yc-1,3,1],[x,yc,4,1],[x,yc+1,3,1],[x,yc+2,2,1],[x,yc+3,1,1]];
const triRight = (x0, w, yc) => { const o = []; for (let d = -(w - 1); d <= w - 1; d++) o.push([x0, yc + d, w - Math.abs(d), 1]); return o; };
const triLeft = (xe, w, yc) => { const o = []; for (let d = -(w - 1); d <= w - 1; d++) { const ww = w - Math.abs(d); o.push([xe - ww + 1, yc + d, ww, 1]); } return o; };

/* ---------- catalogue ---------- */
export const ICONS = {
  /* --- rede --- */
  'status.wifi.connected': { cat:'status', label:'Wi-Fi conectado', legacy:'wifi',
    gtk:'network-wireless-signal-excellent-symbolic', qt:'network-wireless-connected-100', aliases:['wifi','network-wireless-symbolic'], on: WIFI },
  'status.wifi.off': { cat:'status', label:'Wi-Fi desligado',
    gtk:'network-wireless-offline-symbolic', qt:'network-wireless-off', on: WIFI, cut: SLASH_CUT, over: SLASH },
  'status.wifi.disconnected': { cat:'status', label:'Wi-Fi sem conexão',
    gtk:'network-wireless-disconnected-symbolic', qt:'network-wireless-disconnected', on: WIFI, cut: XBADGE_CUT, over: XBADGE },
  'status.network.wired': { cat:'status', label:'Rede cabeada',
    gtk:'network-wired-symbolic', qt:'network-wired', on: WIRED.on, cut: WIRED.cut },
  'status.network.disconnected': { cat:'status', label:'Rede desconectada',
    gtk:'network-wired-disconnected-symbolic', qt:'network-disconnect',
    on: WIRED.on, cut: WIRED.cut.concat(XBADGE_CUT), over: XBADGE },
  'status.network.activity': { cat:'status', label:'Tráfego de rede', legacy:'net',
    gtk:'network-transmit-receive-symbolic', qt:'network-transmit-receive', aliases:['net','resource.network'],
    on: [[4,2,2,1],[3,3,4,1],[2,4,6,1],[4,5,2,5],[10,6,2,5],[8,11,6,1],[9,12,4,1],[10,13,2,1]] },
  'status.vpn.connected': { cat:'status', label:'VPN conectada', legacy:'vpn',
    gtk:'network-vpn-symbolic', qt:'network-vpn', aliases:['vpn'],
    on: SHIELD.concat(dl(5,7,1,1,3,2), dl(8,8,1,-1,3,2)) },

  /* --- bluetooth --- */
  'status.bluetooth.active': { cat:'status', label:'Bluetooth ativo', legacy:'bt',
    gtk:'bluetooth-active-symbolic', qt:'network-bluetooth-activated-symbolic', aliases:['bt'], on: BT },
  'status.bluetooth.off': { cat:'status', label:'Bluetooth desligado',
    gtk:'bluetooth-disabled-symbolic', qt:'network-bluetooth-inactive-symbolic', on: BT, cut: SLASH_CUT, over: SLASH },

  /* --- áudio --- */
  'status.audio.high': { cat:'status', label:'Volume alto', legacy:'volume',
    gtk:'audio-volume-high-symbolic', qt:'audio-volume-high', aliases:['volume'],
    on: SPEAKER.concat(AW1, AW2, AW3) },
  'status.audio.muted': { cat:'status', label:'Áudio mudo',
    gtk:'audio-volume-muted-symbolic', qt:'audio-volume-muted',
    on: SPEAKER.concat(dl(9,5,1,1,4,2), dl(12,5,-1,1,4,2)) },
  'status.microphone.high': { cat:'status', label:'Microfone ativo', legacy:'mic',
    gtk:'audio-input-microphone-symbolic', qt:'audio-input-microphone', aliases:['mic'], on: MIC },
  'status.microphone.muted': { cat:'status', label:'Microfone mudo',
    gtk:'microphone-disabled-symbolic', qt:'microphone-sensitivity-muted-symbolic',
    on: MIC, cut: SLASH_CUT, over: SLASH },

  /* --- energia --- */
  'status.battery.low': { cat:'status', label:'Bateria baixa',
    gtk:'battery-low-symbolic', qt:'battery-low', on: BATT_SHELL.concat([[2,6,2,4]]) },
  'status.battery.good': { cat:'status', label:'Bateria boa', legacy:'battery',
    gtk:'battery-good-symbolic', qt:'battery-good', aliases:['battery'], on: BATT_SHELL.concat([[2,6,7,4]]) },
  'status.battery.full': { cat:'status', label:'Bateria cheia',
    gtk:'battery-full-symbolic', qt:'battery-full', on: BATT_SHELL.concat([[2,6,10,4]]) },
  'status.battery.charging': { cat:'status', label:'Carregando',
    gtk:'battery-good-charging-symbolic', qt:'battery-good-charging',
    on: BATT_SHELL.concat([[2,6,7,4]]), cut: BOLT_CUT, over: BOLT },
  'status.brightness.display.high': { cat:'status', label:'Brilho da tela', legacy:'brightness',
    gtk:'display-brightness-symbolic', qt:'video-display-brightness-symbolic', aliases:['brightness'],
    on: [[5,5,6,6],[7,1,2,3],[7,12,2,3],[1,7,3,2],[12,7,3,2],[2,2,2,2],[12,2,2,2],[2,12,2,2],[12,12,2,2]] },

  /* --- recursos --- */
  'resource.cpu': { cat:'status', label:'CPU', legacy:'cpu',
    gtk:'utilities-system-monitor-symbolic', qt:'cpu-symbolic', aliases:['cpu'],
    on: [[4,4,8,8],[6,1,1,3],[9,1,1,3],[6,12,1,3],[9,12,1,3],[1,6,3,1],[1,9,3,1],[12,6,3,1],[12,9,3,1]],
    cut: [[6,6,4,4]], over: [[7,7,2,2]] },
  'resource.memory': { cat:'status', label:'Memória', legacy:'ram',
    gtk:'memory-symbolic', qt:'media-flash-memory-stick', aliases:['ram'],
    on: [[1,4,14,1],[1,9,14,1],[1,5,1,4],[14,5,1,4],[3,6,4,2],[9,6,4,2],[2,11,2,2],[5,11,2,2],[9,11,2,2],[12,11,2,2]] },

  /* --- notificações --- */
  'notification.active': { cat:'status', label:'Notificações', legacy:'bell',
    gtk:'preferences-system-notifications-symbolic', qt:'notifications-symbolic', aliases:['bell'], on: BELL },
  'notification.unread': { cat:'status', label:'Não lidas',
    gtk:'notification-new-symbolic', qt:'notifications-symbolic',
    on: BELL, cut: [[10,0,6,6]], over: [[11,1,4,4]] },
  'notification.clear': { cat:'actions', label:'Limpar notificações',
    gtk:'edit-clear-all-symbolic', qt:'edit-clear-all',
    on: [[2,2,12,2],[2,6,10,2],[2,10,5,2]].concat(dl(9,8,1,1,4,2), dl(12,8,-1,1,4,2)) },

  /* --- diálogos --- */
  'dialog.information': { cat:'status', label:'Informação',
    gtk:'dialog-information-symbolic', qt:'dialog-information', on: DISC12, cut: [[7,4,2,2],[7,7,2,5]] },
  'dialog.warning': { cat:'status', label:'Aviso',
    gtk:'dialog-warning-symbolic', qt:'dialog-warning',
    on: [[7,2,2,1],[6,3,4,2],[5,5,6,2],[4,7,8,2],[3,9,10,2],[2,11,12,2],[1,13,14,1]], cut: [[7,5,2,5],[7,11,2,2]] },
  'dialog.error': { cat:'status', label:'Erro',
    gtk:'dialog-error-symbolic', qt:'dialog-error',
    on: DISC12, cut: dl(5,5,1,1,5,2).concat(dl(9,5,-1,1,5,2)) },
  'status.icon-missing': { cat:'status', label:'Ícone ausente',
    gtk:'image-missing-symbolic', qt:'unknown', aliases:['action.image.missing'],
    on: [[2,2,12,1],[2,13,12,1],[2,3,1,10],[13,3,1,10],[6,5,4,2],[9,7,2,2],[7,9,2,2],[7,11,2,2]] },

  /* --- sessão --- */
  'session.lock': { cat:'actions', label:'Bloquear', legacy:'lock',
    gtk:'system-lock-screen-symbolic', qt:'system-lock-screen', aliases:['lock'],
    on: [[5,2,6,1],[4,3,1,3],[11,3,1,3],[3,6,10,8]], cut: [[7,8,2,4]] },
  'session.logout': { cat:'actions', label:'Encerrar sessão',
    gtk:'system-log-out-symbolic', qt:'application-exit-symbolic',
    on: [[1,2,8,1],[1,13,8,1],[1,3,1,10],[8,3,1,4],[8,9,1,4],[5,7,6,2]].concat(arrowHeadR(11,8)) },
  'session.reboot': { cat:'actions', label:'Reiniciar',
    gtk:'system-reboot-symbolic', qt:'system-reboot',
    on: [[6,2,4,1],[4,3,2,1],[3,4,1,1],[2,5,1,6],[13,5,1,6],[3,11,1,1],[12,11,1,1],[4,12,2,1],[10,12,2,1],[6,13,4,1],[11,1,4,1],[12,2,3,1],[13,3,2,1],[14,4,1,1]] },
  'session.shutdown': { cat:'actions', label:'Desligar', legacy:'power',
    gtk:'system-shutdown-symbolic', qt:'system-shutdown', aliases:['power'],
    on: [[4,3,2,1],[10,3,2,1],[3,4,1,1],[12,4,1,1],[2,5,1,6],[13,5,1,6],[3,11,1,1],[12,11,1,1],[4,12,2,1],[10,12,2,1],[6,13,4,1],[7,1,2,6]] },

  /* --- mídia --- */
  'media.play': { cat:'actions', label:'Reproduzir', legacy:'play',
    gtk:'media-playback-start-symbolic', qt:'media-playback-start', aliases:['play'],
    on: [[3,3,1,1],[3,4,3,1],[3,5,5,1],[3,6,7,1],[3,7,9,1],[3,8,11,1],[3,9,9,1],[3,10,7,1],[3,11,5,1],[3,12,3,1],[3,13,1,1]] },
  'media.pause': { cat:'actions', label:'Pausar', legacy:'pause',
    gtk:'media-playback-pause-symbolic', qt:'media-playback-pause', aliases:['pause'],
    on: [[4,3,3,10],[9,3,3,10]] },
  'media.next': { cat:'actions', label:'Próxima', legacy:'next', rtl: true,
    gtk:'media-skip-forward-symbolic', qt:'media-skip-forward', aliases:['next'],
    on: triRight(2,5,8).concat(triRight(7,5,8), [[12,4,2,9]]) },
  'media.previous': { cat:'actions', label:'Anterior', legacy:'prev', rtl: true,
    gtk:'media-skip-backward-symbolic', qt:'media-skip-backward', aliases:['prev'],
    on: triLeft(13,5,8).concat(triLeft(8,5,8), [[2,4,2,9]]) },

  /* --- ações --- */
  'action.search': { cat:'actions', label:'Buscar', legacy:'search',
    gtk:'system-search-symbolic', qt:'edit-find-symbolic', aliases:['search','edit-find-symbolic'],
    on: [[4,2,4,1],[3,3,1,1],[8,3,1,1],[2,4,1,4],[9,4,1,4],[3,8,1,1],[8,8,1,1],[4,9,4,1]].concat(dl(9,9,1,1,4,2)) },
  'action.confirm': { cat:'actions', label:'Confirmar', legacy:'check',
    gtk:'object-select-symbolic', qt:'dialog-ok-symbolic', aliases:['check','emblem-ok-symbolic'],
    on: dl(3,7,1,1,4,2).concat(dl(7,9,1,-1,6,2)) },
  'action.close': { cat:'actions', label:'Fechar', legacy:'x',
    gtk:'window-close-symbolic', qt:'window-close', aliases:['x','window.close'],
    on: dl(3,3,1,1,9,2).concat(dl(11,3,-1,1,9,2)) },
  'action.cancel': { cat:'actions', label:'Cancelar',
    gtk:'dialog-cancel-symbolic', qt:'dialog-cancel',
    on: RING12.concat(dl(4,4,1,1,7,2)) },

  /* --- launcher / apps --- */
  'app.terminal': { cat:'apps', label:'Terminal',
    gtk:'utilities-terminal', qt:'utilities-terminal',
    on: [[1,2,14,2],[1,4,1,9],[14,4,1,9],[1,13,14,1],[3,6,2,2],[5,8,2,2],[3,10,2,2],[8,10,4,2]] },
  'app.files': { cat:'apps', label:'Arquivos',
    gtk:'system-file-manager', qt:'system-file-manager',
    on: [[1,3,6,2],[1,5,14,9]], cut: [[2,7,12,1]] },
  'app.web': { cat:'apps', label:'Navegador',
    gtk:'web-browser', qt:'internet-web-browser',
    on: RING12.concat([[3,7,10,1],[5,4,1,8],[10,4,1,8]]) },
  'app.code': { cat:'apps', label:'Editor de código',
    gtk:'text-editor', qt:'accessories-text-editor',
    on: dl(6,4,-1,1,5,2).concat(dl(2,8,1,1,5,2), dl(9,4,1,1,5,2), dl(13,8,-1,1,5,2)) },
  'app.video': { cat:'apps', label:'Vídeo',
    gtk:'applications-multimedia', qt:'applications-multimedia',
    on: [[1,3,14,10]],
    cut: [[2,4,1,2],[2,7,1,2],[2,10,1,2],[13,4,1,2],[13,7,1,2],[13,10,1,2]].concat(triRight(6,4,8)) },
  'app.music': { cat:'apps', label:'Música',
    gtk:'multimedia-audio-player', qt:'multimedia-audio-player',
    on: [[5,10,5,4],[9,2,2,9],[11,2,3,2],[13,4,1,3]] },
  'app.image': { cat:'apps', label:'Imagens',
    gtk:'applications-graphics', qt:'applications-graphics',
    on: [[1,3,14,1],[1,12,14,1],[1,4,1,8],[14,4,1,8],[3,5,2,2],[2,11,12,1],[4,10,8,1],[6,9,4,1],[7,8,2,1]] },
  'app.mail': { cat:'apps', label:'E-mail',
    gtk:'internet-mail', qt:'internet-mail',
    on: [[1,4,14,1],[1,11,14,1],[1,5,1,6],[14,5,1,6],[2,5,1,1],[3,6,1,1],[4,7,1,1],[5,8,1,1],[6,9,1,1],[7,10,2,1],[9,9,1,1],[10,8,1,1],[11,7,1,1],[12,6,1,1],[13,5,1,1]] },
  'app.calculator': { cat:'apps', label:'Calculadora',
    gtk:'accessories-calculator', qt:'accessories-calculator',
    on: [[2,1,12,1],[2,14,12,1],[2,2,1,12],[13,2,1,12],[4,3,8,3],[4,8,2,2],[7,8,2,2],[10,8,2,2],[4,11,2,2],[7,11,2,2],[10,11,2,2]] },
  'app.settings': { cat:'apps', label:'Configurações',
    gtk:'preferences-system', qt:'configure',
    on: [[2,3,12,2],[2,7,12,2],[2,11,12,2]],
    cut: [[8,1,5,6],[3,5,5,6],[9,9,5,6]], over: [[9,2,3,4],[4,6,3,4],[10,10,3,4]] },
  'app.wallpaper': { cat:'apps', label:'Papel de parede',
    gtk:'preferences-desktop-wallpaper', qt:'preferences-desktop-wallpaper',
    on: [[1,1,14,1],[1,10,14,1],[1,2,1,8],[14,2,1,8],[11,3,2,2],[2,8,12,1],[4,7,8,1],[6,6,4,1],[7,5,2,1],[7,11,2,3],[4,14,8,2]] },
  'app.appearance.dark': { cat:'apps', label:'Tema escuro',
    gtk:'weather-clear-night-symbolic', qt:'weather-clear-night',
    on: DISC12, cut: DISC12.map((r) => [r[0] + 4, r[1] - 2, r[2], r[3]]) },
  'app.generic': { cat:'apps', label:'Aplicativo genérico',
    gtk:'application-x-executable', qt:'application-x-executable',
    on: [[2,2,12,1],[2,13,12,1],[2,3,1,10],[13,3,1,10],[7,4,2,1],[6,5,4,1],[5,6,6,1],[4,7,8,1],[4,8,8,1],[5,9,6,1],[6,10,4,1],[7,11,2,1]] },
};

/* alias-only entry: window.close reuses action.close geometry */
ICONS['window.close'] = Object.assign({}, ICONS['action.close'], { label: 'Fechar janela', hidden: true });

/* ---------- battery ranges ---------- */
export function batteryIcon(level, charging) {
  const n = Math.round(level / 10);
  const fill = n > 0 ? [[2, 6, n, 4]] : [];
  const base = BATT_SHELL.concat(fill);
  const id = 'status.battery.' + level + (charging ? '.charging' : '');
  return {
    id,
    cat: 'status',
    label: level + '%' + (charging ? ' carregando' : ''),
    gtk: 'battery-level-' + level + (charging ? '-charging' : '') + '-symbolic',
    qt: 'battery-' + (charging ? 'charging-' : '') + String(level).padStart(3, '0'),
    on: base,
    cut: charging ? BOLT_CUT : [],
    over: charging ? BOLT : [],
  };
}
export const BATTERY_LEVELS = [0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100];

/* ---------- export helpers ---------- */
const rectStr = (a) =>
  a.map((r) => '<rect x="' + r[0] + '" y="' + r[1] + '" width="' + r[2] + '" height="' + r[3] + '"/>').join('');

export function svgFor(icon, opt) {
  opt = opt || {};
  const color = opt.color || 'currentColor';
  const size = opt.size || 16;
  const on = icon.on || [], cut = icon.cut || [], over = icon.over || [];
  let body;
  if (cut.length) {
    body =
      '<mask id="k" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16">' +
      '<rect width="16" height="16" fill="#fff"/><g fill="#000">' + rectStr(cut) + '</g></mask>' +
      '<g mask="url(#k)">' + rectStr(on) + '</g>' + rectStr(over);
  } else {
    body = rectStr(on) + rectStr(over);
  }
  return (
    '<svg xmlns="http://www.w3.org/2000/svg" width="' + size + '" height="' + size +
    '" viewBox="0 0 16 16" fill="' + color + '" shape-rendering="crispEdges">' + body + '</svg>'
  );
}

export function dataUrl(icon, opt) {
  return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svgFor(icon, opt));
}

export const GROUPS = [
  { key: 'net', title: 'Rede e conectividade', ids: ['status.wifi.connected','status.wifi.off','status.wifi.disconnected','status.network.wired','status.network.disconnected','status.network.activity','status.vpn.connected','status.bluetooth.active','status.bluetooth.off'] },
  { key: 'av', title: 'Áudio e entrada', ids: ['status.audio.high','status.audio.muted','status.microphone.high','status.microphone.muted'] },
  { key: 'pwr', title: 'Energia, brilho e recursos', ids: ['status.battery.low','status.battery.good','status.battery.full','status.battery.charging','status.brightness.display.high','resource.cpu','resource.memory'] },
  { key: 'sys', title: 'Sessão', ids: ['session.lock','session.logout','session.reboot','session.shutdown'] },
  { key: 'med', title: 'Mídia', ids: ['media.play','media.pause','media.previous','media.next'] },
  { key: 'act', title: 'Ações e janela', ids: ['action.search','action.confirm','action.cancel','action.close'] },
  { key: 'not', title: 'Notificações e diálogos', ids: ['notification.active','notification.unread','notification.clear','dialog.information','dialog.warning','dialog.error','status.icon-missing'] },
  { key: 'app', title: 'Launcher', ids: ['app.terminal','app.files','app.web','app.code','app.video','app.music','app.image','app.mail','app.calculator','app.settings','app.wallpaper','app.appearance.dark','app.generic'] },
];

/* ================= FASE 2 — P1 sistema ================= */
const KBD_ON = [[1,9,14,5]];
const KBD_CUT = [[3,10,2,1],[6,10,2,1],[9,10,2,1],[12,10,1,1],[3,12,9,1]];
const GAUGE = [[5,3,6,1],[3,4,2,1],[11,4,2,1],[2,5,1,5],[13,5,1,5],[2,10,3,1],[11,10,3,1],[7,11,2,2]];
const HEADBAND = [[5,1,6,1],[3,2,2,1],[11,2,2,1],[2,3,1,3],[13,3,1,3]];

Object.assign(ICONS, {
  /* --- Wi-Fi: níveis --- */
  'status.wifi.weak': { cat:'status', label:'Sinal fraco',
    gtk:'network-wireless-signal-weak-symbolic', qt:'network-wireless-connected-25', on: W_DOT },
  'status.wifi.ok': { cat:'status', label:'Sinal razoável',
    gtk:'network-wireless-signal-ok-symbolic', qt:'network-wireless-connected-50', on: W_DOT.concat(W_A1) },
  'status.wifi.good': { cat:'status', label:'Sinal bom',
    gtk:'network-wireless-signal-good-symbolic', qt:'network-wireless-connected-75', on: W_DOT.concat(W_A1, W_A2) },
  'status.wifi.excellent': { cat:'status', label:'Sinal excelente',
    gtk:'network-wireless-signal-excellent-symbolic', qt:'network-wireless-connected-100-symbolic', on: WIFI },
  'status.wifi.acquiring': { cat:'status', label:'Procurando rede',
    gtk:'network-wireless-acquiring-symbolic', qt:'network-wireless-acquiring',
    on: W_DOT.concat(W_A1, [[5,5,2,1],[9,5,2,1],[3,2,2,1],[7,2,2,1],[11,2,2,1]]) },
  'status.wifi.hotspot': { cat:'status', label:'Ponto de acesso',
    gtk:'network-wireless-hotspot-symbolic', qt:'network-wireless-hotspot',
    on: [[7,4,2,2],[5,3,1,4],[10,3,1,4],[3,2,1,6],[12,2,1,6],[7,7,2,6],[5,13,6,1]] },
  'status.wifi.locked': { cat:'status', label:'Rede protegida',
    gtk:'network-wireless-encrypted-symbolic', qt:'network-wireless-secure',
    on: WIFI, cut: LOCK_BADGE_CUT, over: LOCK_BADGE },

  /* --- rede --- */
  'status.network.connected': { cat:'status', label:'Rede conectada',
    gtk:'network-wired-symbolic', qt:'network-connect',
    on: WIRED.on, cut: WIRED.cut.concat(CHECK_BADGE_CUT), over: CHECK_BADGE },
  'status.network.transmit': { cat:'status', label:'Enviando',
    gtk:'network-transmit-symbolic', qt:'network-transmit',
    on: [[7,2,2,1],[6,3,4,1],[5,4,6,1],[4,5,8,1],[6,6,4,8]] },
  'status.network.receive': { cat:'status', label:'Recebendo',
    gtk:'network-receive-symbolic', qt:'network-receive',
    on: [[6,2,4,8],[4,10,8,1],[5,11,6,1],[6,12,4,1],[7,13,2,1]] },

  /* --- VPN --- */
  'status.vpn.off': { cat:'status', label:'VPN desligada',
    gtk:'network-vpn-disconnected-symbolic', qt:'network-vpn-disconnected',
    on: SHIELD, cut: SLASH_CUT, over: SLASH },
  'status.vpn.connecting': { cat:'status', label:'VPN conectando',
    gtk:'network-vpn-acquiring-symbolic', qt:'network-vpn-acquiring',
    on: SHIELD.concat([[4,6,2,2],[7,6,2,2],[10,6,2,2]]) },
  'status.vpn.locked': { cat:'status', label:'VPN travada',
    gtk:'network-vpn-symbolic', qt:'network-vpn-lock',
    on: SHIELD.concat([[6,4,4,1],[6,5,1,1],[9,5,1,1],[5,6,6,4]]), cut: [[7,8,2,2]] },
  'status.vpn.unlocked': { cat:'status', label:'VPN destravada',
    gtk:'network-vpn-symbolic', qt:'network-vpn-unlock',
    on: SHIELD.concat([[7,3,4,1],[10,4,1,2],[5,6,6,4]]), cut: [[7,8,2,2]] },

  /* --- Bluetooth --- */
  'status.bluetooth.inactive': { cat:'status', label:'Bluetooth ocioso',
    gtk:'bluetooth-symbolic', qt:'network-bluetooth',
    on: [[7,2,1,12]].concat(dl(8,2,1,1,4,1), dl(11,5,-1,1,4,1), dl(8,7,1,1,4,1), dl(11,10,-1,1,4,1)) },
  'status.bluetooth.connected': { cat:'status', label:'Bluetooth conectado',
    gtk:'bluetooth-active-symbolic', qt:'network-bluetooth-activated',
    on: BT, cut: CHECK_BADGE_CUT, over: CHECK_BADGE },

  /* --- áudio --- */
  'status.audio.low': { cat:'status', label:'Volume baixo',
    gtk:'audio-volume-low-symbolic', qt:'audio-volume-low', on: SPEAKER.concat(AW1) },
  'status.audio.medium': { cat:'status', label:'Volume médio',
    gtk:'audio-volume-medium-symbolic', qt:'audio-volume-medium', on: SPEAKER.concat(AW1, AW2) },
  'device.audio.speaker': { cat:'status', label:'Caixa de som',
    gtk:'audio-speakers-symbolic', qt:'audio-speakers',
    on: [[3,1,10,1],[3,14,10,1],[3,2,1,12],[12,2,1,12],[7,3,2,2],[6,7,4,1],[5,8,1,3],[10,8,1,3],[6,11,4,1],[7,9,2,1]] },
  'device.audio.headphones': { cat:'status', label:'Fones de ouvido',
    gtk:'audio-headphones-symbolic', qt:'audio-headphones',
    on: HEADBAND.concat([[1,6,4,7],[11,6,4,7]]) },
  'device.audio.headset': { cat:'status', label:'Headset',
    gtk:'audio-headset-symbolic', qt:'audio-headset',
    on: HEADBAND.concat([[1,6,3,7],[12,6,3,7],[10,12,2,1],[7,13,3,1],[5,12,2,2]]) },
  'device.audio.output': { cat:'status', label:'Saída de áudio',
    gtk:'audio-card-symbolic', qt:'audio-card',
    on: [[7,1,2,7],[5,8,6,6]], cut: [[7,3,2,1],[7,5,2,1]] },

  /* --- microfone --- */
  'status.microphone.low': { cat:'status', label:'Sensibilidade baixa',
    gtk:'microphone-sensitivity-low-symbolic', qt:'microphone-sensitivity-low',
    on: MIC, cut: [[6,2,4,4]] },
  'status.microphone.medium': { cat:'status', label:'Sensibilidade média',
    gtk:'microphone-sensitivity-medium-symbolic', qt:'microphone-sensitivity-medium',
    on: MIC, cut: [[6,2,4,2]] },
  'device.microphone.input': { cat:'status', label:'Entrada de áudio',
    gtk:'audio-input-microphone-symbolic', qt:'audio-input-microphone',
    on: MIC.concat([[13,3,2,2],[13,6,2,2],[13,9,2,2]]) },

  /* --- bateria e energia --- */
  'status.battery.missing': { cat:'status', label:'Sem bateria',
    gtk:'battery-missing-symbolic', qt:'battery-missing',
    on: BATT_SHELL.concat(dl(5,6,1,1,4,1), dl(8,6,-1,1,4,1)) },
  'status.battery.empty': { cat:'status', label:'Bateria vazia',
    gtk:'battery-empty-symbolic', qt:'battery-000', on: BATT_SHELL },
  'status.battery.caution': { cat:'status', label:'Bateria crítica',
    gtk:'battery-caution-symbolic', qt:'battery-caution',
    on: BATT_SHELL.concat([[2,6,2,4],[7,6,2,2],[7,9,2,1]]) },
  'status.battery.charged': { cat:'status', label:'Carregada',
    gtk:'battery-full-charged-symbolic', qt:'battery-full-charged',
    on: BATT_SHELL.concat([[2,6,10,4]]), cut: [[4,7,1,1],[5,8,1,1],[6,7,1,1],[7,6,1,1]] },
  'status.power.ac': { cat:'status', label:'Na tomada',
    gtk:'ac-adapter-symbolic', qt:'ac-adapter',
    on: [[5,1,2,4],[9,1,2,4],[3,5,10,5],[7,10,2,5]], cut: [[5,7,6,1]] },
  'profile.power.powersave': { cat:'status', label:'Economia',
    gtk:'power-profile-power-saver-symbolic', qt:'power-profile-power-saver',
    on: GAUGE.concat(dl(4,6,1,1,5,2)) },
  'profile.power.balanced': { cat:'status', label:'Equilibrado',
    gtk:'power-profile-balanced-symbolic', qt:'power-profile-balanced',
    on: GAUGE.concat([[7,5,2,6]]) },
  'profile.power.performance': { cat:'status', label:'Desempenho',
    gtk:'power-profile-performance-symbolic', qt:'power-profile-performance',
    on: GAUGE.concat(dl(11,6,-1,1,5,2)) },

  /* --- brilho e recursos --- */
  'status.brightness.display.low': { cat:'status', label:'Brilho baixo',
    gtk:'display-brightness-low-symbolic', qt:'video-display-brightness-low-symbolic',
    on: [[6,6,4,4],[7,2,2,2],[7,12,2,2],[2,7,2,2],[12,7,2,2]] },
  'status.brightness.keyboard.low': { cat:'status', label:'Teclado, brilho baixo',
    gtk:'keyboard-brightness-low-symbolic', qt:'input-keyboard-brightness-low',
    on: KBD_ON.concat([[7,3,2,3],[4,4,2,2],[10,4,2,2]]), cut: KBD_CUT },
  'status.brightness.keyboard.high': { cat:'status', label:'Teclado, brilho alto',
    gtk:'keyboard-brightness-symbolic', qt:'input-keyboard-brightness',
    on: KBD_ON.concat([[7,2,2,4],[3,3,2,2],[11,3,2,2],[5,0,2,2],[9,0,2,2]]), cut: KBD_CUT },
  'resource.disk': { cat:'status', label:'Disco',
    gtk:'drive-harddisk-symbolic', qt:'drive-harddisk',
    on: [[1,3,14,1],[1,12,14,1],[1,4,1,8],[14,4,1,8],[6,6,4,1],[5,7,1,2],[10,7,1,2],[6,9,4,1],[7,7,2,2],[11,10,2,1]] },
  'resource.temperature': { cat:'status', label:'Temperatura',
    gtk:'temperature-symbolic', qt:'temperature',
    on: [[6,1,4,1],[6,2,1,8],[9,2,1,8],[5,10,6,1],[4,11,1,3],[11,11,1,3],[5,14,6,1],[7,5,2,6],[11,3,2,1],[11,6,2,1]] },

  /* --- notificações --- */
  'notification.empty': { cat:'status', label:'Sem notificações',
    gtk:'notifications-symbolic', qt:'notifications', on: BELL, cut: [[5,5,6,4]] },
  'notification.disabled': { cat:'status', label:'Notificações desativadas',
    gtk:'notifications-disabled-symbolic', qt:'notifications-disabled',
    on: BELL, cut: SLASH_CUT, over: SLASH },
  'notification.critical': { cat:'status', label:'Notificação crítica',
    gtk:'notification-symbolic', qt:'notifications-alert',
    on: BELL, cut: [[7,5,2,3],[7,9,2,1]] },

  /* --- sessão --- */
  'session.suspend': { cat:'actions', label:'Suspender',
    gtk:'system-suspend-symbolic', qt:'system-suspend',
    on: RING12.concat([[5,6,2,5],[9,6,2,5]]) },
  'session.hibernate': { cat:'actions', label:'Hibernar',
    gtk:'system-hibernate-symbolic', qt:'system-hibernate',
    on: [[7,1,2,6],[4,7,8,1],[5,8,6,1],[6,9,4,1],[7,10,2,1],[2,13,12,1],[2,10,1,4],[13,10,1,4]] },
});

export const GROUPS_P1SYS = [
  { key: 'wifi', title: 'Wi-Fi — níveis e modos', ids: ['status.wifi.weak','status.wifi.ok','status.wifi.good','status.wifi.excellent','status.wifi.acquiring','status.wifi.hotspot','status.wifi.locked'] },
  { key: 'net', title: 'Rede e VPN', ids: ['status.network.connected','status.network.transmit','status.network.receive','status.vpn.off','status.vpn.connecting','status.vpn.locked','status.vpn.unlocked'] },
  { key: 'bt', title: 'Bluetooth', ids: ['status.bluetooth.inactive','status.bluetooth.connected'] },
  { key: 'aud', title: 'Áudio e dispositivos', ids: ['status.audio.low','status.audio.medium','device.audio.speaker','device.audio.headphones','device.audio.headset','device.audio.output'] },
  { key: 'mic', title: 'Microfone', ids: ['status.microphone.low','status.microphone.medium','device.microphone.input'] },
  { key: 'bat', title: 'Bateria e energia', ids: ['status.battery.missing','status.battery.empty','status.battery.caution','status.battery.charged','status.power.ac','profile.power.powersave','profile.power.balanced','profile.power.performance'] },
  { key: 'res', title: 'Brilho e recursos', ids: ['status.brightness.display.low','status.brightness.keyboard.low','status.brightness.keyboard.high','resource.disk','resource.temperature'] },
  { key: 'notsys', title: 'Notificações e sessão', ids: ['notification.empty','notification.disabled','notification.critical','session.suspend','session.hibernate'] },
];

/* ================= FASE 3 — P1 ações GTK/Qt ================= */
const aU = (y) => [[7,y,2,1],[6,y+1,4,1],[5,y+2,6,1],[4,y+3,8,1]];
const aD = (y) => [[4,y,8,1],[5,y+1,6,1],[6,y+2,4,1],[7,y+3,2,1]];
const aL = (x) => [[x,7,1,2],[x+1,6,1,4],[x+2,5,1,6],[x+3,4,1,8]];
const aR = (x) => [[x,4,1,8],[x+1,5,1,6],[x+2,6,1,4],[x+3,7,1,2]];
const ring4 = (x, y) => [[x+1,y,2,1],[x,y+1,1,2],[x+3,y+1,1,2],[x+1,y+3,2,1]];
const MAGN = [[4,2,4,1],[3,3,1,1],[8,3,1,1],[2,4,1,4],[9,4,1,4],[3,8,1,1],[8,8,1,1],[4,9,4,1]].concat(dl(9,9,1,1,4,2));
const DOC = [[3,1,10,1],[3,14,10,1],[3,2,1,12],[12,2,1,12]];
const FLOPPY_ON = [[1,2,14,12]];
const FLOPPY_CUT = [[4,3,7,4],[3,9,10,5]];
const FLOPPY_OVER = [[9,4,2,3],[5,10,6,1],[5,12,6,1]];
const TRIROT_BOX = [[3,8,10,7]];
const TRIROT_ARC = [[6,3,4,1],[5,4,1,1],[10,4,1,1],[4,5,1,2],[11,5,1,2]];
const CLEARLINES = [[2,2,12,2],[2,6,10,2],[2,10,5,2]].concat(dl(9,8,1,1,4,2), dl(12,8,-1,1,4,2));

Object.assign(ICONS, {
  /* --- navegação --- */
  'action.navigation.back': { cat:'actions', label:'Voltar', rtl:true,
    gtk:'go-previous-symbolic', qt:'go-previous', on: aL(2).concat([[6,7,8,2]]) },
  'action.navigation.forward': { cat:'actions', label:'Avançar', rtl:true,
    gtk:'go-next-symbolic', qt:'go-next', on: aR(10).concat([[2,7,8,2]]) },
  'action.navigation.up': { cat:'actions', label:'Acima',
    gtk:'go-up-symbolic', qt:'go-up', on: aU(2).concat([[7,5,2,9]]) },
  'action.navigation.down': { cat:'actions', label:'Abaixo',
    gtk:'go-down-symbolic', qt:'go-down', on: aD(10).concat([[7,2,2,9]]) },
  'action.navigation.home': { cat:'actions', label:'Início',
    gtk:'go-home-symbolic', qt:'go-home', aliases:['house-symbolic'],
    on: [[7,1,2,1],[6,2,4,1],[5,3,6,1],[4,4,8,1],[3,5,10,1],[2,6,12,1],[3,7,10,7]], cut: [[6,9,4,5]] },
  'action.navigation.refresh': { cat:'actions', label:'Recarregar',
    gtk:'view-refresh-symbolic', qt:'view-refresh',
    on: [[6,2,4,1],[4,3,2,1],[3,4,1,1],[2,5,1,6],[13,5,1,6],[3,11,1,1],[12,11,1,1],[4,12,2,1],[10,12,2,1],[6,13,4,1],[11,1,4,1],[12,2,3,1],[13,3,2,1],[14,4,1,1]] },
  'action.navigation.stop': { cat:'actions', label:'Parar',
    gtk:'process-stop-symbolic', qt:'process-stop',
    on: [[5,2,6,1],[4,3,8,1],[3,4,10,1],[2,5,12,6],[3,11,10,1],[4,12,8,1],[5,13,6,1]], cut: [[4,7,8,2]] },
  'action.search.next': { cat:'actions', label:'Próxima ocorrência',
    gtk:'go-down-symbolic', qt:'go-down', on: aD(9).concat([[7,3,2,6]]) },
  'action.search.previous': { cat:'actions', label:'Ocorrência anterior',
    gtk:'go-up-symbolic', qt:'go-up', on: aU(3).concat([[7,6,2,6]]) },
  'action.search.clear': { cat:'actions', label:'Limpar busca',
    gtk:'edit-clear-symbolic', qt:'edit-clear',
    on: [[5,3,10,1],[5,12,10,1],[14,4,1,8],[4,4,1,1],[3,5,1,1],[2,6,1,1],[1,7,1,2],[2,9,1,1],[3,10,1,1],[4,11,1,1]].concat(dl(7,6,1,1,4,1), dl(10,6,-1,1,4,1)) },

  /* --- documento --- */
  'action.document.new': { cat:'actions', label:'Novo',
    gtk:'document-new-symbolic', qt:'document-new', on: DOC.concat([[7,5,2,6],[5,7,6,2]]) },
  'action.document.open': { cat:'actions', label:'Abrir',
    gtk:'document-open-symbolic', qt:'document-open',
    on: [[1,3,6,2],[1,5,14,9]], cut: aU(7).concat([[7,10,2,3]]) },
  'action.document.save': { cat:'actions', label:'Salvar',
    gtk:'document-save-symbolic', qt:'document-save',
    on: FLOPPY_ON, cut: FLOPPY_CUT, over: FLOPPY_OVER },
  'action.document.save-as': { cat:'actions', label:'Salvar como',
    gtk:'document-save-as-symbolic', qt:'document-save-as',
    on: FLOPPY_ON, cut: FLOPPY_CUT.concat([[8,7,8,9]]), over: FLOPPY_OVER.concat(dl(10,12,1,-1,4,2)) },
  'action.document.export': { cat:'actions', label:'Exportar',
    gtk:'document-export-symbolic', qt:'document-export',
    on: [[2,2,9,1],[2,13,9,1],[2,3,1,10],[5,7,6,2]].concat(aR(10)) },
  'action.document.share': { cat:'actions', label:'Compartilhar',
    gtk:'document-share-symbolic', qt:'document-share',
    on: [[11,1,4,4],[1,6,4,4],[11,11,4,4],[6,6,1,1],[7,5,1,1],[8,4,1,1],[9,3,1,1],[10,3,1,1],[6,9,1,1],[7,10,1,1],[8,11,1,1],[9,12,1,1],[10,12,1,1],[5,7,1,2]] },
  'action.document.send': { cat:'actions', label:'Enviar',
    gtk:'document-send-symbolic', qt:'document-send',
    on: dl(3,12,1,-1,9,2).concat([[9,2,5,1],[13,2,1,5]]) },
  'action.document.print': { cat:'actions', label:'Imprimir',
    gtk:'document-print-symbolic', qt:'document-print',
    on: [[4,1,8,4],[1,5,14,6],[4,11,8,4]], cut: [[5,2,6,2],[5,12,6,2],[12,7,2,2]] },
  'action.document.properties': { cat:'actions', label:'Propriedades',
    gtk:'document-properties-symbolic', qt:'document-properties',
    on: DOC.concat([[7,5,2,2],[7,8,2,4]]) },

  /* --- edição --- */
  'action.edit.undo': { cat:'actions', label:'Desfazer', rtl:true,
    gtk:'edit-undo-symbolic', qt:'edit-undo',
    on: [[6,2,4,1],[10,3,2,1],[12,4,1,1],[13,5,1,6],[2,5,1,6],[3,11,1,1],[12,11,1,1],[4,12,2,1],[10,12,2,1],[6,13,4,1],[1,1,4,1],[1,2,3,1],[1,3,2,1],[1,4,1,1]] },
  'action.edit.redo': { cat:'actions', label:'Refazer', rtl:true,
    gtk:'edit-redo-symbolic', qt:'edit-redo',
    on: [[6,2,4,1],[4,3,2,1],[3,4,1,1],[2,5,1,6],[13,5,1,6],[3,11,1,1],[12,11,1,1],[4,12,2,1],[10,12,2,1],[6,13,4,1],[11,1,4,1],[12,2,3,1],[13,3,2,1],[14,4,1,1]] },
  'action.edit.cut': { cat:'actions', label:'Recortar',
    gtk:'edit-cut-symbolic', qt:'edit-cut',
    on: dl(3,1,1,1,6,2).concat(dl(11,1,-1,1,6,2), dl(6,7,-1,1,2,2), dl(8,7,1,1,2,2),
      [[3,10,3,1],[2,11,1,3],[6,11,1,3],[3,14,3,1],[10,10,3,1],[9,11,1,3],[13,11,1,3],[10,14,3,1]]) },
  'action.edit.copy': { cat:'actions', label:'Copiar',
    gtk:'edit-copy-symbolic', qt:'edit-copy',
    on: [[5,1,10,1],[5,10,10,1],[5,2,1,8],[14,2,1,8]], cut: [[0,4,12,12]],
    over: [[1,5,10,1],[1,14,10,1],[1,6,1,8],[10,6,1,8]] },
  'action.edit.paste': { cat:'actions', label:'Colar',
    gtk:'edit-paste-symbolic', qt:'edit-paste',
    on: [[2,2,12,1],[2,14,12,1],[2,3,1,11],[13,3,1,11],[5,1,6,3],[5,7,6,1],[5,10,6,1]], cut: [[6,2,4,1]] },
  'action.edit.duplicate': { cat:'actions', label:'Duplicar',
    gtk:'edit-duplicate-symbolic', qt:'edit-duplicate',
    on: [[5,1,10,1],[14,2,1,8],[5,2,1,3],[1,5,10,1],[1,14,10,1],[1,6,1,8],[10,6,1,8],[5,8,2,5],[3,10,6,2]] },
  'action.edit.rename': { cat:'actions', label:'Renomear',
    gtk:'edit-rename-symbolic', qt:'edit-rename',
    on: dl(3,10,1,-1,9,3).concat([[1,12,3,3]]), cut: dl(10,4,1,-1,3,1) },
  'action.edit.delete': { cat:'actions', label:'Excluir',
    gtk:'edit-delete-symbolic', qt:'edit-delete', aliases:['user-trash-symbolic'],
    on: [[6,1,4,2],[3,3,10,2],[3,6,10,9]], cut: [[5,8,1,5],[7,8,1,5],[9,8,1,5]] },
  'action.edit.clear': { cat:'actions', label:'Limpar tudo',
    gtk:'edit-clear-all-symbolic', qt:'edit-clear-all', on: CLEARLINES },
  'action.edit.select-all': { cat:'actions', label:'Selecionar tudo',
    gtk:'edit-select-all-symbolic', qt:'edit-select-all',
    on: [[1,1,4,1],[6,1,4,1],[11,1,4,1],[1,14,4,1],[6,14,4,1],[11,14,4,1],[1,2,1,3],[1,7,1,3],[1,11,1,3],[14,2,1,3],[14,7,1,3],[14,11,1,3],[5,5,6,6]] },

  /* --- visualização --- */
  'view.grid': { cat:'actions', label:'Grade',
    gtk:'view-grid-symbolic', qt:'view-list-icons',
    on: [[2,2,5,5],[9,2,5,5],[2,9,5,5],[9,9,5,5]] },
  'view.list': { cat:'actions', label:'Lista',
    gtk:'view-list-symbolic', qt:'view-list-text',
    on: [[1,3,2,2],[5,3,10,2],[1,7,2,2],[5,7,10,2],[1,11,2,2],[5,11,10,2]] },
  'view.details': { cat:'actions', label:'Detalhes',
    gtk:'view-list-details-symbolic', qt:'view-list-details',
    on: [[1,3,4,2],[7,3,8,2],[1,7,4,2],[7,7,8,2],[1,11,4,2],[7,11,8,2]] },
  'view.tree': { cat:'actions', label:'Árvore',
    gtk:'view-list-tree-symbolic', qt:'view-list-tree',
    on: [[2,2,1,11],[3,4,3,1],[3,8,3,1],[3,12,3,1],[6,3,9,2],[6,7,9,2],[6,11,9,2]] },
  'view.preview': { cat:'actions', label:'Pré-visualizar',
    gtk:'view-preview-symbolic', qt:'view-preview',
    on: [[5,4,6,1],[3,5,2,1],[11,5,2,1],[2,6,1,1],[13,6,1,1],[1,7,1,2],[14,7,1,2],[2,9,1,1],[13,9,1,1],[3,10,2,1],[11,10,2,1],[5,11,6,1],[6,6,4,4]] },
  'view.sort': { cat:'actions', label:'Ordenar',
    gtk:'view-sort-descending-symbolic', qt:'view-sort',
    on: [[1,2,9,2],[1,6,6,2],[1,10,3,2],[12,2,2,8],[10,10,6,1],[11,11,4,1],[12,12,2,1]] },
  'view.filter': { cat:'actions', label:'Filtrar',
    gtk:'view-filter-symbolic', qt:'view-filter',
    on: [[1,2,14,2],[3,5,10,2],[5,8,6,2],[6,11,4,4]] },
  'view.sidebar': { cat:'actions', label:'Barra lateral',
    gtk:'view-sidebar-symbolic', qt:'view-left-close',
    on: [[1,2,14,1],[1,13,14,1],[1,3,1,10],[14,3,1,10],[2,3,4,10]] },
  'view.split': { cat:'actions', label:'Dividir',
    gtk:'view-split-left-right-symbolic', qt:'view-split-left-right',
    on: [[1,2,14,1],[1,13,14,1],[1,3,1,10],[14,3,1,10],[7,2,2,12]] },
  'view.fullscreen': { cat:'actions', label:'Tela cheia',
    gtk:'view-fullscreen-symbolic', qt:'view-fullscreen',
    on: [[1,1,5,2],[1,1,2,5],[10,1,5,2],[13,1,2,5],[1,13,5,2],[1,10,2,5],[10,13,5,2],[13,10,2,5]] },
  'view.compact': { cat:'actions', label:'Compacto',
    gtk:'view-list-compact-symbolic', qt:'view-list-compact',
    on: [[1,1,14,2],[1,5,14,2],[1,9,14,2],[1,13,14,2]] },

  /* --- zoom e imagem --- */
  'action.zoom.in': { cat:'actions', label:'Aproximar',
    gtk:'zoom-in-symbolic', qt:'zoom-in', aliases:['zoom-plus-symbolic'],
    on: MAGN.concat([[5,4,2,4],[4,5,4,2]]) },
  'action.zoom.out': { cat:'actions', label:'Afastar',
    gtk:'zoom-out-symbolic', qt:'zoom-out', aliases:['zoom-minus-symbolic'],
    on: MAGN.concat([[4,5,4,2]]) },
  'action.zoom.original': { cat:'actions', label:'Tamanho original',
    gtk:'zoom-original-symbolic', qt:'zoom-original', on: MAGN.concat([[4,4,4,4]]) },
  'action.zoom.fit': { cat:'actions', label:'Ajustar',
    gtk:'zoom-fit-best-symbolic', qt:'zoom-fit-best',
    on: [[1,1,5,2],[1,1,2,5],[10,1,5,2],[13,1,2,5],[1,13,5,2],[1,10,2,5],[10,13,5,2],[13,10,2,5],[6,6,4,4]] },
  'action.image.crop': { cat:'actions', label:'Recortar imagem',
    gtk:'crop-symbolic', qt:'transform-crop',
    on: [[3,1,2,11],[1,3,11,2],[11,4,2,11],[4,11,11,2]] },
  'action.image.rotate-left': { cat:'actions', label:'Girar à esquerda',
    gtk:'object-rotate-left-symbolic', qt:'object-rotate-left',
    on: TRIROT_BOX.concat([[5,3,6,1],[11,4,1,1],[12,5,1,2],[2,4,1,1],[3,3,1,3],[4,2,1,5]]) },
  'action.image.rotate-right': { cat:'actions', label:'Girar à direita',
    gtk:'object-rotate-right-symbolic', qt:'object-rotate-right',
    on: TRIROT_BOX.concat([[5,3,6,1],[4,4,1,1],[3,5,1,2],[13,4,1,1],[12,3,1,3],[11,2,1,5]]) },
  'action.image.flip-horizontal': { cat:'actions', label:'Espelhar horizontal',
    gtk:'object-flip-horizontal-symbolic', qt:'object-flip-horizontal',
    on: aL(2).concat(aR(10), [[7,1,2,14]]) },
  'action.image.flip-vertical': { cat:'actions', label:'Espelhar vertical',
    gtk:'object-flip-vertical-symbolic', qt:'object-flip-vertical',
    on: aU(2).concat(aD(10), [[1,7,14,2]]) },
  'action.image.color-picker': { cat:'actions', label:'Conta-gotas',
    gtk:'color-select-symbolic', qt:'color-picker', aliases:['color-symbolic'],
    on: dl(4,11,1,-1,7,2).concat([[2,12,2,2],[10,2,4,4]]) },
  'action.image.fill': { cat:'actions', label:'Preenchimento',
    gtk:'format-fill-color-symbolic', qt:'fill-color',
    on: [[2,2,12,1],[2,13,12,1],[2,3,1,10],[13,3,1,10],[3,4,1,1],[3,5,2,1],[3,6,3,1],[3,7,4,1],[3,8,5,1],[3,9,6,1],[3,10,7,1],[3,11,8,1],[3,12,9,1]] },
  'action.image.gradient': { cat:'actions', label:'Gradiente',
    gtk:'color-gradient-symbolic', qt:'gradient',
    on: [[2,2,12,3],[2,6,12,2],[2,10,12,1],[2,13,2,1],[5,13,2,1],[8,13,2,1],[11,13,2,1]] },
  'action.image.transparent': { cat:'actions', label:'Transparência',
    gtk:'checkerboard-symbolic', qt:'transparency',
    on: [[2,2,3,3],[8,2,3,3],[5,5,3,3],[11,5,3,3],[2,8,3,3],[8,8,3,3],[5,11,3,3],[11,11,3,3]] },
});

export const GROUPS_P1ACT = [
  { key: 'nav', title: 'Navegação e busca', ids: ['action.navigation.back','action.navigation.forward','action.navigation.up','action.navigation.down','action.navigation.home','action.navigation.refresh','action.navigation.stop','action.search.next','action.search.previous','action.search.clear'] },
  { key: 'doc', title: 'Documento', ids: ['action.document.new','action.document.open','action.document.save','action.document.save-as','action.document.export','action.document.share','action.document.send','action.document.print','action.document.properties'] },
  { key: 'edit', title: 'Edição', ids: ['action.edit.undo','action.edit.redo','action.edit.cut','action.edit.copy','action.edit.paste','action.edit.duplicate','action.edit.rename','action.edit.delete','action.edit.clear','action.edit.select-all'] },
  { key: 'view', title: 'Visualização', ids: ['view.grid','view.list','view.details','view.tree','view.preview','view.sort','view.filter','view.sidebar','view.split','view.fullscreen','view.compact'] },
  { key: 'zoom', title: 'Zoom e imagem', ids: ['action.zoom.in','action.zoom.out','action.zoom.original','action.zoom.fit','action.image.crop','action.image.rotate-left','action.image.rotate-right','action.image.flip-horizontal','action.image.flip-vertical','action.image.color-picker','action.image.fill','action.image.gradient','action.image.transparent'] },
];

/* ================= FASE 4 — janelas, diálogos e Gradia ================= */
const DISC_INNER_CUT = [[7,4,2,1],[5,5,6,1],[4,6,8,1],[4,7,8,1],[4,8,8,1],[4,9,8,1],[5,10,6,1],[7,11,2,1]];
const NE_ARROW = dl(3,12,1,-1,9,2).concat([[9,2,5,1],[13,2,1,5]]);
const PENCIL = { on: dl(3,10,1,-1,9,3).concat([[1,12,3,3]]), cut: dl(10,4,1,-1,3,1) };
const frame = (x, y, w, h) => [[x,y,w,2],[x,y+h-2,w,2],[x,y+2,2,h-4],[x+w-2,y+2,2,h-4]];

Object.assign(ICONS, {
  /* --- janelas e abas --- */
  'window.minimize': { cat:'actions', label:'Minimizar',
    gtk:'window-minimize-symbolic', qt:'window-minimize', on: [[3,11,10,2]] },
  'window.maximize': { cat:'actions', label:'Maximizar',
    gtk:'window-maximize-symbolic', qt:'window-maximize', on: frame(2,2,12,12) },
  'window.restore': { cat:'actions', label:'Restaurar',
    gtk:'window-restore-symbolic', qt:'window-restore',
    on: [[5,2,9,2],[12,4,2,7]], cut: [[0,5,12,11]], over: frame(2,6,10,9) },
  'window.fullscreen': { cat:'actions', label:'Janela em tela cheia',
    gtk:'view-fullscreen-symbolic', qt:'view-fullscreen',
    on: [[1,1,5,2],[1,1,2,5],[10,1,5,2],[13,1,2,5],[1,13,5,2],[1,10,2,5],[10,13,5,2],[13,10,2,5]] },
  'tab.new': { cat:'actions', label:'Nova aba',
    gtk:'tab-new-symbolic', qt:'tab-new',
    on: [[1,3,8,1],[1,4,1,9],[8,4,1,9],[1,13,14,2],[11,6,4,2],[12,4,2,6]] },
  'tab.close': { cat:'actions', label:'Fechar aba',
    gtk:'tab-close-symbolic', qt:'tab-close',
    on: [[1,3,10,1],[1,4,1,9],[10,4,1,9],[1,13,14,2]].concat(dl(3,5,1,1,4,2), dl(6,5,-1,1,4,2)) },
  'dialog.question': { cat:'status', label:'Pergunta',
    gtk:'dialog-question-symbolic', qt:'dialog-question',
    on: DISC12, cut: [[6,4,4,2],[9,6,2,2],[7,8,2,2],[7,11,2,2]] },
  'dialog.success': { cat:'status', label:'Sucesso',
    gtk:'emblem-ok-symbolic', qt:'dialog-ok-apply',
    on: DISC12, cut: dl(4,7,1,1,2,2).concat(dl(6,8,1,-1,3,2)) },

  /* --- ferramentas Gradia --- */
  'tool.pointer': { cat:'actions', label:'Ponteiro',
    gtk:'pointer-primary-click-symbolic', qt:'edit-select',
    on: [[3,1,1,1],[3,2,2,1],[3,3,3,1],[3,4,4,1],[3,5,5,1],[3,6,6,1],[3,7,7,1],[3,8,8,1],[3,9,9,1],[3,10,4,1],[7,10,3,1],[3,11,3,1],[8,11,3,1],[9,12,3,1],[10,13,2,1]] },
  'tool.draw': { cat:'actions', label:'Desenhar',
    gtk:'edit-symbolic', qt:'draw-freehand', on: PENCIL.on, cut: PENCIL.cut },
  'tool.text': { cat:'actions', label:'Texto',
    gtk:'text-insert2-symbolic', qt:'insert-text', on: [[2,2,12,3],[6,5,4,9]] },
  'tool.line': { cat:'actions', label:'Linha',
    gtk:'draw-line-symbolic', qt:'draw-line', on: dl(2,12,1,-1,11,2) },
  'tool.arrow': { cat:'actions', label:'Seta',
    gtk:'arrow1-top-right-symbolic', qt:'draw-arrow', on: NE_ARROW },
  'tool.rectangle': { cat:'actions', label:'Retângulo',
    gtk:'box-small-outline-symbolic', qt:'draw-rectangle', on: frame(2,3,12,10) },
  'tool.ellipse': { cat:'actions', label:'Elipse',
    gtk:'circle-outline-thick-symbolic', qt:'draw-ellipse', on: DISC12, cut: DISC_INNER_CUT },
  'tool.marker': { cat:'actions', label:'Marcador',
    gtk:'marker-symbolic', qt:'draw-highlight',
    on: dl(4,9,1,-1,7,3).concat([[1,12,14,3]]) },
  'tool.censor': { cat:'actions', label:'Censurar',
    gtk:'checkerboard-big-symbolic', qt:'transform-move',
    on: [[0,0,4,4],[8,0,4,4],[4,4,4,4],[12,4,4,4],[0,8,4,4],[8,8,4,4],[4,12,4,4],[12,12,4,4]] },
  'tool.counter': { cat:'actions', label:'Contador',
    gtk:'one-circle-symbolic', qt:'draw-number',
    on: RING12.concat([[7,5,2,6],[6,6,1,1],[5,11,6,1]]) },
  'action.external-link': { cat:'actions', label:'Link externo',
    gtk:'adw-external-link-symbolic', qt:'link',
    on: [[1,5,8,1],[1,14,9,1],[1,6,1,8],[9,10,1,4]].concat(dl(8,7,1,-1,5,2), [[10,2,5,1],[14,2,1,5]]) },
  'action.image.crop-reset': { cat:'actions', label:'Redefinir recorte',
    gtk:'crop-reset-symbolic', qt:'transform-crop-reset',
    on: [[3,1,1,11],[1,3,11,1],[12,4,1,11],[4,12,11,1]],
    cut: [[8,7,8,9]],
    over: [[10,9,3,1],[9,10,1,3],[13,11,1,2],[10,13,3,1],[12,8,3,1],[14,9,1,2]] },

  /* --- proporções (Gradia) --- */
  'action.image.aspect-ratio': { cat:'actions', label:'Proporção',
    gtk:'aspect-ratio-symbolic', qt:'transform-scale',
    on: frame(1,3,14,10).concat([[5,6,6,1],[5,9,6,1],[5,7,1,2],[10,7,1,2]]) },
  'action.image.aspect.free': { cat:'actions', label:'Proporção livre',
    gtk:'aspect-ratio-free-symbolic', qt:'transform-scale',
    on: [[1,3,4,2],[6,3,4,2],[11,3,4,2],[1,11,4,2],[6,11,4,2],[11,11,4,2],[1,5,2,2],[1,9,2,2],[13,5,2,2],[13,9,2,2]] },
  'action.image.aspect.square': { cat:'actions', label:'1:1',
    gtk:'aspect-ratio-square-symbolic', qt:'transform-scale', on: frame(3,2,10,12) },
  'action.image.aspect.4-3': { cat:'actions', label:'4:3',
    gtk:'aspect-ratio-4to3-symbolic', qt:'transform-scale', on: frame(2,3,12,9) },
  'action.image.aspect.3-2': { cat:'actions', label:'3:2',
    gtk:'aspect-ratio-3to2-symbolic', qt:'transform-scale', on: frame(2,4,12,8) },
  'action.image.aspect.5-4': { cat:'actions', label:'5:4',
    gtk:'aspect-ratio-5to4-symbolic', qt:'transform-scale', on: frame(3,4,10,8) },
  'action.image.aspect.16-9': { cat:'actions', label:'16:9',
    gtk:'aspect-ratio-16to9-symbolic', qt:'transform-scale', on: frame(1,4,14,8) },

  /* --- Dolphin --- */
  'place.folder.new': { cat:'actions', label:'Nova pasta',
    gtk:'folder-new-symbolic', qt:'folder-new',
    on: [[1,3,6,2],[1,5,14,9]], cut: [[7,7,2,5],[5,9,6,2]] },
  'action.application-menu': { cat:'actions', label:'Menu do aplicativo',
    gtk:'open-menu-symbolic', qt:'application-menu',
    on: [[2,3,12,2],[2,7,12,2],[2,11,12,2]] },
  'app.engineering': { cat:'apps', label:'Engenharia',
    gtk:'applications-engineering-symbolic', qt:'applications-engineering',
    on: [[7,1,2,2],[6,3,2,2],[8,3,2,2],[5,5,2,2],[9,5,2,2],[4,7,2,2],[10,7,2,2],[3,9,2,2],[11,9,2,2],[2,11,2,3],[12,11,2,3]] },
});

export const GROUPS_P1WIN = [
  { key: 'win', title: 'Janelas, abas e diálogos', ids: ['window.minimize','window.maximize','window.restore','window.fullscreen','tab.new','tab.close','dialog.question','dialog.success'] },
  { key: 'tools', title: 'Ferramentas Gradia', ids: ['tool.pointer','tool.draw','tool.text','tool.line','tool.arrow','tool.rectangle','tool.ellipse','tool.marker','tool.censor','tool.counter','action.external-link','action.image.crop-reset'] },
  { key: 'aspect', title: 'Proporções', ids: ['action.image.aspect-ratio','action.image.aspect.free','action.image.aspect.square','action.image.aspect.4-3','action.image.aspect.3-2','action.image.aspect.5-4','action.image.aspect.16-9'] },
  { key: 'dolphin', title: 'Dolphin e KDE', ids: ['place.folder.new','action.application-menu','app.engineering'] },
];

/* ================= FASE 5 — P2 lugares, dispositivos e MIME ================= */
const FOLDER = [[1,3,6,2],[1,5,14,9]];
const TRASH_ON = [[6,1,4,2],[3,3,10,2],[3,6,10,9]];
const TRASH_CUT = [[5,8,1,5],[7,8,1,5],[9,8,1,5]];
const MPAGE = [[2,1,12,1],[2,14,12,1],[2,2,1,12],[13,2,1,12]];
const HOUSE_ON = [[7,1,2,1],[6,2,4,1],[5,3,6,1],[4,4,8,1],[3,5,10,1],[2,6,12,1],[3,7,10,7]];
const DISKBODY = [[1,3,14,1],[1,12,14,1],[1,4,1,8],[14,4,1,8]];

Object.assign(ICONS, {
  /* --- lugares --- */
  'place.folder': { cat:'places', label:'Pasta', gtk:'folder-symbolic', qt:'folder',
    on: FOLDER, cut: [[2,7,12,1]] },
  'place.folder.open': { cat:'places', label:'Pasta aberta', gtk:'folder-open-symbolic', qt:'folder-open',
    on: [[1,3,6,2],[1,5,14,1],[1,6,1,8],[14,6,1,8],[1,13,14,1]] },
  'place.home': { cat:'places', label:'Pasta pessoal', gtk:'user-home-symbolic', qt:'user-home',
    on: HOUSE_ON, cut: [[6,9,4,5]] },
  'place.desktop': { cat:'places', label:'Área de trabalho', gtk:'user-desktop-symbolic', qt:'user-desktop',
    on: frame(1,2,14,10).concat([[7,12,2,2],[4,14,8,2]]) },
  'place.documents': { cat:'places', label:'Documentos', gtk:'folder-documents-symbolic', qt:'folder-documents',
    on: FOLDER, cut: [[4,8,8,1],[4,10,8,1]] },
  'place.downloads': { cat:'places', label:'Downloads', gtk:'folder-download-symbolic', qt:'folder-download',
    on: FOLDER, cut: aD(9).concat([[7,6,2,3]]) },
  'place.pictures': { cat:'places', label:'Imagens', gtk:'folder-pictures-symbolic', qt:'folder-pictures',
    on: FOLDER, cut: [[4,11,8,1],[6,10,4,1],[7,9,2,1],[10,7,2,2]] },
  'place.music': { cat:'places', label:'Música', gtk:'folder-music-symbolic', qt:'folder-music',
    on: FOLDER, cut: [[9,7,2,5],[6,10,4,3]] },
  'place.videos': { cat:'places', label:'Vídeos', gtk:'folder-videos-symbolic', qt:'folder-videos',
    on: FOLDER, cut: [[6,7,1,1],[6,8,2,1],[6,9,3,1],[6,10,4,1],[6,11,3,1],[6,12,2,1],[6,13,1,1]] },
  'place.public': { cat:'places', label:'Público', gtk:'folder-publicshare-symbolic', qt:'folder-public',
    on: FOLDER, cut: [[6,7,4,1],[5,8,1,3],[10,8,1,3],[6,11,4,1],[7,8,2,3]] },
  'place.templates': { cat:'places', label:'Modelos', gtk:'folder-templates-symbolic', qt:'folder-templates',
    on: FOLDER, cut: [[4,7,8,2],[7,9,2,4]] },
  'place.recent': { cat:'places', label:'Recentes', gtk:'document-open-recent-symbolic', qt:'document-open-recent',
    on: RING12.concat([[7,5,2,4],[8,8,3,2]]) },
  'place.network': { cat:'places', label:'Rede', gtk:'network-server-symbolic', qt:'network-workgroup',
    on: [[6,1,4,4],[1,11,4,4],[11,11,4,4],[7,5,2,3],[3,8,10,1],[3,9,1,2],[12,9,1,2]] },
  'place.trash': { cat:'places', label:'Lixeira', gtk:'user-trash-symbolic', qt:'user-trash',
    on: TRASH_ON, cut: TRASH_CUT },
  'place.trash.full': { cat:'places', label:'Lixeira cheia', gtk:'user-trash-full-symbolic', qt:'user-trash-full',
    on: TRASH_ON.concat([[1,1,2,2],[13,1,2,2]]), cut: TRASH_CUT },

  /* --- dispositivos --- */
  'device.disk': { cat:'devices', label:'Disco', gtk:'drive-harddisk-symbolic', qt:'drive-harddisk',
    on: DISKBODY.concat([[6,6,4,1],[5,7,1,2],[10,7,1,2],[6,9,4,1],[7,7,2,2],[11,10,2,1]]) },
  'device.disk.system': { cat:'devices', label:'Disco do sistema', gtk:'drive-harddisk-system-symbolic', qt:'drive-harddisk-root',
    on: DISKBODY.concat([[5,6,6,5],[11,10,2,1]]), cut: [[7,8,2,1],[6,7,1,1],[9,7,1,1],[6,9,1,1],[9,9,1,1]] },
  'device.disk.external': { cat:'devices', label:'Disco externo', gtk:'drive-harddisk-usb-symbolic', qt:'drive-removable-media-usb',
    on: frame(1,5,14,9).concat([[6,8,4,3],[7,1,2,4]]) },
  'device.usb': { cat:'devices', label:'Dispositivo USB', gtk:'drive-removable-media-usb-symbolic', qt:'drive-removable-media-usb',
    on: [[4,1,8,11],[6,12,4,3]], cut: [[6,3,4,5]] },
  'device.optical': { cat:'devices', label:'Mídia óptica', gtk:'media-optical-symbolic', qt:'media-optical',
    on: DISC12, cut: [[6,6,4,4],[9,3,2,3]] },
  'device.phone': { cat:'devices', label:'Telefone', gtk:'phone-symbolic', qt:'smartphone',
    on: frame(4,1,8,14).concat([[6,3,4,1],[7,11,2,2]]) },
  'device.camera': { cat:'devices', label:'Câmera', gtk:'camera-photo-symbolic', qt:'camera-photo',
    on: [[5,2,6,2],[1,4,14,10]], cut: [[5,7,6,6],[11,5,2,2]], over: [[6,8,4,4]] },
  'device.removable': { cat:'devices', label:'Mídia removível', gtk:'media-removable-symbolic', qt:'media-flash',
    on: [[3,1,10,14]], cut: [[3,1,2,2],[5,3,1,3],[7,3,1,3],[9,3,1,3]] },
  'device.mount': { cat:'devices', label:'Montar', gtk:'drive-harddisk-symbolic', qt:'media-mount',
    on: [[1,12,14,3]].concat(aD(6), [[7,1,2,5]]) },
  'device.unmount': { cat:'devices', label:'Desmontar', gtk:'media-eject-symbolic', qt:'media-unmount',
    on: [[1,12,14,3]].concat(aU(2), [[7,5,2,6]]) },
  'device.eject': { cat:'devices', label:'Ejetar', gtk:'media-eject-symbolic', qt:'media-eject',
    on: [[7,2,2,1],[6,3,4,1],[5,4,6,1],[4,5,8,1],[3,6,10,1],[2,7,12,1],[2,10,12,3]] },

  /* --- tipos de arquivo --- */
  'mime.generic': { cat:'mimetypes', label:'Arquivo', gtk:'text-x-generic-symbolic', qt:'application-octet-stream',
    on: MPAGE.concat([[5,5,6,1],[5,7,6,1],[5,9,6,1]]) },
  'mime.text': { cat:'mimetypes', label:'Texto', gtk:'text-x-generic-symbolic', qt:'text-plain',
    on: MPAGE.concat([[4,5,8,1],[4,7,8,1],[4,9,8,1],[4,11,5,1]]) },
  'mime.code': { cat:'mimetypes', label:'Código', gtk:'text-x-script-symbolic', qt:'text-x-script',
    on: MPAGE.concat([[6,6,1,1],[5,7,1,1],[4,8,1,2],[5,10,1,1],[6,11,1,1],[9,6,1,1],[10,7,1,1],[11,8,1,2],[10,10,1,1],[9,11,1,1]]) },
  'mime.image': { cat:'mimetypes', label:'Imagem', gtk:'image-x-generic-symbolic', qt:'image-x-generic',
    on: MPAGE.concat([[4,11,8,1],[6,10,4,1],[7,9,2,1],[5,5,2,2]]) },
  'mime.audio': { cat:'mimetypes', label:'Áudio', gtk:'audio-x-generic-symbolic', qt:'audio-x-generic',
    on: MPAGE.concat([[9,4,2,6],[6,8,4,3]]) },
  'mime.video': { cat:'mimetypes', label:'Vídeo', gtk:'video-x-generic-symbolic', qt:'video-x-generic',
    on: MPAGE.concat([[6,5,1,1],[6,6,2,1],[6,7,3,1],[6,8,4,1],[6,9,3,1],[6,10,2,1],[6,11,1,1]]) },
  'mime.archive': { cat:'mimetypes', label:'Arquivo compactado', gtk:'package-x-generic-symbolic', qt:'application-zip',
    on: MPAGE.concat([[7,3,2,2],[7,6,2,2],[7,9,2,2]]) },
  'mime.pdf': { cat:'mimetypes', label:'PDF', gtk:'application-pdf-symbolic', qt:'application-pdf',
    on: MPAGE.concat([[4,4,8,1],[4,6,5,1],[4,8,8,5]]), cut: [[5,9,2,3],[8,9,3,1],[8,11,3,1]] },
  'mime.document': { cat:'mimetypes', label:'Documento', gtk:'x-office-document-symbolic', qt:'x-office-document',
    on: MPAGE.concat([[4,4,8,2],[4,7,8,1],[4,9,8,1],[4,11,6,1]]) },
  'mime.spreadsheet': { cat:'mimetypes', label:'Planilha', gtk:'x-office-spreadsheet-symbolic', qt:'x-office-spreadsheet',
    on: MPAGE.concat([[4,5,8,1],[4,8,8,1],[4,11,8,1],[7,4,1,9]]) },
  'mime.presentation': { cat:'mimetypes', label:'Apresentação', gtk:'x-office-presentation-symbolic', qt:'x-office-presentation',
    on: MPAGE.concat([[4,4,8,1],[4,8,8,1],[4,5,1,3],[11,5,1,3],[7,9,2,2],[5,11,6,1]]) },
  'mime.executable': { cat:'mimetypes', label:'Executável', gtk:'application-x-executable-symbolic', qt:'application-x-executable',
    on: MPAGE.concat([[5,5,2,2],[7,7,2,2],[5,9,2,2],[9,10,3,2]]) },
  'mime.font': { cat:'mimetypes', label:'Fonte', gtk:'font-x-generic-symbolic', qt:'font-x-generic',
    on: MPAGE.concat([[7,4,2,1],[6,5,4,1],[6,6,1,6],[9,6,1,6],[6,9,4,1]]) },
  'mime.link': { cat:'mimetypes', label:'Atalho', gtk:'emblem-symbolic-link', qt:'emblem-symbolic-link',
    on: MPAGE.concat(dl(5,10,1,-1,5,1), [[7,5,4,1],[10,5,1,4]]) },
  'mime.unknown': { cat:'mimetypes', label:'Tipo desconhecido', gtk:'unknown-symbolic', qt:'unknown',
    on: MPAGE.concat([[6,4,4,2],[9,6,2,2],[7,8,2,2],[7,11,2,2]]) },
});

export const GROUPS_P2 = [
  { key: 'places', title: 'Lugares', ids: ['place.folder','place.folder.open','place.home','place.desktop','place.documents','place.downloads','place.pictures','place.music','place.videos','place.public','place.templates','place.recent','place.network','place.trash','place.trash.full'] },
  { key: 'devices', title: 'Dispositivos', ids: ['device.disk','device.disk.system','device.disk.external','device.usb','device.optical','device.phone','device.camera','device.removable','device.mount','device.unmount','device.eject'] },
  { key: 'mime', title: 'Tipos de arquivo', ids: ['mime.generic','mime.text','mime.code','mime.image','mime.audio','mime.video','mime.archive','mime.pdf','mime.document','mime.spreadsheet','mime.presentation','mime.executable','mime.font','mime.link','mime.unknown'] },
];
