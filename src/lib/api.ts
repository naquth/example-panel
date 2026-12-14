import { error, redirect } from '@sveltejs/kit';
export class ApiError extends Error { constructor(public status: number, msg: string) { super(msg); } }
export async function api<T>(path: string, init: RequestInit = {}, f: typeof fetch = fetch): Promise<T> {
  const res = await f('/api' + path, { credentials: 'same-origin', ...init, headers: { ...(init.body ? { 'Content-Type': 'application/json' } : {}), ...init.headers } });
  if (!res.ok) { let m = MSG[res.status] ?? 'Terjadi kesalahan.'; try { m = (await res.json()).error ?? m; } catch { /* abaikan */ } throw new ApiError(res.status, m); }
  const t = await res.text(); return (t ? JSON.parse(t) : undefined) as T;
}
/** Dipakai di load(): 401 -> /login, 404 -> halaman error. */
export async function guard<T>(p: Promise<T>): Promise<T> {
  try { return await p; } catch (e) {
    if (e instanceof ApiError) { if (e.status === 401) throw redirect(307, '/login'); if (e.status === 404) throw error(404, 'Tidak ditemukan.'); }
    throw e;
  }
}
const MSG: Record<number, string> = { 400: 'Data tidak valid. Periksa isian Anda.', 403: 'Akses ditolak.', 404: 'Tidak ditemukan.', 409: 'Sudah ada.', 413: 'File terlalu besar.', 415: 'File ini bukan teks dan tidak bisa diedit.', 423: 'Item ini sedang dikunci.' };
/** Untuk body non-JSON (teks atau file mentah). */
export async function raw(path: string, init: RequestInit = {}): Promise<Response> {
  const r = await fetch('/api' + path, { credentials: 'same-origin', ...init });
  if (!r.ok) throw new ApiError(r.status, MSG[r.status] ?? 'Terjadi kesalahan.');
  return r;
}
