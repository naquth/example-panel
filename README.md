# Example Panel (SvelteKit 5 + Cloudflare Workers)
npm install
npm run dev       # pengembangan lokal
npm run preview   # build + jalankan di runtime Workers (wrangler dev)
npx wrangler login && npm run deploy   # deploy ke Cloudflare Workers

Deploy lewat Git: Cloudflare Dashboard > Workers & Pages > Create > Import repository.
Build command: npm run build | Deploy command: npx wrangler deploy
Ganti "name" di wrangler.jsonc sesuai nama Worker Anda.
Data dummy: src/lib/data.ts dan src/lib/live.svelte.ts (ganti dengan API/WebSocket).

## Backend
Dev: jalankan example-api di 127.0.0.1:8080; Vite meneruskan /api ke sana.
Produksi: isi vars.API_ORIGIN di wrangler.jsonc (URL backend). src/hooks.server.ts meneruskan /api/* ke sana.
Di backend, FRONTEND_ORIGIN harus sama dengan alamat frontend yang dibuka di browser, dan SECURE_COOKIE=1.

## Pasang dengan satu perintah

```bash
chmod +x install.sh
./install.sh
```

Memasang Node.js, menyusun panel, dan menyalakan layanan otomatis. Opsi `--api-url` mengatur
alamat backend. Panduan lengkap: lihat `INSTALL.md`.

## Buat server

Di halaman Servers ada tombol **Buat server**: pilih Node.js, Python, Rust, atau Go, isi nama,
lalu panel membuat server dengan program contoh yang bisa diganti lewat menu Files.
