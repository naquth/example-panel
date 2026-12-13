import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';
// Dev dan preview: /api diteruskan ke backend Rust agar cookie sesi satu origin.
// Alamat backend bisa diganti lewat variabel API_ORIGIN (diatur oleh install.sh).
const api = { '/api': { target: process.env.API_ORIGIN ?? 'http://127.0.0.1:8080', ws: true } };
export default defineConfig({ plugins: [sveltekit()], server: { proxy: api }, preview: { proxy: api, allowedHosts: true } });
