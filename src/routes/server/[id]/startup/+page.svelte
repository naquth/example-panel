<script lang="ts">
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  import { api, ApiError } from '$lib/api'; import { toast } from '$lib/toast.svelte';
  type V = { name: string; value: string };
  let cmd = $state(''), vars = $state<V[]>([]), dflt = $state<string | null>(null), busy = $state(false);
  const hint = '{{NAMA}}', base = $derived(`/servers/${page.params.id}/startup`);
  $effect(() => { api<{ command: string; variables: V[]; default_command: string | null }>(base).then((r) => { cmd = r.command; vars = r.variables; dflt = r.default_command; }).catch(() => {}); });
  async function save() {
    busy = true;
    try { await api(base, { method: 'PUT', body: JSON.stringify({ command: cmd, variables: vars }) }); toast('Tersimpan. Berlaku saat server dinyalakan berikutnya.'); }
    catch (e) { toast(e instanceof ApiError ? e.message : 'Gagal menyimpan.'); } finally { busy = false; }
  }
</script>
<Page title="Startup" desc="Perintah dan variabel saat server dinyalakan. Perubahan berlaku pada start berikutnya.">
  {#snippet action()}<button class="pill pri" disabled={busy} onclick={save}>{busy ? 'Menyimpan…' : 'Simpan perubahan'}</button>{/snippet}
  <div class="f"><label for="c">Startup command</label><textarea id="c" bind:value={cmd} placeholder={dflt ?? 'Kosong = perintah bawaan image'}></textarea>
    <small class="muted">Kosongkan untuk memakai perintah bawaan image. Tulis {hint} untuk memasukkan variabel. Perintah dijalankan lewat <span class="mono">sh -c</span>.</small></div>
  <h2 style="font-size:16px;margin:24px 0 12px">Variabel</h2>
  {#each vars as v, i}<div class="f" style="display:flex;gap:8px"><input class="mono" bind:value={v.name} placeholder="NAMA_VARIABEL" aria-label="Nama variabel" /><input bind:value={v.value} placeholder="Nilai" aria-label="Nilai variabel" /><button class="pill icon sm" aria-label="Hapus variabel" onclick={() => vars.splice(i, 1)}><Icon name="trash" size={16} /></button></div>{/each}
  <button class="pill sm" onclick={() => vars.push({ name: '', value: '' })}><Icon name="plus" size={16} />Tambah variabel</button>
  <p class="muted" style="margin-top:8px">Nama: huruf besar, angka, dan garis bawah (mis. SERVER_MEMORY). Variabel juga diteruskan ke container sebagai environment.</p>
</Page>
