<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  type T = { action: string; payload: string };
  type S = { id: number; name: string; cron: string; enabled: boolean; tasks: T[]; open?: boolean };
  let sc = $state<S[]>([]), loading = $state(true);
  const base = $derived(`/servers/${page.params.id}/schedules`);
  const ok = (c: string) => c.trim().split(/\s+/).length === 5;
  const fail = (e: unknown) => toast(e instanceof ApiError ? e.message : 'Terjadi kesalahan.');
  const body = (s: S) => JSON.stringify({ name: s.name, cron: s.cron, enabled: s.enabled, tasks: s.tasks });
  async function load() { try { sc = await api<S[]>(base); } catch (e) { fail(e); } finally { loading = false; } }
  $effect(() => { base; untrack(load); });
  async function add() { try { await api(base, { method: 'POST', body: JSON.stringify({ name: 'Jadwal baru', cron: '0 4 * * *', enabled: false, tasks: [{ action: 'Power', payload: 'restart' }] }) }); await load(); sc[sc.length - 1].open = true; } catch (e) { fail(e); } }
  async function save(s: S, close = true) { try { await api(`${base}/${s.id}`, { method: 'PUT', body: body(s) }); if (close) { s.open = false; toast('Jadwal disimpan.'); } } catch (e) { fail(e); await load(); } }
  async function del(s: S) { try { await api(`${base}/${s.id}`, { method: 'DELETE' }); await load(); } catch (e) { fail(e); } }
</script>
<Page title="Schedule" desc="Tugas otomatis. Format cron: menit jam tanggal bulan hari (waktu UTC)">
  {#snippet action()}<button class="pill pri" onclick={add}><Icon name="plus" size={16} />Buat jadwal</button>{/snippet}
  <div class="rows">{#each sc as s (s.id)}
    <div class="card" style="padding:0"><div class="row" style="border:0"><Icon name="schedule" /><div class="grow"><b>{s.name}</b><small class="mono">{s.cron} · {s.tasks.length} tugas · {s.enabled ? 'Aktif' : 'Nonaktif'}</small></div>
      <label class="tag"><input type="checkbox" bind:checked={s.enabled} onchange={() => save(s, false)} /> Aktif</label><button class="pill sm" aria-expanded={!!s.open} onclick={() => (s.open = !s.open)}>Edit</button>
      <button class="pill icon sm" aria-label="Hapus {s.name}" onclick={() => del(s)}><Icon name="trash" size={16} /></button></div>
    {#if s.open}<div style="padding:4px 20px 20px 56px"><div class="f"><label for="n{s.id}">Nama</label><input id="n{s.id}" bind:value={s.name} /></div>
      <div class="f"><label for="c{s.id}">Cron</label><input id="c{s.id}" class="mono" bind:value={s.cron} aria-invalid={!ok(s.cron)} />{#if !ok(s.cron)}<small style="color:var(--err)">Cron harus punya 5 bagian, mis. 0 4 * * *</small>{/if}</div>
      {#each s.tasks as t, j}<div class="f" style="display:flex;gap:8px"><select bind:value={t.action} aria-label="Jenis tugas"><option>Command</option><option>Power</option><option>Backup</option></select><input bind:value={t.payload} placeholder={t.action === 'Power' ? 'start / stop / restart' : t.action === 'Command' ? 'say halo' : 'Tidak perlu diisi'} disabled={t.action === 'Backup'} aria-label="Isi tugas" /><button class="pill icon sm" aria-label="Hapus tugas" onclick={() => s.tasks.splice(j, 1)}><Icon name="trash" size={16} /></button></div>{/each}
      <div style="display:flex;gap:8px"><button class="pill sm" onclick={() => s.tasks.push({ action: 'Command', payload: '' })}>Tambah tugas</button><button class="pill pri sm" onclick={() => (ok(s.cron) ? save(s) : toast('Perbaiki format cron dulu.'))}>Simpan</button></div></div>{/if}</div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada jadwal. Buat satu untuk restart atau backup otomatis.'}</p>{/each}</div>
</Page>
<style>select{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:0 12px;color:inherit}</style>
