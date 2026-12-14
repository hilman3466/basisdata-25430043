-- =====================================================================
-- p16_demo_ki_25430043.sql
-- Demo UAS: satu kueri untuk setiap kebutuhan informasi (KI-01 s.d. KI-08)
-- Nama : Hilman Ahmad Rosyad | NIM : 25430043 | Kelas B
-- Jalankan setelah install_uas_25430043.sql, sebagai dev_043:
--   SOURCE p16_demo_ki_25430043.sql;
-- Kolom pertama setiap hasil menyebut KI dan asal kuerinya.
-- =====================================================================
USE tokodaring_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- KI-01 | Status pesanan pelanggan (P09 L03)
SELECT 'KI-01 L03' AS ki, status_pesanan, COUNT(*) AS jumlah
FROM pesanan GROUP BY status_pesanan ORDER BY jumlah DESC;

-- KI-02 | Perubahan isi pesanan (P10 J01)
SELECT 'KI-02 J01' AS ki, ps.no_pesanan, pl.nama_pelanggan,
       r.jenis_perubahan_pesanan, b.nama_barang, pt.nama_petugas AS dicatat_oleh
FROM riwayat_perubahan_pesanan r
JOIN pesanan        ps ON ps.id_pesanan        = r.id_pesanan
JOIN pelanggan      pl ON pl.id_pelanggan      = ps.id_pelanggan
JOIN detail_pesanan dp ON dp.id_detail_pesanan = r.id_detail_pesanan
JOIN barang         b  ON b.id_barang          = dp.id_barang
JOIN petugas        pt ON pt.id_petugas        = r.id_petugas
ORDER BY r.waktu_perubahan_pesanan;

-- KI-03 | Barang terlaris di setiap kategori (P12 W01, DENSE_RANK)
WITH terjual AS (
  SELECT b.kategori, b.nama_barang, SUM(d.qty) AS qty
  FROM detail_penjualan d JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori, b.nama_barang),
peringkat AS (
  SELECT kategori, nama_barang, qty,
         DENSE_RANK() OVER (PARTITION BY kategori ORDER BY qty DESC) AS rk
  FROM terjual)
SELECT 'KI-03 W01' AS ki, kategori, nama_barang, qty AS terjual
FROM peringkat WHERE rk = 1 ORDER BY terjual DESC;

-- KI-04 | Barang di bawah stok minimum (view P13 v_petugas_stok_menipis)
SELECT 'KI-04 view' AS ki, kode_barang, nama_barang, stok, stok_minimum
FROM v_petugas_stok_menipis;

-- KI-05 | Selisih barang dipesan vs diterima (P10 J03)
SELECT 'KI-05 J03' AS ki, pb.no_penerimaan, b.nama_barang, dp.qty_terima, dp.selisih
FROM penerimaan_barang pb
JOIN detail_penerimaan dp ON dp.id_penerimaan = pb.id_penerimaan
JOIN barang            b  ON b.id_barang      = dp.id_barang
WHERE dp.selisih <> 0
ORDER BY pb.tanggal_penerimaan;

-- KI-06 | Sisa tagihan pemasok (P10 J05)
SELECT 'KI-06 J05' AS ki, t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan,
       t.jumlah_tagihan - IFNULL(SUM(bt.jumlah_bayar), 0) AS sisa, t.jatuh_tempo
FROM tagihan_pemasok t
JOIN pemasok pm ON pm.id_pemasok = t.id_pemasok
LEFT JOIN pembayaran_tagihan bt ON bt.id_tagihan = t.id_tagihan
GROUP BY t.id_tagihan, t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan, t.jatuh_tempo
ORDER BY sisa DESC;

-- KI-07 | Cari barang dengan nama, kode, atau barcode (view P13 v_petugas_barang)
SELECT 'KI-07 view' AS ki, kode_barang, barcode, nama_barang, harga_jual
FROM v_petugas_barang
WHERE nama_barang LIKE '%mie%' OR kode_barang = 'SMB-003' OR barcode = '8886008101053';

-- KI-08 | Klaim hadiah pelanggan (P10 J02)
SELECT 'KI-08 J02' AS ki, k.tanggal_klaim, pl.nama_pelanggan, ph.nama_program, k.status_klaim
FROM klaim_hadiah k
JOIN pelanggan      pl ON pl.id_pelanggan = k.id_pelanggan
JOIN program_hadiah ph ON ph.id_program   = k.id_program
ORDER BY k.tanggal_klaim;
