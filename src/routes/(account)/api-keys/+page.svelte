<script lang="ts">
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  let ks = $state([{ d: 'Bot Discord', id: 'ptlc_a1b2', used: '2 jam lalu' }]), d = $state(''), fresh = $state('');
  const add = (e: Event) => { e.preventDefault(); if (!d.trim()) return; fresh = 'ptlc_' + crypto.randomUUID().replaceAll('-', ''); ks.push({ d, id: fresh.slice(0, 9), used: 'Belum pernah' }); d = ''; };
</script>
<Page title="API Keys" desc="Kunci untuk mengakses akun dari program lain">
  <form class="f" onsubmit={add}><label for="kd">Deskripsi kunci</label><div style="display:flex;gap:8px"><input id="kd" bind:value={d} placeholder="Contoh: Bot Discord" /><button class="pill pri">Buat kunci</button></div></form>
  {#if fresh}<div class="row" style="margin-bottom:16px"><div class="grow"><b>Salin kunci ini sekarang</b><small class="mono">{fresh}</small></div><small>Tidak akan ditampilkan lagi.</small></div>{/if}
  <div class="rows">{#each ks as k, i}<div class="row"><Icon name="key" /><div class="grow"><b>{k.d}</b><small class="mono">{k.id}… · dipakai {k.used}</small></div>
    <button class="pill icon sm" aria-label="Hapus {k.d}" onclick={() => ks.splice(i, 1)}><Icon name="trash" size={16} /></button></div>{/each}</div>
</Page>
