# Pasang panel (example-panel)

Semua dikerjakan oleh `install.sh` di folder ini. Aman dijalankan berulang kali.
Pasang backend (`example-api`) lebih dulu.

## Pasang pertama kali

```bash
cd example-panel
chmod +x install.sh
./install.sh
```

Skrip memasang Node.js, menyusun panel, lalu menyalakan layanan otomatis di port 5173.

- Backend di mesin yang sama: tidak perlu opsi apa pun.
- Backend di tempat lain: `./install.sh --api-url https://api.domainmu.com`
- Ganti port: `--port 8081`
- Cloudflare Tunnel (opsional): `--tunnel-token TOKEN`, lalu di dashboard Cloudflare arahkan
  Public Hostname panel ke `http://localhost:5173`. Cukup satu hostname, karena panel
  sendiri yang meneruskan `/api` ke backend.

Login memakai email dan password admin dari backend (`ADMIN_EMAIL` dan `ADMIN_PASSWORD`
di `example-api/.env`).

Pengaturan disimpan di `.panel.env`, jadi `update` tidak perlu diberi opsi lagi.

## Perintah

| Perintah | Fungsi |
| --- | --- |
| `./install.sh update` | Tarik kode terbaru dari GitHub, susun ulang, lalu restart |
| `./install.sh check` | Cek apakah ada update baru di GitHub |
| `./install.sh status` | Lihat status layanan dan sambungan ke backend |
| `./install.sh uninstall` | Hapus layanan (kode aman) |
| `./install.sh uninstall --purge --yes` | Hapus juga node_modules dan hasil build |
| `./install.sh help` | Semua opsi |

## Pasang ulang di HP baru atau setelah container terhapus

Salin folder ini, lalu jalankan `./install.sh` lagi.

## Pemberitahuan update lewat GitHub

Hubungkan folder ini ke GitHub sekali saja (lihat `GITHUB.md`). Setelah itu terminal memberi tahu kalau ada update, dan kamu cukup mengetik `update-panel`.

## Adapter build

Bawaan memakai adapter Node, jadi berjalan di VPS atau HP tanpa workerd (runtime Cloudflare gagal jalan di Android/proot).
Untuk deploy ke Cloudflare Workers: `npm run deploy` (otomatis memakai `ADAPTER=cloudflare`).
