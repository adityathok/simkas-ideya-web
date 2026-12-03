---
title: 'Menata Ulang Catatan Tunggakan Siswa dari Berkas Spreadsheet Terpisah'
description: 'Cara merapikan daftar siswa, skema cicilan, dan saldo awal tunggakan dari banyak tab Excel sebelum dipindahkan ke sistem administrasi berbasis web.'
category: 'Administrasi TU'
pubDate: '2026-11-19'
---

Banyak sekolah memulai pencatatan administrasi dengan beberapa berkas spreadsheet: satu file untuk kelas VII, satu file untuk kelas VIII, atau satu file baru setiap tahun ajaran berganti. Masalah muncul saat seorang siswa memiliki cicilan dari semester sebelumnya, pindah kelas, atau mendapat keringanan biaya.

## Tiga Sumber Kekeliruan pada File Spreadsheet Terpisah

1. **Penulisan nama siswa yang tidak seragam**: perbedaan satu huruf atau penggunaan nama panggilan membuat pencarian tunggakan di dua file berbeda gagal menemukan siswa yang sama.
2. **Perubahan nominal di tengah tahun**: ketika ada potongan bersaudara atau beasiswa yayasan, rumus di beberapa baris sering tertinggal atau tertimpa manual.
3. **Riwayat cicilan yang menumpuk dalam satu sel**: mencatat `"bayar 150rb tgl 4/9 + 200rb tgl 12/9"` di kolom keterangan menyulitkan penjumlahan otomatis per bulan.

## Langkah Persiapan Sebelum Migrasi Data

Sebelum memindahkan catatan ke sistem web seperti SIMKAS Ideya, operator tata usaha dan bendahara cukup melakukan empat langkah perapian berikut:

- **Gunakan NIS sebagai pengenal utama**: pastikan setiap siswa aktif memiliki Nomor Induk Siswa (NIS) unik di seluruh baris data.
- **Pisahkan kolom siswa aktif dan alumni**: siswa yang sudah lulus atau mutasi keluar tetap disimpan riwayat saldonya, tetapi ditandai status nonaktif agar tidak ikut tertagih pada bulan baru.
- **Catat saldo tunggakan sebagai satu angka awal per komponen**: rekap sisa tagihan hingga bulan terakhir sebelum pindah sistem dalam kolom terpisah (misalnya sisa SPP tahun lalu dan sisa daftar ulang).
- **Verifikasi daftar rombongan belajar (rombel)**: pastikan penamaan kelas konsisten (`VII-A`, `VII-B`, dan seterusnya) sehingga tagihan massal per tingkat berjalan akurat.

Dengan struktur awal yang bersih, seluruh riwayat tagihan dan kwitansi ke depan tercatat dalam satu buku induk yang dapat ditelusuri cepat saat wali murid menanyakan rincian pembayaran.
