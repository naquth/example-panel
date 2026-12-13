<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  type P = { id: number; host_port: number; container_port: number; primary: boolean };
  let host = $state(''), ports = $state<P[]>([]), hp = $state(''), cp = $state(''), loading = $state(true);
  const base = $derived(`/servers/${page.params.id}/network`);
  const fail = (e: unknown, m: Record<number, string> = {}) => toast(e instanceof ApiError ? (m[e.status] ?? e.message) : 'Terjadi kesalahan.');
  async function load() { try { const r = await api<{ host: string; ports: P[] }>(base); host = r.host; ports = r.ports; } catch (e) { fail(e); } finally { loading = false; } }
  $effect(() => { base; untrack(load); });
  async function add(e: Event) {
    e.preventDefault();
    const h = Number(hp), c = cp ? Number(cp) : h;
    if (!Number.isInteger(h) || h < 1024 || h > 65535 || !Number.isInteger(c) || c < 1 || c > 65535) return toast('Port harus 1024–65535 (port container 1–65535).');
    try { await api(base, { method: 'POST', body: JSON.stringify({ host_port: h, container_port: c }) }); hp = cp = ''; await load(); toast('Port ditambahkan. Berlaku saat server dinyalakan berikutnya.'); }
    catch (e) { fail(e, { 409: 'Port itu sudah dipakai.' }); }
  }
  async function primary(p: P) { try { await api(`${base}/${p.id}/primary`, { method: 'POST' }); await load(); } catch (e) { fail(e); } }
  async function del(p: P) { try { await api(`${base}/${p.id}`, { method: 'DELETE' }); await load(); } catch (e) { fail(e); } }
</script>
<Page title="Network" desc="Port yang dibuka ke luar. Perubahan berlaku saat server dinyalakan berikutnya.">
  <form class="f" onsubmit={add}><label for="hp">Tambah port</label><div style="display:flex;gap:8px;flex-wrap:wrap"><input id="hp" inputmode="numeric" bind:value={hp} placeholder="Port publik, mis. 2334" /><input inputmode="numeric" bind:value={cp} placeholder="Port container (opsional)" aria-label="Port container" /><button class="pill pri">Tambah</button></div></form>
  <div class="rows">{#each ports as p (p.id)}
    <div class="row"><Icon name="network" /><div class="grow mono"><b>{host}:{p.host_port}</b><small>→ port container {p.container_port}</small></div>
      {#if p.primary}<span class="tag">Utama</span>{:else}<button class="pill sm" onclick={() => primary(p)}>Jadikan utama</button><button class="pill icon sm" aria-label="Hapus port {p.host_port}" onclick={() => del(p)}><Icon name="trash" size={16} /></button>{/if}</div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada port.'}</p>{/each}</div>
</Page>
