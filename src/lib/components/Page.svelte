<script lang="ts">
  import type { Snippet } from 'svelte';
  let { title, desc = '', action, children }: { title: string; desc?: string; action?: Snippet; children: Snippet } = $props();
</script>
<div class="ph"><div><h1>{title}</h1>{#if desc}<p class="muted">{desc}</p>{/if}</div>{@render action?.()}</div>
{@render children()}
