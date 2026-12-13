-- P10 JOIN Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Data: kopma_data_lanjutan_25430043.sql revisi 2 (75 nota, 146 baris detail)
USE kopma_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ===== D.1 INNER JOIN: barang terlaris Oktober =====
-- KI-02 | Barang apa yang paling laku bulan Oktober?
-- Jalur ERD: barang -> detail_penjualan -> penjualan
-- Hasil yang diharapkan: Roti Cokelat (18) teratas, disusul Penghapus (15)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang    b ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- Titik Analisis 1: usulan kueri untuk petugas gudang
-- barang laku Oktober yang stoknya sudah di bawah minimum, beserta jumlah yang perlu dipesan
-- Hasil yang diharapkan: Roti Cokelat, terjual 18, stok 6, minimum 10
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual_oktober,
       b.stok_barang, b.stok_min_barang,
       b.stok_min_barang - b.stok_barang + SUM(d.qty_detail_penjualan) AS saran_pesan
FROM barang b
JOIN detail_penjualan d ON d.id_barang    = b.id_barang
JOIN penjualan        p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
  AND b.stok_barang < b.stok_min_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang;

-- ===== D.2 JOIN tiga tabel: anggota belanja terbesar =====
-- KI-04 | Siapa anggota yang paling banyak berbelanja?
-- Jalur ERD: anggota -> penjualan -> detail_penjualan
-- Hasil yang diharapkan: 5 anggota, teratas A-0461 Bagas Prasetyo (8 nota, Rp117.500)
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan        p ON p.id_anggota   = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- ===== D.3 LEFT JOIN: barang yang belum pernah terjual =====
-- Jalur ERD: barang -> detail_penjualan (sisi barang tanpa pasangan)
-- Hasil yang diharapkan: MKN-004 Wafer Cokelat, baris_terjual 0
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- Titik Analisis 2: versi COUNT(*)
-- Hasil yang diharapkan: 0 baris, karena Wafer Cokelat dihitung 1
SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(*) = 0;

-- ===== D.4 Membuktikan perkalian Kartesius =====
-- Hasil yang diharapkan: 75 x 146 = 10950 baris tanpa syarat, 146 baris dengan syarat
SELECT (SELECT COUNT(*) FROM penjualan)                  AS baris_penjualan,
       (SELECT COUNT(*) FROM detail_penjualan)           AS baris_detail,
       (SELECT COUNT(*) FROM penjualan, detail_penjualan) AS tanpa_syarat,
       (SELECT COUNT(*) FROM penjualan p
          JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan) AS dengan_syarat;

-- ===== E. Latihan dan Modifikasi =====
-- E.1 | Setiap nota Oktober dengan nama kasir dan nama anggota ("Umum" untuk pembeli umum)
-- Jalur ERD: penjualan -> petugas ; penjualan -> anggota (LEFT JOIN karena id_anggota boleh NULL)
-- Hasil yang diharapkan: 36 nota Oktober, nota tanpa anggota bernama "Umum"
SELECT p.no_nota_penjualan, p.tgl_penjualan, pt.nama_petugas AS kasir,
       IFNULL(a.nama_anggota, 'Umum') AS anggota
FROM penjualan p
JOIN petugas pt     ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota  = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan;

-- E.2 | Bukti AB-04: harga di nota tidak ikut berubah saat harga pulpen naik
-- Hasil yang diharapkan: sebelum 15 Oktober harga di nota 4000, sesudahnya 4500,
-- sedangkan harga_jual_barang sekarang 4500 untuk semua baris
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       d.harga_satuan_detail_penjualan AS harga_di_nota,
       b.harga_jual_barang             AS harga_sekarang,
       IF(p.tgl_penjualan < '2026-10-15', 'sebelum naik', 'sesudah naik') AS periode
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang    b ON b.id_barang    = d.id_barang
WHERE b.kode_barang = 'ATK-001'
ORDER BY p.tgl_penjualan;
