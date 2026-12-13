export type Status = 'running' | 'offline' | 'starting';
export type Srv = { id: string; name: string; addr: string; status: Status; cpu: number; ram: number; disk: number };
export type Me = { email: string };
export const fmtMiB = (n: number) => (n < 1 ? '0 Bytes' : n >= 1024 ? (n / 1024).toFixed(2) + ' GiB' : Math.round(n) + ' MiB');
