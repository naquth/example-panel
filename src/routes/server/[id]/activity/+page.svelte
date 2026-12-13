<script lang="ts">
  import { page } from '$app/state';
  import Page from '$lib/components/Page.svelte'; import Icon from '$lib/components/Icon.svelte';
  import { api } from '$lib/api';
  type A = { event: string; actor: string; at: number };
  let list = $state<A[]>([]), loading = $state(true);
  $effect(() => { api<A[]>(`/servers/${page.params.id}/activity`).then((r) => (list = r)).catch(() => {}).finally(() => (loading = false)); });
</script>
<Page title="Activity" desc="100 tindakan terakhir di server ini">
  <div class="rows">{#each list as e}<div class="row"><Icon name="activity" /><div class="grow"><b class="mono">{e.event}</b><small>{e.actor || 'sistem'}</small></div><small>{new Date(e.at * 1000).toLocaleString('id-ID')}</small></div>
  {:else}<p class="empty">{loading ? 'Memuat…' : 'Belum ada aktivitas.'}</p>{/each}</div>
</Page>
