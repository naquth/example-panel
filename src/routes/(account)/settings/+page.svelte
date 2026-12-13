<script lang="ts">
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  let email = $state('user@example.com'), pw = $state(''), ok = $state(false);
  const save = (e: Event) => { e.preventDefault(); ok = true; setTimeout(() => (ok = false), 2000); pw = ''; };
</script>
<Page title="Settings" desc="Akun Anda">
  <form onsubmit={save}><div class="f"><label for="e">Email</label><input id="e" type="email" bind:value={email} /></div>
  <div class="f"><label for="p">Password baru</label><input id="p" type="password" bind:value={pw} autocomplete="new-password" /></div>
  <button class="pill pri">{ok ? 'Tersimpan' : 'Simpan perubahan'}</button></form>
</Page>
