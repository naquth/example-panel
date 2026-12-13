<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  const ALL = ['Console', 'Files', 'Database', 'Backups', 'Startup', 'Schedule', 'Network', 'Settings'];
  type U = { id: number; email: string; perms: string[]; open?: boolean };
  let us = $state<U[]>([]), email = $state(''), loading = $state(true);
  const base = $derived(`/servers/${page.params.id}/users`);
  const fail = (e: unknown) => toast(e instanceof ApiError ? e.message : 'Terjadi kesalahan.');
  async function load() { try { us = await api<U[]>(base); } catch (e) { fail(e); } finally { loading = false; } }
  $effect(() => { base; untrack(load); });
  async function inv(e: Event) {
    e.preventDefault();
    try { await api(base, { method: 'POST', body: JSON.stringify({ email, perms: ['Console'] }) }); email = ''; await load(); toast('User ditambahkan.'); } catch (e) { fail(e); }
  }
  async function save(u: U) { try { await api(`${base}/${u.id}`, { method: 'PUT', body: JSON.stringify({ perms: u.perms }) }); u.open = false; toast('Izin disimpan.'); } catch (e) { fail(e); } }
  async function del(u: U) { try { await api(`${base}/${u.id}`, { method: 'DELETE' }); await load(); toast('User dihapus.'); } catch (e) { fail(e); } }
</script>
<Page title="Users" desc="Atur izin per user. Izin belum ditegakkan karena belum ada login per user.">
  <form class="f" onsubmit={inv}><label for="em">Tambah lewat email</label><div style="display:flex;gap:8px"><input id="em" type="email" bind:value={email} placeholder="nama@email.com" /><button class="pill pri">Tambah</button></div></form>
  <div class="rows">{#each us as u (u.id)}
    <div class="card" style="padding:0"><div class="row" style="border:0"><Icon name="users" /><div class="grow"><b>{u.email}</b><small>{u.perms.length} dari {ALL.length} izin</small></div>
      <button class="pill sm" aria-expanded={!!u.open} onclick={() => (u.open = !u.open)}>Izin</button><button class="pill icon sm" aria-label="Hapus {u.email}" onclick={() => del(u)}><Icon name="trash" size={16} /></button></div>
    {#if u.open}<div class="perm">{#each ALL as p}<label><input type="checkbox" bind:group={u.perms} value={p} /> {p}</label>{/each}<button class="pill pri sm" onclick={() => save(u)}>Simpan izin</button></div>{/if}</div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada user tambahan.'}</p>{/each}</div>
</Page>
<style>.perm{display:flex;flex-wrap:wrap;gap:8px 20px;padding:4px 20px 20px 56px;align-items:center}</style>
