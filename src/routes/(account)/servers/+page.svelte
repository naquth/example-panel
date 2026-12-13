<script lang="ts">
  import { fmtMiB, type Srv } from '$lib/data';
  import { invalidate, goto } from '$app/navigation';
  import { api, ApiError } from '$lib/api';
  import { toast } from '$lib/toast.svelte';
  import { onMount } from 'svelte';
  import Icon from '$lib/components/Icon.svelte';
  let { data } = $props();
  onMount(() => { const t = setInterval(() => invalidate('app:servers'), 5000); return () => clearInterval(t); });
  let q = $state(''), view = $state<'list' | 'grid'>('list'), input: HTMLInputElement;
  let st = $state<'all' | 'running' | 'offline'>('all');
  const shown = $derived(data.servers.filter((s) => (st === 'all' || s.status === st) && s.name.toLowerCase().includes(q.toLowerCase())));
  const key = (e: KeyboardEvent) => {
    if (e.key === 'Escape' && open) { close(); return; }
    if ((e.ctrlKey || e.metaKey) && e.key === 'k') { e.preventDefault(); input.focus(); }
  };

  // Buat server baru dari preset framework.
  const FW = [
    { id: 'node', name: 'Node.js', note: 'JavaScript dan TypeScript', mark: 'JS' },
    { id: 'python', name: 'Python', note: 'Bot, API, dan skrip', mark: 'Py' },
    { id: 'rust', name: 'Rust', note: 'Cepat dan hemat memori', mark: 'Rs' },
    { id: 'go', name: 'Go', note: 'Layanan yang ringan', mark: 'Go' }
  ];
  let open = $state(false), fw = $state('node'), nm = $state(''), busy = $state(false), nmInput = $state<HTMLInputElement>();
  const close = () => { if (!busy) open = false; };
  $effect(() => { if (open) nmInput?.focus(); });
  async function make(e: Event) {
    e.preventDefault();
    if (busy || !nm.trim()) return;
    busy = true;
    try {
      const s = await api<Srv>('/servers', { method: 'POST', body: JSON.stringify({ name: nm.trim(), framework: fw }) });
      toast('Server dibuat.');
      open = false; nm = '';
      await goto(`/server/${s.id}/console`);
    } catch (e) { toast(e instanceof ApiError ? e.message : 'Terjadi kesalahan.'); } finally { busy = false; }
  }
</script>
<svelte:window onkeydown={key} />
<div class="bar">
  <div class="seg"><button class:on={view === 'list'} onclick={() => (view = 'list')} aria-label="Tampilan daftar"><Icon name="list" /></button><button class:on={view === 'grid'} onclick={() => (view = 'grid')} aria-label="Tampilan grid"><Icon name="grid" /></button></div>
  <label class="pill search"><Icon name="search" size={16} /><input bind:this={input} bind:value={q} placeholder="Cari server..." /><kbd>Ctrl K</kbd></label>
  <div class="seg" role="group" aria-label="Filter status">{#each [['all', 'Semua'], ['running', 'Berjalan'], ['offline', 'Mati']] as f}<button class="txt" class:on={st === f[0]} onclick={() => (st = f[0] as typeof st)}>{f[1]}</button>{/each}</div>
  <button class="pill pri mkbtn" onclick={() => (open = true)}><Icon name="plus" size={16} />Buat server</button>
</div>
{#if data.servers.length === 0}<p class="muted empty">Belum ada server. Klik "Buat server" untuk memulai.</p>
{:else if shown.length === 0}<p class="muted empty">Tidak ada server yang cocok. Ubah kata kunci atau filter status.</p>{/if}
<div class="list" class:grid={view === 'grid'}>
  {#each shown as s}
    <a class="card srv" href={`/server/${s.id}/console`}>
      <div><h2>{s.name} <i class={`dot ${s.status}`}></i></h2><p class="muted mono">{s.addr}</p></div>
      <div class="chip"><span>CPU:</span>{s.cpu.toFixed(2)}% <span>RAM:</span>{fmtMiB(s.ram)} <span>Storage:</span>{fmtMiB(s.disk)}</div>
    </a>
  {/each}
</div>
{#if open}
  <div class="ov">
    <button class="bd" aria-label="Tutup" onclick={close}></button>
    <div class="card dlg" role="dialog" aria-modal="true" aria-labelledby="mk-t"><form class="fm" onsubmit={make}>
      <div><h2 id="mk-t">Buat server baru</h2><p class="muted">Pilih framework. Server dibuat dengan program contoh kecil yang bisa kamu ganti lewat menu Files.</p></div>
      <div class="fws" role="radiogroup" aria-label="Framework">
        {#each FW as f}<button type="button" role="radio" aria-checked={fw === f.id} class="fw" class:on={fw === f.id} onclick={() => (fw = f.id)}><span class="mark mono">{f.mark}</span><b>{f.name}</b><small>{f.note}</small></button>{/each}
      </div>
      <div class="f"><label for="mk-name">Nama server</label><input id="mk-name" bind:this={nmInput} bind:value={nm} maxlength="40" placeholder="Contoh: Bot Discord" autocomplete="off" /></div>
      <div class="act"><button type="button" class="pill" onclick={close} disabled={busy}>Batal</button><button class="pill pri" disabled={busy || !nm.trim()}>{busy ? 'Membuat…' : 'Buat server'}</button></div>
    </form></div>
  </div>
{/if}
<style>
  .bar{display:flex;gap:12px;margin-bottom:20px;flex-wrap:wrap}.seg{display:flex;gap:4px;padding:4px;border-radius:999px;background:var(--card);border:1px solid var(--line)}
  .seg button{border:0;background:none;width:32px;height:32px;border-radius:999px;cursor:pointer;display:grid;place-items:center;color:var(--mute)}.seg .on{background:var(--card-2);color:var(--ink)}
  .seg .txt{width:auto;padding:0 14px;font-weight:500}.search{flex:1;max-width:420px}.search input{flex:1;min-width:0;background:none;border:0;outline:0}kbd{font:12px var(--mono);color:var(--dim);border:1px solid var(--line);border-radius:6px;padding:1px 6px}
  .list{display:grid;gap:16px}.list.grid{grid-template-columns:repeat(auto-fill,minmax(320px,1fr))}
  .srv{display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;padding:28px 32px;transition:border-color .2s}.srv:hover{border-color:var(--line-2)}
  h2{font-size:24px;font-weight:600;letter-spacing:-.03em;display:flex;align-items:center;gap:10px}.empty{padding:24px 0}
  .mkbtn{margin-left:auto}
  .ov{position:fixed;inset:0;z-index:50;display:grid;place-items:center;padding:16px}.bd{position:absolute;inset:0;border:0;background:rgba(0,0,0,.6);cursor:default}
  .fm{display:grid;gap:18px}.dlg{position:relative;width:min(520px,100%);padding:24px;max-height:calc(100dvh - 32px);overflow:auto;background:var(--panel)}.dlg h2{font-size:20px}.dlg p{margin-top:4px}
  .dlg .f{margin:0;max-width:none}.act{display:flex;gap:8px;justify-content:flex-end}
  .fws{display:grid;grid-template-columns:1fr 1fr;gap:10px}
  .fw{display:grid;gap:2px;justify-items:start;text-align:left;padding:14px;border-radius:14px;border:1px solid var(--line);background:var(--card);cursor:pointer}.fw:hover{border-color:var(--line-2)}.fw.on{border-color:var(--ink);background:var(--card-2)}
  .fw small{color:var(--mute)}.mark{display:grid;place-items:center;width:32px;height:32px;margin-bottom:6px;border-radius:10px;background:var(--card-2);font-size:13px;font-weight:600}.fw.on .mark{background:var(--ink);color:var(--bg)}
  @media (max-width:640px){.srv{padding:18px}h2{font-size:20px}.chip{flex-wrap:wrap;gap:6px 12px;width:100%;white-space:normal}.search{flex:1 1 100%;max-width:none}kbd{display:none}.list.grid{grid-template-columns:1fr}}
</style>
