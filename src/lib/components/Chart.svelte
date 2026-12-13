<script lang="ts">
  let { values, values2, color = '#fb923c', color2 = '#34d399', max }: { values: number[]; values2?: number[]; color?: string; color2?: string; max?: number } = $props();
  const m = $derived(max ?? Math.max(1, ...values, ...(values2 ?? [])) * 1.15);
  const line = (v: number[]) => v.map((x, i) => `${(i / (v.length - 1)) * 100},${38 - (x / m) * 36}`).join(' ');
</script>
<svg viewBox="0 0 100 40" preserveAspectRatio="none" class="ch" role="img" aria-label="Grafik">
  <polygon points={`0,40 ${line(values)} 100,40`} fill={color} opacity=".12" />
  <polyline points={line(values)} fill="none" stroke={color} stroke-width="1.5" vector-effect="non-scaling-stroke" />
  {#if values2}<polyline points={line(values2)} fill="none" stroke={color2} stroke-width="1.5" vector-effect="non-scaling-stroke" />{/if}
</svg>
<style>.ch{width:100%;height:100%;display:block}</style>
