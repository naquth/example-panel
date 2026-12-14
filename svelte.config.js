import { vitePreprocess } from '@sveltejs/vite-plugin-svelte';
// Bawaan: adapter Node (jalan di VPS/HP/Termux, tanpa workerd).
// Untuk Cloudflare Workers: ADAPTER=cloudflare npm run deploy
const cf = process.env.ADAPTER === 'cloudflare';
const adapter = cf ? (await import('@sveltejs/adapter-cloudflare')).default : (await import('@sveltejs/adapter-node')).default;
export default { preprocess: vitePreprocess(), kit: { adapter: adapter() } };
