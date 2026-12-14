import type { Status } from './data';
export type Line = { ts: string; lv: 'INFO' | 'WARN' | 'ERROR'; lg: string; msg: string };
const N = 40, zero = () => Array(N).fill(0) as number[];
export const live = $state({ cpu: zero(), mem: zero(), rx: zero(), tx: zero(), logs: [] as Line[], up: 0, status: null as Status | null, online: false });
let ws: WebSocket | undefined, retry: ReturnType<typeof setTimeout> | undefined, want = '', tries = 0;
const push = (a: number[], v: number) => { a.push(v); a.shift(); };

function open() {
  ws = new WebSocket(`${location.protocol === 'https:' ? 'wss' : 'ws'}://${location.host}/api/servers/${want}/ws`);
  ws.onopen = () => { tries = 0; live.online = true; live.logs.length = 0; }; // server mengirim ulang log terakhir
  ws.onmessage = (m) => {
    const e = JSON.parse(m.data);
    if (e.type === 'log') { live.logs.push(e); if (live.logs.length > 300) live.logs.shift(); }
    else if (e.type === 'stats') { if (live.status === 'offline') return; push(live.cpu, e.cpu); push(live.mem, e.mem); push(live.rx, e.rx); push(live.tx, e.tx); live.up = e.up; }
    else if (e.type === 'status') { live.status = e.status; if (e.status === 'offline') live.up = 0; }
  };
  ws.onclose = () => { live.online = false; if (want) retry = setTimeout(open, Math.min(1000 * 2 ** tries++, 15000)); };
}
export function connect(id: string) {
  disconnect(); want = id;
  live.cpu = zero(); live.mem = zero(); live.rx = zero(); live.tx = zero(); live.logs.length = 0; live.up = 0;
  open();
}
export function disconnect() { want = ''; clearTimeout(retry); ws?.close(); ws = undefined; live.online = false; live.status = null; }
export function sendCmd(data: string) { if (ws?.readyState !== 1) return false; ws.send(JSON.stringify({ data })); return true; }
