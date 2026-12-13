<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  type V = { label: string; image: string; description: string };
  let versions = $state<V[]>([]), current = $state(''), loading = $state(true), busy = $state('');
  const base = $derived(`/servers/${page.params.id}/software`);
  async function load() {
    try { const r = await api<{ current: string; versions: V[] }>(base); current = r.current; versions = r.versions; }
    catch (e) { toast(e instanceof ApiError ? e.message : 'Gagal memuat.'); } finally { loading = false; }
  }
  $effect(() => { base; untrack(load); });
  async function pick(v: V) {
    busy = v.image;
    try { await api(base, { method: 'PUT', body: JSON.stringify({ image: v.image }) }); current = v.image; toast(`${v.label} dipilih. Berlaku saat server dinyalakan berikutnya.`); }
    catch (e) { toast(e instanceof ApiError ? e.message : 'Gagal menyimpan.'); } finally { busy = ''; }
  }
</script>
<Page title="Software" desc="Pilih versi yang dijalankan. Berlaku saat server dinyalakan berikutnya. Buat backup dulu sebelum mengganti versi.">
  <div class="cards">{#each versions as v (v.image)}<div class="card"><div><b>{v.label}</b><p class="muted">{v.description}</p><small class="mono muted">{v.image}</small></div>
    {#if current === v.image}<span class="tag" style="justify-self:start">Terpilih</span>{:else}<button class="pill sm" style="justify-self:start" disabled={!!busy} onclick={() => pick(v)}>{busy === v.image ? 'Menyimpan…' : 'Pilih versi ini'}</button>{/if}</div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada pilihan versi. Tambahkan "versions" di servers.json.'}</p>{/each}</div>
</Page>
