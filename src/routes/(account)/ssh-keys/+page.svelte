<script lang="ts">
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  let ks = $state([{ n: 'Laptop', fp: 'SHA256:4f9aDemo…' }]), n = $state(''), k = $state('');
  const add = (e: Event) => { e.preventDefault(); if (n.trim() && k.startsWith('ssh-')) { ks.push({ n, fp: 'SHA256:' + k.slice(-8) + '…' }); n = k = ''; } };
</script>
<Page title="SSH Keys" desc="Kunci publik untuk akses SFTP">
  <form class="f" onsubmit={add}><label for="sn">Nama</label><input id="sn" bind:value={n} /><label for="sk">Kunci publik</label><textarea id="sk" bind:value={k} placeholder="ssh-ed25519 AAAA..."></textarea><button class="pill pri" style="justify-self:start">Tambah kunci</button></form>
  <div class="rows">{#each ks as x, i}<div class="row"><Icon name="ssh" /><div class="grow"><b>{x.n}</b><small class="mono">{x.fp}</small></div>
    <button class="pill icon sm" aria-label="Hapus {x.n}" onclick={() => ks.splice(i, 1)}><Icon name="trash" size={16} /></button></div>{/each}</div>
</Page>
