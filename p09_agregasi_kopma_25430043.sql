-- P09 Agregasi Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Data: kopma_data_lanjutan_25430043.sql (75 nota, September-Oktober 2026)
USE kopma_043;

-- mode ketat pengelompokan, wajib sejak Modul 9
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ===== D.1 Cek data =====
-- Hasil yang diharapkan: 75 nota, 2 September sampai 31 Oktober 2026
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- ===== D.2 Total satu nota =====
-- KI-01 | Berapa total belanja nota PJ-2609-0001?
-- Hasil yang diharapkan: 1 baris, total Rp15.500
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- Titik Analisis 1: no_nota_penjualan dihapus dari GROUP BY -> ERROR 1055
-- (sengaja dijadikan komentar)
-- SELECT p.no_nota_penjualan,
--        SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
-- FROM penjualan p
-- JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
-- WHERE p.no_nota_penjualan = 'PJ-2609-0001'
-- GROUP BY p.id_penjualan;

-- ===== D.3 Omzet harian dan bulanan =====
-- KI-01 | Berapa nota dan omzet setiap hari di minggu pertama September?
-- Hasil yang diharapkan: 5 hari kerja + baris total (NULL) 9 nota, Rp122.000
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- KI-01 | Berapa nota dan omzet setiap bulan?
-- Hasil yang diharapkan: September 39 nota (Rp691.000), Oktober 36 nota (Rp507.500)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m');

-- Titik Analisis 2: COUNT(*) vs COUNT(DISTINCT) untuk September
-- Hasil yang diharapkan: 79 baris detail, tetapi hanya 39 nota
SELECT COUNT(*) AS baris_detail,
       COUNT(DISTINCT p.id_penjualan) AS nota
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01';

-- ===== D.4 Menyaring kelompok dengan HAVING =====
-- KI-01 | Kasir mana yang melayani lebih dari 20 nota?
-- Hasil yang diharapkan: K01 Dimas (30) dan K02 Sari (26)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- KI-03 | Barang apa yang total terjualnya kurang dari 10?
-- Hasil yang diharapkan: Spidol Papan Tulis (3) dan Map Plastik Kancing (3)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS total_qty
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10;

-- Titik Analisis 3: rata-rata belanja per nota untuk anggota saja
-- Syarat "anggota saja" ditulis di WHERE karena menyaring baris sebelum dikelompokkan
-- Hasil yang diharapkan: 52 nota anggota, omzet Rp817.500, rata-rata Rp15.721
SELECT COUNT(DISTINCT p.id_penjualan) AS nota_anggota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             / COUNT(DISTINCT p.id_penjualan), 0) AS rata_per_nota
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.id_anggota IS NOT NULL;

-- ===== E. Latihan dan Modifikasi =====
-- E.1 | KI-01 | Total nota setelah diskon 5% anggota aktif (AB-02), dibanding uang bayar
-- Hasil yang diharapkan: 20 nota dengan kembalian di atas Rp4.000
SELECT p.no_nota_penjualan,
       IFNULL(a.status_anggota, 'umum') AS pembeli,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             * IF(a.status_anggota = 'aktif', 0.95, 1), 0) AS total_bayar,
       p.bayar_penjualan,
       p.bayar_penjualan - ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             * IF(a.status_anggota = 'aktif', 0.95, 1), 0) AS kembalian
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
GROUP BY p.id_penjualan, p.no_nota_penjualan, a.status_anggota, p.bayar_penjualan
HAVING kembalian > 4000
ORDER BY kembalian DESC;

-- E.2 | KI-01 | Omzet per kategori per bulan dengan subtotal
-- Hasil yang diharapkan: 3 kategori x 2 bulan, subtotal per bulan (kategori NULL),
-- dan total keseluruhan Rp1.198.500 (bulan dan kategori NULL)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       b.kategori_barang AS kategori,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang WITH ROLLUP;
