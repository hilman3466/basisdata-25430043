# Kamus Data Final – Toko Sempurna Hemat

**Nama:** Hilman Ahmad Rosyad  **NIM:** 25430043  **Kelas:** B
**Basis data:** `tokodaring_043` (MariaDB 10.4.32, `utf8mb4_unicode_ci`)
**Sumber struktur:** hasil `install_uas_25430043.sql` (P05 DDL + P06 data + P13 view + P15 kualitas). Kamus ini dibuat dari `information_schema` setelah instalasi bersih, lalu diberi arti dan aturan dari kamus data awal P02.

## Ringkasan Struktur

| Jenis | Jumlah |
|---|---|
| Tabel operasional | 18 |
| Tabel kualitas data (P15) | 3 (`barang_impor`, `barang_bersih`, `barang_keputusan`) |
| View per peran (P13) | 5 |
| PRIMARY KEY | 19 (18 tabel operasional + `barang_impor`) |
| FOREIGN KEY | 24, semuanya `ON DELETE RESTRICT` (AB-17: riwayat tidak boleh hilang) |
| UNIQUE | 7 |
| CHECK | 15 |

Kolom bertanda **data pribadi** hanya dapat dilihat oleh peran Admin Pesanan melalui `v_admin_pesanan`.

## 1. `barang`

Katalog barang yang dijual beserta harga dan stok (PB-01, KI-04, KI-07).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_barang` | int(11) | tidak | PK |  | Identitas internal barang | AUTO_INCREMENT | Petugas Toko |
| `kode_barang` | varchar(30) | tidak | UNIQUE |  | Kode internal untuk mencari barang, juga untuk barang tanpa barcode | unik (AB-01, AB-02); awalan per kategori: SMB, MIE, MNM, JJN, RTG | Petugas Toko |
| `nama_barang` | varchar(120) | tidak |  |  | Nama barang yang dijual | wajib diisi | Petugas Toko |
| `kategori` | varchar(60) | ya |  |  | Kelompok barang | Sembako, Mi Instan, Minuman, Jajanan, Rumah Tangga (dijaga audit P15) | Petugas Toko |
| `harga_jual` | decimal(12,2) | tidak |  |  | Harga jual yang sedang berlaku | >= 0 (ck_barang_harga); boleh diubah, tidak mengubah transaksi lama (AB-03) | Pengelola Toko |
| `stok` | int(11) | tidak |  | 0 | Jumlah barang tersedia | >= 0 (ck_barang_stok, AB-04); dipotong lewat transaksi P14 | Petugas Toko |
| `stok_minimum` | int(11) | tidak |  | 0 | Batas stok untuk pesan ulang ke pemasok | >= 0 (ck_barang_stokmin); dipakai KI-04 | Pengelola Toko |
| `barcode` | varchar(50) | ya | UNIQUE |  | Barcode produsen (UPC 12 digit / EAN 13 digit) | unik, boleh kosong (AB-02); format 12–13 digit dijaga audit P15 | Petugas Toko |

CHECK: `ck_barang_harga`: harga_jual >= 0; `ck_barang_stok`: stok >= 0; `ck_barang_stokmin`: stok_minimum >= 0

## 2. `pelanggan`

Pelanggan yang memesan lewat WhatsApp/aplikasi. Berisi data pribadi.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_pelanggan` | int(11) | tidak | PK |  | Identitas internal pelanggan | AUTO_INCREMENT | Admin Pesanan |
| `nama_pelanggan` | varchar(100) | tidak |  |  | Nama pelanggan pemesan | wajib diisi; **data pribadi**, hanya terlihat di v_admin_pesanan | Admin Pesanan |
| `no_whatsapp` | varchar(20) | ya |  |  | Nomor WhatsApp untuk komunikasi pesanan | boleh kosong; **data pribadi**, hanya terlihat di v_admin_pesanan | Admin Pesanan |

## 3. `petugas`

Petugas toko dan perannya.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_petugas` | int(11) | tidak | PK |  | Identitas internal petugas | AUTO_INCREMENT | Pengelola Toko |
| `nama_petugas` | varchar(100) | tidak |  |  | Nama petugas toko | wajib diisi | Pengelola Toko |
| `peran_petugas` | varchar(50) | tidak |  |  | Tugas petugas | kasir, admin pesanan, petugas gudang, pengelola toko | Pengelola Toko |

## 4. `pesanan`

Pesanan pelanggan yang diambil di toko (AB-05, AB-06, AB-07, KI-01).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_pesanan` | int(11) | tidak | PK |  | Identitas internal pesanan | AUTO_INCREMENT | Admin Pesanan |
| `no_pesanan` | varchar(30) | tidak | UNIQUE |  | Nomor pesanan pelanggan | unik (AB-05), format ORD-26xxx | Admin Pesanan |
| `id_pelanggan` | int(11) | tidak | FK |  | Pelanggan pemilik pesanan | FK → pelanggan (RESTRICT) | Admin Pesanan |
| `tanggal_pesanan` | datetime | tidak |  |  | Waktu pesanan dibuat | wajib diisi | Admin Pesanan |
| `sumber_pesanan` | enum('whatsapp','aplikasi') | tidak |  |  | Media pemesanan | whatsapp / aplikasi (AB-06) | Admin Pesanan |
| `status_pesanan` | enum('baru','diproses','disiapkan','siap_diambil','diambil','dibatalkan') | tidak |  | 'baru' | Tahap pesanan | baru, diproses, disiapkan, siap_diambil, diambil, dibatalkan (AB-07) | Admin Pesanan |
| `potongan` | decimal(12,2) | tidak |  | 0.00 | Potongan harga untuk pesanan | >= 0 (ck_pesanan_potongan) | Admin Pesanan |
| `id_petugas_penyiap` | int(11) | ya | FK |  | Petugas yang menyiapkan barang | FK → petugas, boleh kosong selama belum disiapkan | Petugas Toko |
| `id_petugas_pemeriksa` | int(11) | ya | FK |  | Petugas yang memeriksa sebelum diserahkan | FK → petugas, boleh kosong | Petugas Toko |
| `waktu_siap_diambil` | datetime | ya |  |  | Waktu pesanan siap diambil | boleh kosong | Petugas Toko |
| `waktu_diambil` | datetime | ya |  |  | Waktu pelanggan mengambil pesanan | tidak boleh sebelum waktu siap (ck_pesanan_waktu) | Petugas Toko |

CHECK: `ck_pesanan_potongan`: potongan >= 0; `ck_pesanan_waktu`: waktu_diambil is null or waktu_siap_diambil is null or waktu_diambil >= waktu_siap_diambil

## 5. `detail_pesanan`

Barang di dalam pesanan.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_detail_pesanan` | int(11) | tidak | PK |  | Identitas baris barang dalam pesanan | AUTO_INCREMENT | Admin Pesanan |
| `id_pesanan` | int(11) | tidak | FK |  | Pesanan pemilik baris | FK → pesanan (RESTRICT) | Admin Pesanan |
| `id_barang` | int(11) | tidak | FK |  | Barang yang dipesan | FK → barang (RESTRICT) | Admin Pesanan |
| `qty` | int(11) | tidak |  |  | Jumlah barang dipesan | 1–10 per baris (ck_dpesanan_qty, P + 2) | Admin Pesanan |
| `harga_satuan` | decimal(12,2) | tidak |  |  | Harga saat barang dimasukkan ke pesanan | >= 0 (ck_dpesanan_harga, AB-10) | Admin Pesanan |
| `status_barang` | enum('aktif','dibatalkan') | tidak |  | 'aktif' | Status barang di pesanan | aktif / dibatalkan (AB-09) | Admin Pesanan |

CHECK: `ck_dpesanan_qty`: qty > 0 and qty <= 10; `ck_dpesanan_harga`: harga_satuan >= 0

## 6. `riwayat_perubahan_pesanan`

Catatan tambah/batal barang dan perubahan status pesanan (AB-08, AB-09, KI-02).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_perubahan_pesanan` | int(11) | tidak | PK |  | Identitas catatan perubahan | AUTO_INCREMENT | Admin Pesanan |
| `id_pesanan` | int(11) | tidak | FK |  | Pesanan yang berubah | FK → pesanan (RESTRICT) | Admin Pesanan |
| `id_detail_pesanan` | int(11) | ya | FK |  | Baris barang yang berubah | FK → detail_pesanan, kosong jika perubahan seluruh pesanan | Admin Pesanan |
| `id_petugas` | int(11) | tidak | FK |  | Petugas yang mencatat perubahan | FK → petugas (RESTRICT) | Admin Pesanan |
| `waktu_perubahan_pesanan` | datetime | tidak |  | current_timestamp() | Waktu perubahan dicatat | default waktu sekarang | Admin Pesanan |
| `jenis_perubahan_pesanan` | varchar(40) | tidak |  |  | Jenis perubahan | tambah barang, batal barang, batal pesanan, ubah status (AB-08, AB-09) | Admin Pesanan |
| `keterangan_perubahan` | text | ya |  |  | Penjelasan perubahan | boleh kosong | Admin Pesanan |

## 7. `penjualan`

Nota penjualan di kasir (AB-17, KI-03).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_penjualan` | int(11) | tidak | PK |  | Identitas internal transaksi penjualan | AUTO_INCREMENT | Petugas Toko |
| `no_nota` | varchar(30) | tidak | UNIQUE |  | Nomor nota penjualan | unik, format NT-26xxxxx | Petugas Toko |
| `tanggal_penjualan` | datetime | tidak |  |  | Waktu transaksi | wajib diisi | Petugas Toko |
| `id_petugas` | int(11) | tidak | FK |  | Kasir yang melayani | FK → petugas (RESTRICT) | Petugas Toko |
| `metode_pembayaran` | varchar(40) | tidak |  |  | Cara pembayaran | tunai, QRIS, transfer | Petugas Toko |

## 8. `detail_penjualan`

Barang di dalam nota penjualan.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_penjualan` | int(11) | tidak | PK, FK |  | Nota pemilik baris | FK → penjualan (RESTRICT, AB-17) | Petugas Toko |
| `id_barang` | int(11) | tidak | PK, FK |  | Barang yang terjual | FK → barang (RESTRICT) | Petugas Toko |
| `qty` | int(11) | tidak |  |  | Jumlah terjual | 1–10 per baris (ck_djual_qty); total per nota ≤ 10 dijaga transaksi P14 | Petugas Toko |
| `harga_satuan` | decimal(12,2) | tidak |  |  | Harga saat transaksi | >= 0 (ck_djual_harga); diambil dari barang.harga_jual saat transaksi (AB-10) | Petugas Toko |

CHECK: `ck_djual_qty`: qty > 0 and qty <= 10; `ck_djual_harga`: harga_satuan >= 0

## 9. `pemasok`

Pemasok barang.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_pemasok` | int(11) | tidak | PK |  | Identitas internal pemasok | AUTO_INCREMENT | Pengelola Toko |
| `nama_pemasok` | varchar(120) | tidak |  |  | Nama pemasok | wajib diisi | Pengelola Toko |
| `no_telepon` | varchar(20) | ya |  |  | Nomor telepon pemasok | boleh kosong | Pengelola Toko |
| `alamat` | varchar(200) | ya |  |  | Alamat pemasok | boleh kosong | Pengelola Toko |

## 10. `pesanan_pembelian`

Pemesanan barang ke pemasok (AB-11).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_pesanan_pembelian` | int(11) | tidak | PK |  | Identitas pemesanan ke pemasok | AUTO_INCREMENT | Pengelola Toko |
| `no_pesanan_pembelian` | varchar(30) | tidak | UNIQUE |  | Nomor pemesanan ke pemasok | unik, format PO-26xxx (AB-11) | Pengelola Toko |
| `tanggal_pemesanan` | date | tidak |  |  | Tanggal pemesanan | wajib diisi (AB-11) | Pengelola Toko |
| `id_pemasok` | int(11) | tidak | FK |  | Pemasok tujuan | FK → pemasok (RESTRICT) | Pengelola Toko |
| `status` | varchar(30) | tidak |  | 'dipesan' | Status pemesanan | dipesan, diterima sebagian, diterima | Pengelola Toko |

## 11. `detail_pesanan_pembelian`

Barang yang dipesan ke pemasok.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_pesanan_pembelian` | int(11) | tidak | PK, FK |  | Pemesanan pemilik baris | FK → pesanan_pembelian (RESTRICT) | Pengelola Toko |
| `id_barang` | int(11) | tidak | PK, FK |  | Barang yang dipesan | FK → barang (RESTRICT) | Pengelola Toko |
| `qty_pesan` | int(11) | tidak |  |  | Jumlah dipesan ke pemasok | > 0 (ck_dppembelian_qty) | Pengelola Toko |
| `harga_beli` | decimal(12,2) | tidak |  |  | Harga beli dari pemasok | >= 0 (ck_dppembelian_harga) | Pengelola Toko |

CHECK: `ck_dppembelian_qty`: qty_pesan > 0; `ck_dppembelian_harga`: harga_beli >= 0

## 12. `penerimaan_barang`

Penerimaan barang dari pemasok (AB-12, AB-13).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_penerimaan` | int(11) | tidak | PK |  | Identitas penerimaan barang | AUTO_INCREMENT | Petugas Toko |
| `no_penerimaan` | varchar(30) | tidak | UNIQUE |  | Nomor penerimaan | unik, format TRM-26xxx | Petugas Toko |
| `tanggal_penerimaan` | date | tidak |  |  | Tanggal barang datang | wajib diisi | Petugas Toko |
| `id_pesanan_pembelian` | int(11) | tidak | FK |  | Pemesanan yang diterima | FK → pesanan_pembelian (RESTRICT) | Petugas Toko |
| `id_petugas_pemeriksa` | int(11) | tidak | FK |  | Petugas yang memeriksa barang datang | FK → petugas (AB-13) | Petugas Toko |
| `no_dokumen` | varchar(50) | ya |  |  | Nomor surat jalan/faktur pemasok | boleh kosong | Pengelola Toko |
| `status_penerimaan` | varchar(30) | tidak |  |  | Hasil penerimaan | lengkap / ada selisih (AB-12) | Petugas Toko |

## 13. `detail_penerimaan`

Barang yang diterima dan selisihnya (KI-05).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_penerimaan` | int(11) | tidak | PK, FK |  | Penerimaan pemilik baris | FK → penerimaan_barang (RESTRICT) | Petugas Toko |
| `id_barang` | int(11) | tidak | PK, FK |  | Barang yang diterima | FK → barang (RESTRICT) | Petugas Toko |
| `qty_terima` | int(11) | tidak |  |  | Jumlah benar-benar diterima | >= 0 (ck_dpenerimaan_qty, AB-12) | Petugas Toko |
| `selisih` | int(11) | tidak |  | 0 | Selisih terima dikurangi pesan | disimpan saat pemeriksaan sebagai bukti (keputusan P04); dipakai KI-05 | Petugas Toko |

CHECK: `ck_dpenerimaan_qty`: qty_terima >= 0

## 14. `tagihan_pemasok`

Tagihan dari pemasok (AB-14, KI-06).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_tagihan` | int(11) | tidak | PK |  | Identitas tagihan | AUTO_INCREMENT | Pengelola Toko |
| `no_tagihan` | varchar(30) | tidak | UNIQUE |  | Nomor tagihan | unik, format TGH-26xxx (AB-14) | Pengelola Toko |
| `id_pemasok` | int(11) | tidak | FK |  | Pemasok penagih | FK → pemasok (RESTRICT) | Pengelola Toko |
| `no_faktur` | varchar(50) | tidak |  |  | Nomor faktur dari pemasok | wajib diisi (AB-14) | Pengelola Toko |
| `tanggal_tagihan` | date | tidak |  |  | Tanggal tagihan terbit | wajib diisi | Pengelola Toko |
| `jatuh_tempo` | date | tidak |  |  | Batas pembayaran | >= tanggal_tagihan (ck_tagihan_tempo, AB-14) | Pengelola Toko |
| `jumlah_tagihan` | decimal(12,2) | tidak |  |  | Nilai tagihan | > 0 (ck_tagihan_jumlah) | Pengelola Toko |
| `status_pembayaran` | varchar(30) | tidak |  | 'belum dibayar' | Status pembayaran | belum dibayar, dibayar sebagian, lunas (AB-15) | Pengelola Toko |

CHECK: `ck_tagihan_jumlah`: jumlah_tagihan > 0; `ck_tagihan_tempo`: jatuh_tempo >= tanggal_tagihan

## 15. `pembayaran_tagihan`

Pembayaran atas tagihan (AB-15).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_pembayaran_tagihan` | int(11) | tidak | PK |  | Identitas pembayaran | AUTO_INCREMENT | Pengelola Toko |
| `id_tagihan` | int(11) | tidak | FK |  | Tagihan yang dibayar | FK → tagihan_pemasok (RESTRICT, AB-15) | Pengelola Toko |
| `tanggal_pembayaran` | date | tidak |  |  | Tanggal pembayaran | wajib diisi | Pengelola Toko |
| `jumlah_bayar` | decimal(12,2) | tidak |  |  | Jumlah dibayar | > 0 (ck_pembayaran_jumlah) | Pengelola Toko |
| `metode_pembayaran` | varchar(40) | ya |  |  | Cara membayar | tunai / transfer | Pengelola Toko |

CHECK: `ck_pembayaran_jumlah`: jumlah_bayar > 0

## 16. `program_hadiah`

Program hadiah dari produsen yang dicatat internal (AB-16).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_program` | int(11) | tidak | PK |  | Identitas program hadiah | AUTO_INCREMENT | Pengelola Toko |
| `nama_program` | varchar(100) | tidak |  |  | Nama program hadiah produsen | wajib diisi (AB-16) | Pengelola Toko |
| `keterangan` | text | ya |  |  | Penjelasan program | boleh kosong | Pengelola Toko |
| `periode` | varchar(100) | ya |  |  | Masa berlaku program | boleh kosong | Pengelola Toko |

## 17. `program_hadiah_barang`

Barang yang ikut program hadiah.

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_program` | int(11) | tidak | PK, FK |  | Program hadiah | FK → program_hadiah (RESTRICT) | Pengelola Toko |
| `id_barang` | int(11) | tidak | PK, FK |  | Barang yang ikut program | FK → barang (RESTRICT) | Pengelola Toko |

## 18. `klaim_hadiah`

Klaim hadiah oleh pelanggan (KI-08).

| Kolom | Tipe | Null | Kunci | Default | Arti | Aturan | Penanggung jawab |
|---|---|---|---|---|---|---|---|
| `id_klaim` | int(11) | tidak | PK |  | Identitas klaim | AUTO_INCREMENT | Petugas Toko |
| `id_program` | int(11) | tidak | FK |  | Program yang diklaim | FK → program_hadiah (RESTRICT) | Petugas Toko |
| `id_pelanggan` | int(11) | tidak | FK |  | Pelanggan yang mengklaim | FK → pelanggan (RESTRICT) | Petugas Toko |
| `tanggal_klaim` | date | tidak |  |  | Tanggal klaim | wajib diisi | Petugas Toko |
| `status_klaim` | varchar(30) | tidak |  | 'diajukan' | Status klaim | diajukan, selesai, ditolak | Petugas Toko |

## 19. Tabel Kualitas Data (P15)

Dibuat oleh `p15_kualitas_25430043.sql` untuk impor daftar barang baru dari sales pemasok. Ketiganya bukan tabel operasional: kasir dan peran lain tidak diberi akses.

| Tabel | Isi | Keterangan |
|---|---|---|
| `barang_impor` | Tabel penampung: `baris` (PK), `nama`, `kategori`, `harga_beli`, `harga_jual`, `barcode`, semuanya teks tanpa constraint | Dibuat sekali (`CREATE TABLE IF NOT EXISTS`), diisi dengan `INSERT IGNORE`, sehingga baris impor baru bisa ditambahkan lalu skrip dijalankan ulang |
| `barang_bersih` | Hasil pembersihan: nama dirapikan, kategori baku, awalan kode, harga beli/jual sebagai angka, barcode valid atau NULL, catatan | Dibuat ulang setiap kali skrip P15 dijalankan |
| `barang_keputusan` | Isi `barang_bersih` ditambah `alasan_tolak` (NULL = diterima) | Dibuat ulang setiap kali skrip P15 dijalankan; dasar pemindahan ke `barang` dan daftar baris yang ditolak |

## 20. View per Peran (P13)

| View | Kolom | Dipakai peran | KI |
|---|---|---|---|
| `v_petugas_barang` | kode_barang, barcode, nama_barang, kategori, harga_jual, stok | Petugas Toko | KI-07 |
| `v_petugas_stok_menipis` | kode_barang, nama_barang, stok, stok_minimum (stok < stok_minimum, WITH CHECK OPTION) | Petugas Toko (SELECT, UPDATE), Pengelola Toko (SELECT) | KI-04 |
| `v_admin_pesanan` | no_pesanan, tanggal_pesanan, sumber_pesanan, status_pesanan, **nama_pelanggan**, **no_whatsapp** | Admin Pesanan | KI-01 |
| `v_pengelola_omzet_harian` | tanggal, nota, omzet | Pengelola Toko | KI-03 |
| `v_pengelola_tagihan` | no_tagihan, nama_pemasok, jumlah_tagihan, jatuh_tempo, status_pembayaran | Pengelola Toko | KI-06 |

## 21. Perubahan dari Kamus Data Awal (P02)

| Kamus awal P02 | Struktur final | Alasan |
|---|---|---|
| `qty_pesanan`, `qty_penjualan`, `harga_satuan_pesanan`, `harga_satuan_penjualan` | `qty` dan `harga_satuan` di masing-masing tabel detail | Nama tabel sudah menjelaskan konteksnya (P05) |
| `kategori_barang` | `kategori` | Disingkat di DDL P05 |
| `catatan_perubahan` di pesanan | Tabel `riwayat_perubahan_pesanan` | Satu pesanan bisa berubah berkali-kali; hasil normalisasi P04 (AB-08) |
| `selisih_penerimaan`, `diperiksa_oleh` | `detail_penerimaan.selisih`, `penerimaan_barang.id_petugas_pemeriksa` | Selisih per barang, pemeriksa sebagai FK ke petugas (P04, AB-13) |
| `periode_program` | `program_hadiah.periode` | Disingkat di DDL P05 |
| Kolom petugas penyiap/pemeriksa di formulir P02 | `pesanan.id_petugas_penyiap`, `pesanan.id_petugas_pemeriksa` | Dipetakan menjadi FK ke petugas saat normalisasi P04 |
| (tidak ada) | `barang_impor`, `barang_bersih`, `barang_keputusan` | Siklus kualitas data P15 |
