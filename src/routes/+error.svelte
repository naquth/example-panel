<script lang="ts">import { page } from '$app/state';</script>
<div class="e"><h1>{page.status === 404 ? 'Halaman tidak ditemukan' : 'Terjadi kesalahan'}</h1><p class="muted">{page.status === 404 ? 'Alamat yang Anda buka tidak ada atau sudah dipindahkan.' : page.error?.message}</p><a class="pill pri" href="/servers">Kembali ke daftar server</a></div>
<style>.e{min-height:100dvh;display:grid;place-content:center;justify-items:center;gap:12px;text-align:center;padding:24px}h1{font-size:28px;letter-spacing:-.03em}</style>
