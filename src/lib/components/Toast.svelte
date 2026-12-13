<script lang="ts">import { toasts } from '$lib/toast.svelte';</script>
<div class="ts" role="status" aria-live="polite">{#each toasts as t (t.id)}<p>{t.msg}</p>{/each}</div>
<style>.ts{position:fixed;left:50%;bottom:calc(24px + env(safe-area-inset-bottom));translate:-50% 0;display:grid;gap:8px;z-index:100}p{margin:0;padding:12px 20px;border-radius:999px;background:var(--ink);color:var(--bg);font-weight:500;animation:in .3s var(--ease)}@keyframes in{from{opacity:0;transform:translateY(8px)}}</style>
