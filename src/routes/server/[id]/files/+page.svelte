<script lang="ts">
  import { untrack } from 'svelte';
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte'; import { toast } from '$lib/toast.svelte';
  import { api, raw } from '$lib/api';
  type F = { name: string; dir: boolean; size: number; modified: number };
  const id = $derived(page.params.id);
  const url = (p: string, extra = '') => `/servers/${id}/files${extra}?path=${encodeURIComponent(p)}`;
  let dir = $state(''), items = $state<F[]>([]), loading = $state(true), sel = $state<string[]>([]);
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
  async function remove() {
    const n = sel.length;
    try { await api(`/servers/${id}/files/delete`, { method: 'POST', body: JSON.stringify({ paths: sel }) }); toast(`${n} item dihapus.`); await load(); } catch (e) { fail(e); }
  }
  async function upload(e: Event) {
    const input = e.target as HTMLInputElement;
    try { for (const f of input.files ?? []) await raw(url(join(f.name), '/content'), { method: 'PUT', body: f }); toast('Upload selesai.'); await load(); } catch (e) { fail(e); }
    input.value = '';
  }
</script>
{#if edit}
  <Page title={edit.path.split('/').pop() ?? ''} desc={'/' + edit.path}>
    {#snippet action()}<span style="display:flex;gap:8px"><button class="pill" onclick={() => (edit = null)}>Tutup</button><button class="pill pri" onclick={save}>Simpan</button></span>{/snippet}
    <div class="f" style="max-width:none"><label for="ed">Isi file</label><textarea id="ed" class="mono" style="min-height:60dvh" bind:value={edit.body}></textarea></div>
  </Page>
{:else}
  <Page title="Files" desc="">
    {#snippet action()}<span style="display:flex;gap:8px;flex-wrap:wrap">
      {#if sel.length}<button class="pill danger" onclick={remove}><Icon name="trash" size={16} />Hapus {sel.length}</button>{/if}
      <button class="pill" onclick={() => (mk = 'dir')}>Folder baru</button><button class="pill" onclick={() => (mk = 'file')}>File baru</button>
      <label class="pill pri">Upload<input type="file" multiple hidden onchange={upload} /></label></span>{/snippet}
    <nav class="mono" aria-label="Lokasi" style="margin-bottom:16px"><button class="pill sm" onclick={() => (dir = '')}>root</button>{#each dir ? dir.split('/') : [] as c, i}<span class="muted"> / </span><button class="pill sm" onclick={() => (dir = dir.split('/').slice(0, i + 1).join('/'))}>{c}</button>{/each}</nav>
    {#if mk}<form class="f" style="grid-template-columns:1fr auto auto;display:grid;gap:8px" onsubmit={create}><input bind:value={name} placeholder={mk === 'dir' ? 'Nama folder' : 'Nama file, mis. config.yml'} aria-label="Nama" /><button class="pill pri">Buat</button><button type="button" class="pill" onclick={() => (mk = '')}>Batal</button></form>{/if}
    <div class="rows">{#each items as f (f.name)}
      <div class="row"><input type="checkbox" bind:group={sel} value={join(f.name)} aria-label="Pilih {f.name}" />
        <button class="grow" style="text-align:left;background:none;border:0;cursor:pointer;display:flex;gap:12px;align-items:center" onclick={() => open(f)}><Icon name={f.dir ? 'files' : 'file'} /><b>{f.name}</b></button>
        <small>{f.dir ? '' : size(f.size)}</small><small class="hm">{f.modified ? new Date(f.modified * 1000).toLocaleString('id-ID') : ''}</small></div>
    {:else}<p class="empty">{loading ? 'Memuat…' : 'Folder ini kosong. Buat file baru atau upload dari komputer Anda.'}</p>{/each}</div>
  </Page>
{/if}
