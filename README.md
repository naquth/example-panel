<div align="center">

# Example Panel

**Panel web untuk mengelola server: konsol, file, backup, dan jadwal dalam satu tempat.**

![SvelteKit](https://img.shields.io/badge/SvelteKit-Svelte%205-FF3E00?logo=svelte&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-5-3178C6?logo=typescript&logoColor=white)
![Node](https://img.shields.io/badge/Node.js-22-5FA04E?logo=nodedotjs&logoColor=white)
![Cloudflare](https://img.shields.io/badge/Cloudflare-Workers-F38020?logo=cloudflare&logoColor=white)

[Mulai cepat](#-mulai-cepat) · [Deploy](#%EF%B8%8F-deploy-ke-cloudflare-workers) · [Troubleshooting](#-troubleshooting)

</div>

---

Frontend untuk [Example API](https://github.com/USERNAME/example-api).

## ✨ Fitur

- **Konsol real-time** dengan riwayat perintah serta grafik CPU, memori, dan jaringan
- **Manajemen file, backup, dan jadwal**
- **Pengaturan server:** startup, network, database, versi software
- **Buat server** Node.js, Python, Rust, atau Go lengkap dengan program contoh

## 🚀 Mulai cepat

**Syarat:** Ubuntu atau Debian dengan systemd, akses root, dan [Example API](https://github.com/USERNAME/example-api) yang sudah terpasang.

```bash
git clone https://github.com/USERNAME/example-panel.git
cd example-panel
chmod +x install.sh
sudo ./install.sh
```

Buka `http://127.0.0.1:5173`, lalu login dengan `ADMIN_EMAIL` dan `ADMIN_PASSWORD` dari `example-api/.env`.

| Kebutuhan | Perintah |
|---|---|
| API di mesin lain | `sudo ./install.sh --api-url https://api.contoh.com` |
| Ganti port | `sudo ./install.sh --port 8081` |
| Cloudflare Tunnel | `sudo ./install.sh --tunnel-token TOKEN` |

Untuk Tunnel, arahkan *Public Hostname* di dashboard Cloudflare ke `http://localhost:5173`.

## 🧰 Perintah installer

| Perintah | Fungsi |
|---|---|
| `./install.sh status` | Status layanan dan sambungan backend |
| `./install.sh check` | Cek update di GitHub |
| `./install.sh update` | Tarik kode, bangun ulang, restart |
| `./install.sh uninstall` | Hapus layanan, kode tetap aman |
| `./install.sh uninstall --purge --yes` | Hapus juga `node_modules` dan hasil build |

Opsi `--skip-services` memasang tanpa systemd. Pengaturan tersimpan di `.panel.env`.

## 💻 Development

```bash
npm install
npm run dev
```

Jalankan API di `127.0.0.1:8080`; Vite meneruskan `/api` ke sana.

## ☁️ Deploy ke Cloudflare Workers

1. Isi `vars.API_ORIGIN` di `wrangler.jsonc` dengan URL API.
2. Di API, samakan `FRONTEND_ORIGIN` dengan alamat panel dan set `SECURE_COOKIE=1`.
3. Deploy:

```bash
npx wrangler login
npm run deploy
```

Lewat Git (*Workers & Pages → Import repository*): build command `ADAPTER=cloudflare npm run build`, deploy command `npx wrangler deploy`.

## 🩺 Troubleshooting

| Masalah | Solusi |
|---|---|
| Backend tidak terjangkau | `./install.sh status`, lalu cek `--api-url` |
| `git pull gagal` | Ada file yang diubah di server. Lihat `GITHUB.md` |
| Runtime Cloudflare gagal di Android | Pakai `install.sh` (adapter Node) |

Dokumen lain: [INSTALL.md](INSTALL.md) · [GITHUB.md](GITHUB.md)
