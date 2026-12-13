<script lang="ts">
  import { goto } from '$app/navigation';
  import { toast } from '$lib/toast.svelte';
  import { api, ApiError } from '$lib/api';
  let email = $state(''), pw = $state('');
  let busy = $state(false);
  const go = async (e: Event) => {
    e.preventDefault();
    if (!email.includes('@') || pw.length < 6) return toast('Isi email yang valid dan password minimal 6 karakter.');
    busy = true;
    try { await api('/auth/login', { method: 'POST', body: JSON.stringify({ email, password: pw }) }); await goto('/servers'); }
    catch (err) { toast(err instanceof ApiError ? err.message : 'Tidak bisa terhubung ke server.'); }
    finally { busy = false; }
  };
</script>
<main><form class="card" onsubmit={go}>
  <h1>Masuk ke Example Panel</h1><p class="muted">Kelola server Anda dari satu tempat.</p>
  <div class="f"><label for="e">Email</label><input id="e" type="email" bind:value={email} autocomplete="username" /></div>
  <div class="f"><label for="p">Password</label><input id="p" type="password" bind:value={pw} autocomplete="current-password" /></div>
  <button class="pill pri" disabled={busy} style="width:100%;justify-content:center">{busy ? 'Memproses…' : 'Masuk'}</button>
</form></main>
<style>main{min-height:100dvh;display:grid;place-items:center;padding:24px}form{width:min(420px,100%);padding:32px}h1{font-size:26px;letter-spacing:-.03em}p{margin:6px 0 24px}.f{max-width:none}</style>
