<script lang="ts">
  import { page } from '$app/state';
  import Icon from './Icon.svelte';
  import { goto } from '$app/navigation';
  import { api } from '$lib/api';
  import type { Snippet } from 'svelte';
  type Item = { href: string; label: string; icon: string };
  let { nav, top, children, email = '' }: { nav: Item[]; top: Snippet; children: Snippet; email?: string } = $props();
  let open = $state(true), dark = $state(true);
  const on = (h: string) => page.url.pathname === h || page.url.pathname.startsWith(h + '/');
  $effect(() => { page.url.pathname; if (matchMedia('(max-width:820px)').matches) open = false; });
  const logout = () => api('/auth/logout', { method: 'POST' }).catch(() => {}).finally(() => goto('/login'));
  const toggleTheme = () => { dark = !dark; document.documentElement.dataset.theme = dark ? 'dark' : 'light'; };
</script>
<div class="app" class:closed={!open}>
  {#if open}<button class="bd" aria-label="Tutup menu" onclick={() => (open = false)}></button>{/if}
  <aside>
    <a class="brand" href="/servers"><span class="av">E</span><b>Example Panel</b></a>
    <nav aria-label="Menu utama">{#each nav as n}<a href={n.href} class:on={on(n.href)} aria-current={on(n.href) ? 'page' : undefined}><Icon name={n.icon} /><span>{n.label}</span></a>{/each}</nav>
    <button class="out" onclick={logout}>Keluar</button>
  </aside>
  <header>
    <button class="pill icon" onclick={() => (open = !open)} aria-label="Tampilkan atau sembunyikan menu"><Icon name="sidebar" /></button>
    <div class="slot">{@render top()}</div>
    <button class="pill icon" onclick={toggleTheme} aria-label="Ganti tema"><Icon name="sun" /></button>
    <button class="pill me" aria-label="Menu akun"><span class="av s">{(email[0] ?? '?').toUpperCase()}</span><span class="em">{email} <Icon name="down" size={14} /></span></button>
  </header>
  <main>{@render children()}</main>
</div>
<style>
  .app{display:grid;grid-template-columns:300px minmax(0,1fr);grid-template-rows:auto 1fr;height:100dvh;gap:0 12px;padding:12px 12px 0 0;transition:grid-template-columns .3s var(--ease)}
  .app.closed{grid-template-columns:0 minmax(0,1fr)}.app.closed aside{opacity:0;pointer-events:none}
  aside{grid-row:1/3;padding:20px 12px;overflow:hidden;transition:opacity .2s}
  .brand{display:flex;align-items:center;gap:12px;padding:0 12px 20px;font-size:16px}
  .av{width:40px;height:40px;border-radius:50%;background:var(--card-2);display:grid;place-items:center;font-weight:600}.av.s{width:22px;height:22px;font-size:11px}
  nav{display:grid;gap:4px}nav a{display:flex;align-items:center;gap:12px;height:40px;padding:0 16px;border-radius:12px;color:var(--mute);font-weight:500}
  nav a:hover{color:var(--ink)}nav a.on{background:var(--card-2);color:var(--ink)}
  .out{background:none;border:0;cursor:pointer;text-align:left;display:block;margin:16px 16px 0;color:var(--dim);font-size:13px}.out:hover{color:var(--ink)}
  header{display:flex;align-items:center;gap:12px;padding:8px 0 12px 12px;min-width:0}.slot{flex:1;min-width:0;display:flex;align-items:center;gap:12px}
  main{background:var(--panel);border:1px solid var(--line);border-radius:28px 28px 0 0;padding:clamp(12px,2.5vw,28px);overflow:auto;min-height:0}
  .bd{display:none}
  @media (max-width:820px){
    .app{grid-template-columns:minmax(0,1fr);padding:0;gap:0}.app.closed{grid-template-columns:minmax(0,1fr)}
    aside{position:fixed;inset:0 auto 0 0;width:min(300px,85vw);background:var(--bg);z-index:30;border-right:1px solid var(--line);transform:translateX(-100%);opacity:1;pointer-events:auto;transition:transform .3s var(--ease);padding-top:calc(20px + env(safe-area-inset-top));overflow:auto}
    .app:not(.closed) aside{transform:none}.app.closed aside{opacity:1;pointer-events:none}
    .bd{display:block;position:fixed;inset:0;z-index:25;border:0;background:rgba(0,0,0,.55)}
    header{padding:calc(8px + env(safe-area-inset-top)) 12px 10px;gap:8px}.em{display:none}.me{padding:0 12px}
    main{border-radius:20px 20px 0 0;border-width:1px 0 0;padding:12px 12px calc(12px + env(safe-area-inset-bottom))}
    nav a{height:46px}
  }
</style>
