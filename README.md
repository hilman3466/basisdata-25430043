# Praktikum Basis Data

**Nama:** HILMAN AHMAD ROSYAD  
**NIM:** 25430043  
**Kelas:** B  
**Mata Kuliah:** Praktikum Basis Data (Semester 3)  
**Dosen:** Dedi Irawan

**Lingkungan:** XAMPP 8.2.12 — MariaDB 10.4.32 — phpMyAdmin 5.2.1  
**Parameter P:** (43 mod 9) + 1 = **8** → batas item per transaksi P + 2 = **10**

## Identitas Proyek

**Tema:** Toko Daring (E-Commerce)  
**Kode Tema:** tokodaring  
**Basis Data Proyek:** `tokodaring_043`  
**Akun Proyek:** `dev_043`  
**Nama Organisasi:** Toko Sempurna Hemat

### Lingkup Layanan

Toko Sempurna Hemat merupakan toko yang menjual berbagai kebutuhan sehari-hari,
seperti makanan ringan, minuman, susu, sampo, korek, obat-obatan, sembako, dan
kebutuhan rumah tangga. Toko melayani pembeli yang datang langsung maupun
pelanggan yang melakukan pemesanan melalui WhatsApp atau aplikasi sebelum
datang ke toko.

Sistem yang dirancang digunakan untuk membantu pencatatan barang, harga, stok,
pelanggan, pesanan, pembayaran, penerimaan barang dari pemasok, tagihan, serta
informasi program hadiah. Untuk pesanan dari jarak jauh, barang disiapkan oleh
pihak toko dan pelanggan datang sendiri ke toko untuk mengambil pesanannya.
Sistem ini juga membantu mengurangi antrean dan membuat perubahan maupun
riwayat pesanan lebih mudah dicatat.

## Cara Instalasi (UAS)

1. Unduh repositori ini (Code → Download ZIP), lalu ekstrak, misalnya ke `C:\xampp\uas_043`.
2. Buka Shell XAMPP dan masuk ke folder repositori:

       cd C:\xampp\uas_043\basisdata-25430043-main
       mysql -u root -p
       SOURCE install_uas_25430043.sql;

   Skrip menghapus `tokodaring_043`, membuatnya lagi, lalu menjalankan berurutan:
   `p05_ddl` (18 tabel) → `p06_data` (data sampel) → `p13_view` (5 view per peran) → `p15_kualitas` (impor 12 barang, 6 masuk katalog).
   Baris terakhir menampilkan pemeriksaan: 21 tabel, 5 view, 24 FOREIGN KEY, 15 CHECK, 22 barang, 80 nota penjualan.
3. **Akun dan role** dibuat terpisah sebagai root dengan `p13_role_25430043.sql`. Sebelum dijalankan, ganti placeholder `<password_petugas>`, `<password_admin>`, dan `<password_pengelola>` dengan password asli. Password asli tidak disimpan di repositori. Jika akun sudah ada, skrip tidak mengubahnya (`IF NOT EXISTS`), dan hak akses ke view tetap berlaku setelah instalasi ulang.
4. Demo semua kebutuhan informasi (KI-01 s.d. KI-08) sebagai `dev_043`:

       mysql -u dev_043 -p
       SOURCE p16_demo_ki_25430043.sql;

Akun `dev_043` hanya punya hak ke `tokodaring_043` (dibuat di P01 dengan `p01_lingkungan_25430043.sql`).

## Peran dan Hak Akses

### Proyek Toko Sempurna Hemat (`tokodaring_043`)

| Akun | Role | Boleh mengakses | Tidak boleh |
|---|---|---|---|
| `dev_043` | – (pemilik proyek) | Semua tabel dan view di `tokodaring_043` | Basis data lain |
| `petugas_043` | `r_petugas_043` | SELECT `v_petugas_barang`; SELECT, UPDATE `v_petugas_stok_menipis` (WITH CHECK OPTION) | Tabel dasar, data pelanggan, omzet, tagihan |
| `admin_043` | `r_admin_043` | SELECT `v_admin_pesanan` (satu-satunya view yang memuat `nama_pelanggan` dan `no_whatsapp`) | Tabel dasar, harga, stok, omzet, tagihan |
| `pengelola_043` | `r_pengelola_043` | SELECT `v_pengelola_omzet_harian`, `v_pengelola_tagihan`, `v_petugas_stok_menipis` | Tabel dasar, data pelanggan |

### Kopma (`kopma_043`, praktikum)

| Akun | Role | Boleh mengakses |
|---|---|---|
| `mhs_043` | – | Semua tabel `kopma_043` (akun praktikum P01) |
| `kasir_043` | (dicabut) | Akun dikunci (`ACCOUNT LOCK`) pada latihan E.2 P13 |
| `ketua_043` | `r_ketua_043` | SELECT `v_omzet_harian`, `v_barang_menipis` |

## Daftar Perubahan Sejak UTS

| Pertemuan | Perubahan | Berkas |
|---|---|---|
| P09 | Data Kopma direvisi (revisi 2) agar sesuai hasil yang diharapkan Modul 10–12; data proyek tidak berubah. | `kopma_data_lanjutan_25430043.sql` |
| P09–P12 | Kueri laporan ringkasan, JOIN, subquery, CTE, dan window function. Semua KI-01 s.d. KI-08 kini terjawab, termasuk KI-02, KI-03, KI-05, dan KI-08 yang di UTS belum bisa dijawab dengan satu tabel. | `p09_*` s.d. `p12_*` |
| P13 | 5 view per peran dan 3 role; data pribadi pelanggan hanya terlihat oleh Admin Pesanan. | `p13_view_25430043.sql`, `p13_role_25430043.sql` |
| P14 | Transaksi penjualan dengan COMMIT/ROLLBACK. Utang desain UTS (UJ-P12, batas 10 item per nota) **lunas**: nota 15 item di-ROLLBACK. Penjualan melebihi stok juga dibatalkan (AB-04). | `p14_transaksi_25430043.sql` |
| P15 | Siklus kualitas data untuk impor barang baru dari pemasok: 3 tabel kualitas (`barang_impor`, `barang_bersih`, `barang_keputusan`), 6 barang baru masuk katalog, 6 baris ditolak. Ditambahkan `SET NAMES ... utf8mb4_unicode_ci` untuk mencegah ERROR 1267. | `p15_kualitas_25430043.sql`, `p15_audit_kualitas_25430043.md` |
| P16 | Skrip instalasi UAS, demo KI, kamus data final, dan dokumen UAS. | `install_uas_25430043.sql`, `p16_demo_ki_25430043.sql`, `kamus_data_25430043.md`, `p16_uas_25430043.md` |
| Koreksi | Ringkasan UTS menyebut 18 CHECK; jumlah sebenarnya **15 CHECK** (hitungan lama ikut menghitung baris komentar). Struktur tabel tidak berubah. | `p08_uts_25430043.md` (dicatat di sini) |

Struktur 18 tabel P05 tidak diubah sejak UTS. Tabel baru hanya 3 tabel kualitas data P15.

## Berkas Utama

| Isi | Berkas |
|---|---|
| Kebutuhan data (PB, AB, KI, kamus awal) | `p02_kebutuhan_data_25430043.md` |
| ERD dan normalisasi | `p03_erd_25430043.drawio`, `p04_normalisasi_25430043.md`, `p04_erd_update_25430043.drawio`, `p05_erd_fisik_25430043.png` |
| DDL dan data | `p05_ddl_25430043.sql`, `p06_data_25430043.sql` |
| Kamus data final | `kamus_data_25430043.md` |
| Instalasi | `install_uts_25430043.sql` (UTS), `install_uas_25430043.sql` (UAS) |
| Dokumen UAS | `p16_uas_25430043.md` |
| Laporan P01–P16 | folder `laporan/` |
