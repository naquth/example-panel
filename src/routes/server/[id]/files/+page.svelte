<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte'; import { toast } from '$lib/toast.svelte';
  import { api, raw } from '$lib/api';
  type F = { name: string; dir: boolean; size: number; modified: number };
  const id = $derived(page.params.id);
  const url = (p: string, extra = '') => `/servers/${id}/files${extra}?path=${encodeURIComponent(p)}`;
  let dir = $state(''), items = $state<F[]>([]), loading = $state(true), sel = $state<string[]>([]);
  let q = $state(''), prog = $state(''), drag = $state(false), menu = $state('');
  const shown = $derived(items.filter((f) => f.name.toLowerCase().includes(q.toLowerCase())));
  const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
  const TOKEN = /(\/\/.*|#.*|\/\*[\s\S]*?\*\/)|("(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`)|\b(const|let|var|function|fn|return|if|else|for|while|import|from|export|class|def|async|await|use|pub|struct|func|package|true|false|null)\b|\b(\d+(?:\.\d+)?)\b/g;
  const paint = (s: string) => {
    let out = '', last = 0;
    for (const m of s.matchAll(TOKEN)) {
      const kind = m[1] ? 'c' : m[2] ? 's' : m[3] ? 'k' : 'n';
      out += esc(s.slice(last, m.index)) + `<i class="${kind}">${esc(m[0])}</i>`;
      last = m.index + m[0].length;
    }
    return out + esc(s.slice(last)) + '\n';
  };
  async function pull() {
    const link = prompt('URL file (http/https)')?.trim();
    if (!link) return;
    const n = prompt('Simpan sebagai', link.split('?')[0].split('/').pop() || 'unduhan')?.trim();
    if (!n) return;
    prog = 'dari URL…';
    try { await api(`/servers/${id}/files/pull`, { method: 'POST', body: JSON.stringify({ url: link, path: join(n) }) }); toast('File diambil.'); } catch (e) { fail(e); }
    prog = ''; await load();
  }
  let edit = $state<{ path: string; body: string } | null>(null), mk = $state<'' | 'file' | 'dir'>(''), name = $state('');
  const join = (n: string) => (dir ? `${dir}/${n}` : n);
  const fail = (e: unknown) => toast(e instanceof Error ? e.message : 'Terjadi kesalahan.');
  const size = (n: number) => (n < 1024 ? n + ' B' : n < 1048576 ? (n / 1024).toFixed(1) + ' KiB' : (n / 1048576).toFixed(1) + ' MiB');
  async function load() {
    loading = true;
    try { items = await api<F[]>(url(dir)); sel = []; } catch (e) { fail(e); } finally { loading = false; }
  }
  $effect(() => { dir; id; untrack(load); });
  async function open(f: F) {
    if (f.dir) { dir = join(f.name); return; }
    try { edit = { path: join(f.name), body: await (await raw(url(join(f.name), '/content'))).text() }; } catch (e) { fail(e); }
  }
  async function save() { try { await raw(url(edit!.path, '/content'), { method: 'PUT', body: edit!.body }); toast('File disimpan.'); } catch (e) { fail(e); } }
  async function create(e: Event) {
    e.preventDefault();
    const n = name.trim();
    if (!n || n.includes('/')) return toast('Nama tidak boleh kosong atau memuat “/”.');
    try {
      if (mk === 'dir') await api(`/servers/${id}/files/mkdir`, { method: 'POST', body: JSON.stringify({ path: join(n) }) });
      else await raw(url(join(n), '/content'), { method: 'PUT', body: '' });
      toast('Dibuat.'); name = ''; mk = ''; await load();
    } catch (e) { fail(e); }
  }
  async function remove(paths = sel) {
    if (!confirm(`Hapus permanen ${paths.length} item?\n${paths.slice(0, 5).join('\n')}`)) return;
    try { await api(`/servers/${id}/files/delete`, { method: 'POST', body: JSON.stringify({ paths }) }); toast('Dihapus.'); await load(); } catch (e) { fail(e); }
  }
  async function op(action: string, f: F) {
    const path = join(f.name);
    const hint = { move: path, copy: path + '.salinan', compress: path + '.tar.gz', extract: path.replace(/\.(tar\.gz|tgz|zip)$/i, ''), chmod: f.dir ? '755' : '644' }[action];
    const v = prompt(action === 'chmod' ? 'Permission (oktal)' : 'Path tujuan (dari root)', hint)?.trim();
    if (!v) return;
    if (action === 'chmod' && !/^[0-7]{3}$/.test(v)) return toast('Isi tiga angka oktal, mis. 755.');
    const extra = action === 'chmod' ? { mode: parseInt(v, 8) } : { to: v };
    try { await api(`/servers/${id}/files/op`, { method: 'POST', body: JSON.stringify({ action, path, ...extra }) }); toast('Selesai.'); menu = ''; await load(); } catch (e) { fail(e); }
  }
  function send(f: File) {
    return new Promise<void>((ok, no) => {
      const x = new XMLHttpRequest();
      x.open('PUT', '/api' + url(join(f.name), '/content'));
      x.upload.onprogress = (e) => (prog = `${f.name} ${Math.round((e.loaded / e.total) * 100)}%`);
      x.onload = () => (x.status < 300 ? ok() : no(new Error(x.status === 413 ? 'File melebihi 64 MiB.' : 'Upload gagal.')));
      x.onerror = () => no(new Error('Koneksi terputus.'));
      x.send(f);
    });
  }
  async function upload(files: FileList | null | undefined) {
    const list = [...(files ?? [])].filter((f) => !items.some((i) => i.name === f.name) || confirm(`Timpa ${f.name}?`));
    try { for (const f of list) await send(f); if (list.length) toast('Upload selesai.'); } catch (e) { fail(e); }
    prog = ''; await load();
  }
</script>
{#if edit}
  <Page title={edit.path.split('/').pop() ?? ''} desc={'/' + edit.path}>
    {#snippet action()}<span style="display:flex;gap:8px"><button class="pill" onclick={() => (edit = null)}>Tutup</button><button class="pill pri" onclick={save}>Simpan</button></span>{/snippet}
    <div class="f" style="max-width:none"><label for="ed">Isi file</label><div class="code mono"><pre aria-hidden="true">{@html paint(edit.body)}</pre>
      <textarea id="ed" spellcheck="false" wrap="off" bind:value={edit.body} onscroll={(e) => { const p = e.currentTarget.previousElementSibling!; p.scrollTop = e.currentTarget.scrollTop; p.scrollLeft = e.currentTarget.scrollLeft; }}
        onkeydown={(e) => { if ((e.ctrlKey || e.metaKey) && e.key === 's') { e.preventDefault(); save(); } }}></textarea></div></div>
  </Page>
{:else}
  <Page title="Files" desc="">
    {#snippet action()}<span style="display:flex;gap:8px;flex-wrap:wrap">
      {#if sel.length}<button class="pill danger" onclick={() => remove()}><Icon name="trash" size={16} />Hapus {sel.length}</button>{/if}
      <button class="pill" onclick={() => (mk = 'dir')}>Folder baru</button><button class="pill" onclick={() => (mk = 'file')}>File baru</button>
      <button class="pill" onclick={pull}>Dari URL</button>
      <label class="pill pri">Upload<input type="file" multiple hidden onchange={(e) => { upload(e.currentTarget.files); e.currentTarget.value = ''; }} /></label></span>{/snippet}
    <nav class="mono" aria-label="Lokasi" style="margin-bottom:16px"><button class="pill sm" onclick={() => (dir = '')}>root</button>{#each dir ? dir.split('/') : [] as c, i}<span class="muted"> / </span><button class="pill sm" onclick={() => (dir = dir.split('/').slice(0, i + 1).join('/'))}>{c}</button>{/each}</nav>
    {#if mk}<form class="f" style="grid-template-columns:1fr auto auto;display:grid;gap:8px" onsubmit={create}><input bind:value={name} placeholder={mk === 'dir' ? 'Nama folder' : 'Nama file, mis. config.yml'} aria-label="Nama" /><button class="pill pri">Buat</button><button type="button" class="pill" onclick={() => (mk = '')}>Batal</button></form>{/if}
    <input class="search" bind:value={q} placeholder="Cari file…" aria-label="Cari file" />
    {#if prog}<p class="muted" role="status">Mengunggah {prog}</p>{/if}
    <div class="rows drop" class:drag role="region" aria-label="Daftar file" ondragover={(e) => { e.preventDefault(); drag = true; }} ondragleave={() => (drag = false)} ondrop={(e) => { e.preventDefault(); drag = false; upload(e.dataTransfer?.files); }}>{#each shown as f (f.name)}
      <div class="row"><input type="checkbox" bind:group={sel} value={join(f.name)} aria-label="Pilih {f.name}" />
        <button class="grow" style="text-align:left;background:none;border:0;cursor:pointer;display:flex;gap:12px;align-items:center" onclick={() => open(f)}><Icon name={f.dir ? 'files' : 'file'} /><b>{f.name}</b></button>
        <small>{f.dir ? '' : size(f.size)}</small><small class="hm">{f.modified ? new Date(f.modified * 1000).toLocaleString('id-ID') : ''}</small>
        <button class="pill sm" aria-label="Aksi {f.name}" aria-expanded={menu === f.name} onclick={() => (menu = menu === f.name ? '' : f.name)}>⋯</button>
        {#if menu === f.name}<div class="acts">
          <button class="pill sm" onclick={() => op('move', f)}>Rename / pindah</button>
          <button class="pill sm" onclick={() => op('copy', f)}>Salin</button>
          {#if !f.dir}<a class="pill sm" href={'/api' + url(join(f.name), '/download')} download>Download</a>{/if}
          <button class="pill sm" onclick={() => op('compress', f)}>Kompres</button>
          {#if /\.(tar\.gz|tgz|zip)$/i.test(f.name)}<button class="pill sm" onclick={() => op('extract', f)}>Ekstrak</button>{/if}
          <button class="pill sm" onclick={() => op('chmod', f)}>Permission</button>
          <button class="pill sm danger" onclick={() => remove([join(f.name)])}>Hapus</button>
        </div>{/if}</div>
    {:else}<p class="empty">{loading ? 'Memuat…' : 'Folder ini kosong. Buat file baru atau upload dari komputer Anda.'}</p>{/each}</div>
  </Page>
{/if}

<style>
  .search { width: 100%; height: 44px; margin-bottom: 12px; padding: 0 18px; border-radius: 999px; border: 1px solid var(--line); background: var(--card); color: inherit; }
  .drop { border-radius: 18px; outline: 2px dashed transparent; outline-offset: 6px; }
  .drop.drag { outline-color: var(--line-2); }
  .row { flex-wrap: wrap; }
  .acts { display: flex; flex-wrap: wrap; gap: 8px; width: 100%; padding-top: 12px; border-top: 1px solid var(--line); }
  .code { position: relative; height: 65dvh; border: 1px solid var(--line); border-radius: 16px; background: var(--card); overflow: hidden; }
  .code pre, .code textarea { position: absolute; inset: 0; width: 100%; height: 100%; margin: 0; padding: 16px; border: 0; font: 14px/1.6 'JetBrains Mono', monospace !important; white-space: pre; tab-size: 2; overflow: auto; }
  .code textarea { background: transparent; color: transparent; caret-color: var(--ink); resize: none; }
  .code :global(i) { font-style: normal; }
  .code :global(.c) { color: var(--mute); } .code :global(.s) { color: #34d399; } .code :global(.k) { color: #a78bfa; } .code :global(.n) { color: #fb923c; }
  .rows { gap: 0; border: 1px solid var(--line); border-radius: 16px; overflow: hidden; background: var(--card); }
  .row { border: 0; border-bottom: 1px solid var(--line); border-radius: 0; padding: 12px 16px; }
  .row:last-child { border-bottom: 0; }
  .row:hover { background: color-mix(in srgb, var(--ink) 4%, var(--card)); }
</style>
