<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  type D = { id: number; name: string; username: string };
  let dbs = $state<D[]>([]), host = $state(''), port = $state(5432), max = $state(2), configured = $state(true), loading = $state(true), busy = $state(false);
  let fresh = $state<{ name: string; username: string; password: string } | null>(null), ask = $state(0);
  const base = $derived(`/servers/${page.params.id}/databases`);
  const fail = (e: unknown, m: Record<number, string> = {}) => toast(e instanceof ApiError ? (m[e.status] ?? e.message) : 'Terjadi kesalahan.');
  async function load() {
    try { const r = await api<{ configured: boolean; host: string; port: number; max: number; databases: D[] }>(base); ({ configured, host, port, max } = r); dbs = r.databases; }
    catch (e) { fail(e); } finally { loading = false; }
  }
  $effect(() => { base; untrack(load); });
  const errs = { 503: 'Database belum dikonfigurasi di server (DB_ADMIN_URL).', 502: 'Server database tidak bisa dihubungi.', 409: `Batas ${max} database tercapai.` };
  async function create() {
    busy = true;
    try { const r = await api<{ name: string; username: string; password: string }>(base, { method: 'POST' }); fresh = r; await load(); } catch (e) { fail(e, errs); } finally { busy = false; }
  }
  async function reset(d: D) { try { const r = await api<{ password: string }>(`${base}/${d.id}/password`, { method: 'POST' }); fresh = { name: d.name, username: d.username, password: r.password }; } catch (e) { fail(e, errs); } }
  async function del(d: D) { ask = 0; try { await api(`${base}/${d.id}`, { method: 'DELETE' }); fresh = null; toast('Database dihapus.'); await load(); } catch (e) { fail(e, errs); } }
  const url = (f: { name: string; username: string; password: string }) => `postgresql://${f.username}:${f.password}@${host}:${port}/${f.name}`;
  const copy = (t: string) => navigator.clipboard.writeText(t).then(() => toast('Disalin.'));
</script>
<Page title="Database" desc="{dbs.length} dari {max} database (PostgreSQL)">
  {#snippet action()}<button class="pill pri" disabled={busy || dbs.length >= max || !configured} onclick={create}><Icon name="plus" size={16} />{busy ? 'Membuat…' : 'Buat database'}</button>{/snippet}
  {#if !configured}<p class="row" style="margin-bottom:16px">Database belum dikonfigurasi. Isi <span class="mono">DB_ADMIN_URL</span> di backend untuk mengaktifkannya.</p>{/if}
  {#if fresh}<div class="row" style="margin-bottom:16px"><div class="grow"><b>Simpan password ini sekarang. Tidak akan ditampilkan lagi.</b><small class="mono">{url(fresh)}</small></div><button class="pill sm" onclick={() => copy(url(fresh!))}><Icon name="copy" size={16} />Salin</button><button class="pill sm" onclick={() => (fresh = null)}>Tutup</button></div>{/if}
  <div class="rows">{#each dbs as d (d.id)}
    <div class="row"><Icon name="database" /><div class="grow"><b>{d.name}</b><small class="mono">{d.username}@{host}:{port}</small></div>
      <button class="pill sm" onclick={() => reset(d)}>Reset password</button>
      {#if ask === d.id}<button class="pill sm danger" onclick={() => del(d)}>Ya, hapus beserta datanya</button><button class="pill sm" onclick={() => (ask = 0)}>Batal</button>
      {:else}<button class="pill icon sm" aria-label="Hapus {d.name}" onclick={() => (ask = d.id)}><Icon name="trash" size={16} /></button>{/if}</div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada database. Buat satu untuk mulai.'}</p>{/each}</div>
</Page>
