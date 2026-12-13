<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte'; import { toast } from '$lib/toast.svelte';
  import { api, ApiError } from '$lib/api';
  type B = { id: string; name: string; size: number; created: number; locked: boolean };
  const MAX = 5, id = $derived(page.params.id), base = $derived(`/servers/${id}/backups`);
  let list = $state<B[]>([]), loading = $state(true), busy = $state(false), name = $state(''), ask = $state('');
  const fail = (e: unknown, m: Record<number, string> = {}) => toast(e instanceof ApiError ? (m[e.status] ?? e.message) : 'Terjadi kesalahan.');
  const size = (n: number) => (n < 1048576 ? (n / 1024).toFixed(1) + ' KiB' : (n / 1048576).toFixed(1) + ' MiB');
  async function load() { try { list = await api<B[]>(base); } catch (e) { fail(e); } finally { loading = false; } }
  $effect(() => { id; untrack(load); });
  async function create(e: Event) {
    e.preventDefault(); busy = true;
    try { await api(base, { method: 'POST', body: JSON.stringify({ name }) }); name = ''; toast('Backup dibuat.'); await load(); }
    catch (e) { fail(e, { 409: `Batas ${MAX} backup tercapai. Hapus yang lama dulu.` }); } finally { busy = false; }
  }
  async function setLock(b: B) { try { await api(`${base}/${b.id}/lock`, { method: 'POST', body: JSON.stringify({ locked: !b.locked }) }); await load(); } catch (e) { fail(e); } }
  async function del(b: B) { try { await api(`${base}/${b.id}`, { method: 'DELETE' }); toast('Backup dihapus.'); await load(); } catch (e) { fail(e, { 423: 'Backup terkunci. Buka kunci dulu.' }); } }
  async function restore(b: B) {
    ask = '';
    try { await api(`${base}/${b.id}/restore`, { method: 'POST' }); toast('Server dipulihkan dari backup.'); } catch (e) { fail(e, { 409: 'Matikan server dulu sebelum restore.' }); }
  }
</script>
<Page title="Backups" desc="{list.length} dari {MAX} backup">
  {#snippet action()}<form onsubmit={create} style="display:flex;gap:8px"><input class="pill" style="cursor:text" bind:value={name} placeholder="Nama backup (opsional)" aria-label="Nama backup" /><button class="pill pri" disabled={busy || list.length >= MAX}><Icon name="plus" size={16} />{busy ? 'Membuat…' : 'Buat backup'}</button></form>{/snippet}
  <div class="rows">{#each list as b (b.id)}
    <div class="row"><Icon name="backups" /><div class="grow"><b>{b.name}</b><small>{new Date(b.created * 1000).toLocaleString('id-ID')} · {size(b.size)}</small></div>
      {#if b.locked}<span class="tag">Terkunci</span>{/if}
      <a class="pill sm" href={`/api${base}/${b.id}/download`}>Unduh</a>
      {#if ask === b.id}<button class="pill sm danger" onclick={() => restore(b)}>Ya, ganti data server</button><button class="pill sm" onclick={() => (ask = '')}>Batal</button>
      {:else}<button class="pill sm" onclick={() => (ask = b.id)}>Restore</button>{/if}
      <button class="pill sm" onclick={() => setLock(b)}>{b.locked ? 'Buka kunci' : 'Kunci'}</button>
      <button class="pill icon sm" aria-label="Hapus {b.name}" disabled={b.locked} onclick={() => del(b)}><Icon name="trash" size={16} /></button></div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada backup.'}</p>{/each}</div>
</Page>
