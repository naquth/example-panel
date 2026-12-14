<script lang="ts">
  import { tick } from 'svelte';
  import Icon from '$lib/components/Icon.svelte';
  import Chart from '$lib/components/Chart.svelte';
  import { live, sendCmd } from '$lib/live.svelte';
  import { toast } from '$lib/toast.svelte';
  import { fmtMiB } from '$lib/data';
  let box: HTMLDivElement, stick = $state(true), cmd = $state('');
  $effect(() => { live.logs.length; if (stick) tick().then(() => box && (box.scrollTop = box.scrollHeight)); });
  const onScroll = () => (stick = box.scrollHeight - box.scrollTop - box.clientHeight < 24);
  const hist: string[] = []; let hi = -1;
  const send = (e: Event) => { e.preventDefault(); if (!cmd.trim()) return; if (!sendCmd(cmd.trim())) return toast('Konsol belum terhubung ke server.'); hist.unshift(cmd); hi = -1; cmd = ''; };
  const keys = (e: KeyboardEvent) => { if (e.key === 'ArrowUp' && hi < hist.length - 1) cmd = hist[++hi]; if (e.key === 'ArrowDown') cmd = --hi >= 0 ? hist[hi] : ((hi = -1), ''); };
  const clear = () => { live.logs.length = 0; }; // TODO: kirim lewat WebSocket
  const copy = () => navigator.clipboard.writeText(box.innerText);
  const fmtUp = (s: number) => `${Math.floor(s / 3600)}h ${Math.floor((s % 3600) / 60)}m ${s % 60}s`;
  const last = (a: number[]) => a[a.length - 1];
</script>
<div class="grid">
  <section class="card con">
    <div class="cp"><button class="pill sm" onclick={clear}>Clear</button><button class="pill sm" onclick={copy}><Icon name="copy" size={16} />Copy</button></div>
    <div class="log mono" bind:this={box} onscroll={onScroll} role="log" aria-live="off">
      {#each live.logs as l}<div><span class="ts">{l.ts}</span> <b class={l.lv}>{l.lv}</b> <span class="lg">{l.lg}</span> : {l.msg}</div>{/each}
    </div>
    {#if !stick}<button class="pill icon jump" aria-label="Ke log terbaru" onclick={() => (stick = true)}><Icon name="arrow" /></button>{/if}
    <form onsubmit={send}><input bind:value={cmd} onkeydown={keys} placeholder="Enter a command (↑ untuk riwayat)" aria-label="Command" autocomplete="off" /></form>
  </section>
  <aside class="side">
    <div class="card box"><small>UPTIME</small><p>{fmtUp(live.status === 'offline' || live.status === 'starting' ? 0 : live.up)}</p></div>
    <div class="card box g"><header><span>CPU</span><b>{last(live.cpu).toFixed(1)}%</b></header><Chart values={live.cpu} color="#fb923c" max={100} /></div>
    <div class="card box g"><header><span>Memory<small>of 2 GiB</small></span><b>{fmtMiB(last(live.mem))}</b></header><Chart values={live.mem} color="#38bdf8" max={2048} /></div>
    <div class="card box g"><header><span>Network Activity</span><span class="net"><small style="color:#a78bfa">↓ {Math.round(last(live.rx))} B</small><small style="color:#34d399">↑ {Math.round(last(live.tx))} B</small></span></header><Chart values={live.rx} values2={live.tx} color="#a78bfa" color2="#34d399" /></div>
  </aside>
</div>
<style>
  .grid{display:grid;grid-template-columns:minmax(0,1fr) 360px;gap:16px;height:100%}
  .con{position:relative;display:flex;flex-direction:column;overflow:hidden;min-height:420px}
  .log{flex:1;overflow:auto;padding:20px;font-size:12.5px;line-height:1.5;overflow-wrap:anywhere}
  .ts{color:var(--dim)}.lg{color:var(--info)}.INFO{color:var(--ok);font-weight:400}.WARN{color:var(--warn);font-weight:400}.ERROR{color:var(--err);font-weight:400}.ok{color:var(--ok)}
  .cp{position:absolute;top:14px;right:14px;display:flex;gap:8px;z-index:2}.jump{position:absolute;right:20px;bottom:64px}
  form input{width:100%;border:0;border-top:1px solid var(--line);background:var(--card-2);padding:16px 20px;outline:0}
  .side{display:grid;gap:16px;align-content:start;overflow:visible;padding:0;border:0}.box{padding:20px}.box small{color:var(--mute);display:block}.box p{font-weight:500}
  .g{height:210px;display:flex;flex-direction:column;gap:12px}.g header{display:flex;justify-content:space-between;align-items:start;font-weight:500}.g header b{font-size:22px}.net{display:grid;text-align:right}
  @media (max-width:1100px){.grid{grid-template-columns:1fr}.side{grid-template-columns:repeat(auto-fit,minmax(240px,1fr))}}
  @media (max-width:640px){.con{min-height:0;height:62dvh}.log{padding:56px 12px 12px;font-size:12px}.jump{bottom:60px}}
</style>
