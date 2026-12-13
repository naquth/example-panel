<script lang="ts">
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  let name = $state(''), desc = $state(''), busy = $state(false);
  const base = $derived(`/servers/${page.params.id}/settings`);
  $effect(() => { api<{ name: string; description: string }>(base).then((r) => { name = r.name; desc = r.description; }).catch(() => {}); });
  async function save(e: Event) {
    e.preventDefault(); busy = true;
    try { await api(base, { method: 'PUT', body: JSON.stringify({ name, description: desc }) }); toast('Pengaturan disimpan.'); }
    catch (err) { toast(err instanceof ApiError ? err.message : 'Gagal menyimpan.'); } finally { busy = false; }
  }
</script>
<Page title="Settings" desc="Nama dan deskripsi server">
  <form onsubmit={save}>
    <div class="f"><label for="n">Nama server</label><input id="n" bind:value={name} maxlength="60" /></div>
    <div class="f"><label for="d">Deskripsi</label><textarea id="d" bind:value={desc} maxlength="500"></textarea></div>
    <button class="pill pri" disabled={busy}>{busy ? 'Menyimpan…' : 'Simpan perubahan'}</button>
  </form>
</Page>
