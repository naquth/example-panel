<script lang="ts">
  import { page } from '$app/state';
  import Shell from '$lib/components/Shell.svelte';
  import Icon from '$lib/components/Icon.svelte';
  import { fmtMiB, type Status } from '$lib/data';
  import { live, connect, disconnect } from '$lib/live.svelte';
  import { api } from '$lib/api';
  import { toast } from '$lib/toast.svelte';
  let { children, data } = $props();
  const s = $derived(data.server);
  const status = $derived<Status>(live.status ?? s.status);
  const base = $derived(`/server/${page.params.id}`);
  const items = [['console', 'Console'], ['files', 'Files'], ['database', 'Database'], ['backups', 'Backups'], ['network', 'Network'], ['users', 'Users'], ['startup', 'Startup'], ['schedule', 'Schedule'], ['settings', 'Settings'], ['activity', 'Activity'], ['software', 'Software']];
  const nav = $derived(items.map(([k, label]) => ({ href: `${base}/${k}`, label, icon: k })));
  $effect(() => { connect(page.params.id as string); return disconnect; });
  const act = async (action: 'start' | 'stop' | 'restart') => {
    try { await api(`/servers/${page.params.id}/power`, { method: 'POST', body: JSON.stringify({ action }) }); }
    catch (e) { toast(e instanceof Error ? e.message : 'Gagal mengirim perintah.'); }
  };
  const last = (a: number[]) => a[a.length - 1];
  const cpu = $derived(status === 'offline' ? '0.00' : last(live.cpu).toFixed(2));
  const ram = $derived(status === 'offline' ? '0 Bytes' : fmtMiB(last(live.mem)));
</script>
{#snippet pwr()}
  <button class="pill" disabled={status !== 'offline'} onclick={() => act('start')}><Icon name="play" size={14} />Start</button>
  <button class="pill icon" disabled={status === 'offline'} onclick={() => act('restart')} aria-label="Restart"><Icon name="restart" /></button>
  <button class="pill icon" disabled={status === 'offline'} onclick={() => act('stop')} aria-label="Stop"><Icon name="stop" /></button>
{/snippet}
<Shell {nav} email={data.me.email}>
  {#snippet top()}
    <a class="pill icon dsk" href="/servers" aria-label="Kembali ke daftar server"><Icon name="servers" /></a>
    <i class={`dot ${status}`}></i><b>{s.name}</b>
    <div class="st dsk"><small>CPU</small>{cpu}%</div><div class="st dsk"><small>RAM</small>{ram}</div><div class="st dsk"><small>DISK</small>{fmtMiB(s.disk)}</div>
    <span class="sp"></span><span class="pw dsk">{@render pwr()}</span>
  {/snippet}
  <div class="strip">
    <a class="pill sm" href="/servers">‹ Semua server</a><span class="pw">{@render pwr()}</span>
    <p class="stats"><span>CPU <b>{cpu}%</b></span><span>RAM <b>{ram}</b></span><span>Disk <b>{fmtMiB(s.disk)}</b></span></p>
  </div>
  {@render children()}
</Shell>
<style>
  .st{display:grid;line-height:1.2;font-weight:500;white-space:nowrap}.st small{color:var(--mute);font-size:12px}.sp{flex:1}.pw{display:flex;gap:12px}
  b{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;min-width:0}
  .strip{display:none;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:10px;margin-bottom:14px}.strip .pw{gap:8px}
  .stats{flex:1 1 100%;display:flex;justify-content:space-between;gap:8px;padding:10px 14px;border-radius:14px;background:var(--card);border:1px solid var(--line);font-size:13px;color:var(--mute)}.stats b{color:var(--ink);font-weight:500}
  @media (max-width:1000px){.dsk{display:none}.strip{display:flex}}
</style>
