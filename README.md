# SIMKAS Ideya

Situs pemasaran statis untuk SIMKAS Ideya, perangkat lunak web manajemen keuangan dan administrasi sekolah (kasir, tagihan SPP, tabungan, akuntansi, laporan keuangan, data siswa, kepegawaian, PPDB, dan portal siswa). Dibangun dengan Astro, Tailwind CSS 4, dan daisyUI 5.

## Menjalankan proyek

```sh
npm ci
npm run dev
```

Server pengembangan berjalan di `http://localhost:4321`. Untuk menjalankannya di latar belakang:

```sh
npx astro dev --background
npx astro dev status
npx astro dev logs
npx astro dev stop
```

## Perintah

| Perintah          | Kegunaan                                                  |
| :---------------- | :-------------------------------------------------------- |
| `npm run dev`     | Server pengembangan dengan hot reload                     |
| `npm run build`   | Build produksi ke `dist/`                                 |
| `npm run preview` | Menyajikan hasil build secara lokal                       |
| `npm run check`   | Pemeriksaan tipe dan diagnostik Astro (`astro check`)     |

## Konfigurasi domain

`astro.config.mjs` membaca `PUBLIC_SITE_URL` dari environment. Nilai ini menjadi dasar canonical URL, RSS, sitemap, dan gambar Open Graph, jadi harus diisi dengan origin produksi sebelum build.

```sh
cp .env.example .env
```

Variabel yang tersedia:

| Variabel          | Contoh                    | Keterangan                       |
| :---------------- | :------------------------ | :------------------------------- |
| `PUBLIC_SITE_URL` | `https://simkas.example.id` | Origin produksi tanpa garis miring di akhir |

Bila tidak diisi, build memakai `https://example.com` sebagai fallback. Jangan rilis ke produksi dengan nilai fallback tersebut.

## Struktur

```text
src/
├── assets/fonts/          Atkinson Hyperlegible (lokal, tanpa CDN)
├── components/
│   ├── BaseHead.astro     Meta tag, canonical, Open Graph
│   ├── Header.astro       Navigasi utama dan menu seluler
│   ├── Footer.astro       Navigasi kaki halaman
│   └── landing/           Bagian-bagian halaman beranda
├── content/blog/          Artikel panduan (Markdown)
├── content.config.ts      Skema koleksi blog
├── layouts/               Kerangka halaman dan artikel
├── pages/                 Rute: beranda, /tentang, /blog, artikel, RSS
└── styles/global.css      Token tema, tipografi, dan aturan dasar
```

## Menulis artikel

Artikel adalah berkas Markdown di `src/content/blog/`. Frontmatter mengikuti skema di `src/content.config.ts`:

```yaml
---
title: 'Judul artikel'
description: 'Ringkasan satu kalimat untuk kartu dan meta description.'
category: 'Keuangan & Kas'
pubDate: 2026-12-01
updatedDate: 2026-12-05
---
```

`category` opsional dan default-nya `Tata Kelola Sekolah`. Nilai yang dipakai saat ini: `Tata Kelola Sekolah`, `Keuangan & Kas`, `Tutup Buku`, `Administrasi TU`. `heroImage` opsional; tanpa gambar, halaman artikel memakai gambar Open Graph bawaan. Nama berkas menjadi slug URL, jadi `checklist-tutup-buku.md` menjadi `/blog/checklist-tutup-buku/`.

## Tema dan gaya

Halaman memakai tema daisyUI `corporate` yang didefinisikan ulang di `src/styles/global.css`: sudut siku (`--radius-*: 0rem`), garis tipis (`--border: 0.5px`), tanpa bayangan dan tanpa tekstur. Warna semantik disimpan sebagai token `--color-*`; jangan menulis nilai warna langsung di komponen.

Tiga hal yang perlu diingat saat mengubah tampilan:

- Setiap token warna harus lolos kontras minimum terhadap `base-100` (`#ffffff`) dan `base-200` (`#e8e8e8`).
- Label di atas `bg-neutral` memakai `text-accent-inverse`, bukan `text-accent`.
- Kelas daisyUI yang tidak menghasilkan CSS (misalnya `input-bordered`) akan diam-diam diabaikan, jadi periksa hasil build sebelum mengandalkannya.

## Aksesibilitas

Ambang yang dipakai: teks normal 4.5:1, teks besar 3:1, batas kontrol dan elemen grafis 3:1 (WCAG 2.2 AA).

| Token                | Nilai        | Di `base-100` | Di `base-200` |
| :------------------- | :----------- | ------------: | ------------: |
| `--color-primary`    | `#0069ab`    |          5.82 |          4.75 |
| `--color-secondary`  | `#445671`    |          7.46 |          6.09 |
| `--color-accent`     | `#006f65`    |          6.07 |          4.95 |
| `--color-info`       | `#006b91`    |          5.98 |          4.88 |
| `--color-success`    | `#007422`    |          5.96 |          4.87 |
| `--color-error`      | `#b71824`    |          6.63 |          5.41 |
| `--color-warning`    | `#fdc700`    |          1.57 |          1.28 |

`warning` sengaja tetap terang dan hanya dipakai bersama konten hitam. `--color-accent-inverse` (`#5ccdc0`) dipakai sebagai teks di atas `bg-neutral` (10.95:1). Teks putih di atas `primary`, `secondary`, `accent`, `info`, `success`, dan `error` lolos 4.5:1.

Batas kolom isian diatur lewat `--input-color` pada 60% `base-content`, yang memberi 4.53:1 di `base-100` dan 3.69:1 di `base-200`; pengaturan bawaan daisyUI (20%) hanya sekitar 1.5:1. Aturan ini memakai `:where()` agar tingkat spesifisitasnya tetap setara `.input`, sehingga aturan fokus dan `.input-error` bawaan daisyUI tetap menang.

Selain warna, situs menyediakan skip link, fokus yang terlihat (`:focus-visible` 2px), target sentuh minimal 44px, tab yang bisa dioperasikan dengan tombol panah, dan `prefers-reduced-motion` yang mematikan transisi.

## Aset merek

| Berkas               | Ukuran     | Sumber                                     |
| :------------------- | :--------- | :----------------------------------------- |
| `public/favicon.svg` | 64×64      | Marka utama, dipakai di tab peramban       |
| `public/favicon.ico` | 16/32/48   | Diturunkan dari `favicon.svg`              |
| `public/og-image.png`| 1200×630   | Pratinjau sosial, dipakai `BaseHead.astro` |

Palet merek: navy `#102438`, krem `#FAF8F4`, amber `#F0B45A`.

## Deploy

Hasil build adalah berkas statis di `dist/`. Unggah seluruh isi direktori tersebut ke hosting statis mana pun (Netlify, Vercel, Cloudflare Pages, atau server Nginx). Pastikan `PUBLIC_SITE_URL` sudah diisi di environment build.

Untuk server produksi `https://simkas.ideyaweb.com`, repo ini punya skrip deploy yang menjalankan seluruh alur: cek tipe, build, rsync `dist/` ke `/var/www/simkas-ideya-web-lp` (docroot Caddy), lalu smoke test HTTPS.

```sh
./deploy.sh
```

Opsi: `--skip-check` melewati `astro check`, `--skip-smoke` melewati verifikasi HTTPS, `--dry-run` hanya menampilkan rencana rsync tanpa menulis apa pun. Skrip menolak jalan bila `.env` tidak ada, `PUBLIC_SITE_URL` masih domain contoh, atau diakhiri garis miring.
