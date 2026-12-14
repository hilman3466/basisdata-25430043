# Audit Kualitas Data Proyek – Impor Daftar Barang Baru dari Pemasok

**Nama:** Hilman Ahmad Rosyad  **NIM:** 25430043  **Kelas:** B
**Proyek:** Toko Sempurna Hemat (`tokodaring_043`)
**Kasus:** Sales pemasok mengirim daftar barang baru dalam berkas Excel (nama, kategori, harga beli, harga jual usulan, barcode). Daftar ini akan ditambahkan ke katalog `barang` (PB-01). Isinya diketik tangan oleh sales, jadi formatnya tidak seragam.
**Alur:** `barang_impor` (penampung, semua teks) → `barang_bersih` → `barang_keputusan` → `barang`
**Skrip:** `p15_kualitas_25430043.sql` (dipanggil juga oleh `install_uas`, aman dijalankan ulang)

## 1. Kerangka Kualitas (Dimensi dan Target)

| Dimensi | Aturan Toko Sempurna Hemat | Dasar | Target di tabel `barang` |
|---|---|---|---|
| Kelengkapan | Nama barang dan harga jual wajib ada | Kamus data P02 | 0 nama kosong, 0 harga kosong |
| Validitas | Harga berupa angka; barcode 12–13 digit (UPC/EAN) | AB-02 | 0 barcode salah format |
| Keunikan | Satu barang hanya sekali di katalog (barcode dan nama) | AB-01 | 0 barcode ganda, 0 nama ganda |
| Konsistensi | Kategori hanya Sembako, Mi Instan, Minuman, Jajanan, Rumah Tangga | Kamus data P02 | 0 kategori di luar daftar |
| Akurasi bisnis | Harga jual tidak boleh di bawah harga beli | AB-03 | 0 barang dijual rugi |

## 2. Profil Awal (Sebelum Pembersihan)

| Dimensi | Masalah | Jumlah kasus | Baris |
|---|---|---|---|
| Kelengkapan | Nama kosong (hanya spasi) | 1 | 4 |
| Kelengkapan | Harga jual kosong (`-`) | 1 | 11 |
| Validitas | Harga ditulis dengan `Rp` atau titik ribuan | 11 | semua kecuali 2 |
| Validitas | Barcode bukan 12–13 digit (`899270`) | 1 | 8 |
| Keunikan | Barcode sudah ada di katalog (Indomie Goreng) | 1 | 3 |
| Keunikan | Barcode ganda di dalam berkas (Teh Gelas) | 1 pasang | 2 dan 7 |
| Konsistensi | Kategori tidak dikenal (`roti`) | 1 | 5 |
| Konsistensi | Kategori beda huruf besar/kecil (`mi instan`, `MINUMAN`, `SEMBAKO`, `jajanan`, `rumah tangga`, `minuman`) | 6 | 1, 6, 7, 8, 9, 10 |

Catatan: kolom `kategori_tidak_baku` di kueri profil hanya menghitung 1, karena collation `utf8mb4_unicode_ci` tidak membedakan huruf besar dan kecil (`'mi instan' = 'Mi Instan'`). Enam kategori beda huruf ditemukan dengan membaca isi berkas, dan tetap diseragamkan saat pembersihan supaya tampilan katalog konsisten.
| Akurasi bisnis | Harga jual < harga beli (Rp1.000 < Rp1.200) | 1 | 6 |

**Masalah yang lolos constraint tetapi salah secara bisnis:** baris 6, Kopi ABC Susu, harga beli Rp1.200 dan harga jual Rp1.000. Constraint `ck_barang_harga` hanya memeriksa `harga_jual >= 0`, jadi Rp1.000 diterima tabel `barang`. Tabel `barang` juga tidak menyimpan harga beli, sehingga constraint apa pun di tabel utama tidak bisa menangkapnya. Kalau masuk, toko rugi Rp200 di setiap sachet yang terjual. Masalah ini hanya tertangkap oleh audit di tabel penampung, yang masih punya kolom harga beli dari pemasok.

## 3. Prioritas dan Tindakan

| Prioritas | Masalah | Dampak bagi toko | Tindakan |
|---|---|---|---|
| 1 (tinggi) | Harga jual < harga beli | Toko rugi di setiap penjualan dan tidak sadar | Tolak, kembalikan ke sales untuk konfirmasi harga |
| 1 (tinggi) | Barang sudah ada / ganda di berkas | Satu barang punya dua kode, stok terpecah, kasir salah pilih | Tolak (yang sudah ada) / ambil baris pertama (yang ganda) |
| 2 (tinggi) | Nama kosong, harga jual kosong | Barang tidak bisa dicari atau tidak bisa dijual | Tolak, kembalikan ke sales |
| 2 (tinggi) | Kategori tidak dikenal (`roti`) | Kode barang tidak bisa dibuat (awalan kode dari kategori) | Tolak, pemilik toko memutuskan kategori dulu |
| 3 (sedang) | Barcode salah format | Pemindai tidak cocok | Terima dengan barcode dikosongkan, barang tetap punya kode internal (AB-02), petugas memindai ulang barcode saat barang datang |
| 4 (rendah) | Harga pakai `Rp`/titik, kategori beda huruf | Hanya format | Perbaiki otomatis di tabel kerja |

## 4. Hasil Sesudah Perbaikan

| Ukuran | Sebelum (berkas impor) | Sesudah (tabel `barang`) |
|---|---|---|
| Nama kosong | 1 | 0 |
| Harga kosong / tidak valid | 1 | 0 |
| Barcode salah format | 1 | 0 (dikosongkan, dicatat) |
| Barcode ganda / sudah ada | 1 pasang + 1 | 0 |
| Nama barang ganda | – | 0 |
| Kategori tidak dikenal | 1 | 0 |
| Kategori beda huruf | 6 | 0 |
| Harga jual < harga beli | 1 | tidak masuk katalog |
| Jumlah barang di katalog | 16 | 22 (6 barang baru) |

Barang baru (stok awal 0, menunggu penerimaan barang):

| Kode | Nama | Kategori | Harga jual | Catatan |
|---|---|---|---|---|
| MIE-003 | Mie Sedaap Goreng | Mi Instan | Rp3.300 | – |
| MNM-004 | Teh Gelas 170 ml | Minuman | Rp1.000 | Baris 7 (duplikat) tidak ikut |
| RTG-004 | So Klin Lantai 780 ml | Rumah Tangga | Rp13.000 | Barcode dikosongkan, pindai ulang |
| SMB-006 | Minyak Goreng Sania 1 L | Sembako | Rp19.000 | – |
| JJN-004 | Beng-Beng | Jajanan | Rp2.000 | – |
| RTG-005 | Sunlight 755 ml | Rumah Tangga | Rp16.500 | – |

Kode barang dibuat otomatis dari awalan kategori dan nomor terbesar yang sudah ada, sehingga tetap unik (AB-01).

## 5. Daftar Baris yang Ditolak (Dikembalikan ke Sales Pemasok)

| Baris | Nama | Alasan | Yang perlu dilakukan |
|---|---|---|---|
| 3 | Indomie Goreng | Barang sudah ada di katalog (MIE-001) | Tidak perlu ditambah; jika harga berubah, ubah lewat PB-01 |
| 4 | (kosong) | Nama kosong | Sales melengkapi nama barang (barcode 8992760221028) |
| 5 | Sari Roti Tawar | Kategori `roti` tidak dikenal | Pemilik toko memutuskan: masuk Jajanan atau buat kategori baru |
| 6 | Kopi ABC Susu | Harga jual Rp1.000 < harga beli Rp1.200 | Sales/pemilik toko mengonfirmasi harga |
| 7 | teh gelas 170 ml | Barcode ganda di berkas (sama dengan baris 2) | Tidak perlu tindakan, baris 2 sudah diterima |
| 11 | Pocari Sweat 500 ml | Harga jual kosong (`-`) | Sales mengirim harga jual |
