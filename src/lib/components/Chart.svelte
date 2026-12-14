<script lang="ts">
  let { values, values2, color = '#fb923c', color2 = '#34d399', max, fmt = (n: number) => n.toFixed(1) }: { values: number[]; values2?: number[]; color?: string; color2?: string; max?: number; fmt?: (n: number) => string } = $props();
  const uid = 'g' + Math.random().toString(36).slice(2);
  const peak = $derived(Math.max(0, ...values, ...(values2 ?? [])));
  const top = $derived(max ?? Math.max(1, peak) * 1.2);
  const avg = $derived(values.reduce((a, b) => a + b, 0) / values.length);
  let at = $state<number | null>(null);
  const x = (i: number) => (i / (values.length - 1)) * 100;
  const y = (v: number) => 38 - (Math.min(v, top) / top) * 36;
  const path = (v: number[]) => v.map((p, i) => (i ? `C${x(i - 0.5)},${y(v[i - 1])} ${x(i - 0.5)},${y(p)} ${x(i)},${y(p)}` : `M0,${y(p)}`)).join('');
  function move(e: PointerEvent) {
    const r = (e.currentTarget as Element).getBoundingClientRect();
    at = Math.max(0, Math.min(values.length - 1, Math.round(((e.clientX - r.left) / r.width) * (values.length - 1))));
  }
</script>
<div class="wrap">
  <div class="plot" role="img" aria-label="Grafik, puncak {fmt(peak)}" onpointermove={move} onpointerdown={move} onpointerleave={() => (at = null)}>
    <svg viewBox="0 0 100 40" preserveAspectRatio="none">
      <defs><linearGradient id={uid} x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color={color} stop-opacity=".35" /><stop offset="1" stop-color={color} stop-opacity="0" /></linearGradient></defs>
      {#each [2, 14, 26, 38] as g}<line x1="0" x2="100" y1={g} y2={g} class="grid" />{/each}
      <path d="{path(values)}L100,40L0,40Z" fill="url(#{uid})" />
      <path d={path(values)} class="ln" stroke={color} />
      {#if values2}<path d={path(values2)} class="ln" stroke={color2} />{/if}
      {#if at !== null}<line x1={x(at)} x2={x(at)} y1="0" y2="40" class="cur" />{/if}
    </svg>
    {#if at !== null}<span class="tip">{fmt(values[at])}{values2 ? ' / ' + fmt(values2[at]) : ''}</span>{/if}
  </div>
  <footer><span>rata-rata {fmt(avg)}</span><span>puncak {fmt(peak)}</span></footer>
</div>
<style>
  .wrap { flex: 1; min-height: 0; display: flex; flex-direction: column; gap: 8px; }
  .plot { flex: 1; min-height: 0; position: relative; touch-action: pan-y; }
  svg { position: absolute; inset: 0; width: 100%; height: 100%; }
  .grid { stroke: var(--line); stroke-dasharray: 3 4; vector-effect: non-scaling-stroke; }
  .ln { fill: none; stroke-width: 2; vector-effect: non-scaling-stroke; }
  .cur { stroke: var(--line-2); vector-effect: non-scaling-stroke; }
  .tip { position: absolute; top: 0; right: 0; padding: 2px 10px; border-radius: 999px; background: var(--card-2); border: 1px solid var(--line); font-size: 12px; }
  footer { display: flex; justify-content: space-between; font-size: 12px; color: var(--mute); }
</style>
