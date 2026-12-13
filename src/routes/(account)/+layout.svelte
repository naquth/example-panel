<script lang="ts">
  import Shell from '$lib/components/Shell.svelte';
  let { children, data } = $props();
  const nav = [{ href: '/servers', label: 'Servers', icon: 'servers' }, { href: '/api-keys', label: 'API Keys', icon: 'key' }, { href: '/ssh-keys', label: 'SSH Keys', icon: 'ssh' }, { href: '/settings', label: 'Settings', icon: 'settings' }];
</script>
<Shell {nav} email={data.me.email}>{#snippet top()}{/snippet}{@render children()}</Shell>
