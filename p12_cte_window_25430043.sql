-- P12 CTE dan Window Function - Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
USE tokodaring_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- W01 | KI-03 | Barang terlaris di setiap kategori (peringkat per kelompok)
-- DENSE_RANK dipakai supaya barang dengan jumlah terjual sama mendapat peringkat sama
-- dan peringkat berikutnya tidak melompat
WITH qty_terjual_per_barang AS (
  SELECT b.kategori, b.nama_barang, SUM(d.qty) AS terjual
  FROM detail_penjualan d JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori, b.nama_barang),
peringkat_dalam_kategori AS (
  SELECT kategori, nama_barang, terjual,
         DENSE_RANK() OVER (PARTITION BY kategori ORDER BY terjual DESC) AS peringkat
  FROM qty_terjual_per_barang)
SELECT kategori, nama_barang, terjual, peringkat
FROM peringkat_dalam_kategori
WHERE peringkat <= 2
ORDER BY kategori, peringkat;

-- W02 | KI-03 | Omzet harian Oktober dan omzet kumulatif (total berjalan)
WITH omzet_harian_oktober AS (
  SELECT DATE(p.tanggal_penjualan) AS tanggal,
         COUNT(DISTINCT p.id_penjualan) AS nota,
         SUM(d.qty * d.harga_satuan) AS omzet
  FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  WHERE p.tanggal_penjualan >= '2026-10-01' AND p.tanggal_penjualan < '2026-11-01'
  GROUP BY DATE(p.tanggal_penjualan))
SELECT tanggal, nota, omzet,
       SUM(omzet) OVER (ORDER BY tanggal) AS omzet_kumulatif
FROM omzet_harian_oktober
ORDER BY tanggal;

-- W03 | KI-03 | Perubahan omzet antarminggu (LAG)
-- minggu dimulai hari Senin (YEARWEEK mode 1)
WITH omzet_per_minggu AS (
  SELECT YEARWEEK(p.tanggal_penjualan, 1) AS minggu,
         MIN(DATE(p.tanggal_penjualan)) AS mulai,
         MAX(DATE(p.tanggal_penjualan)) AS sampai,
         SUM(d.qty * d.harga_satuan) AS omzet
  FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY YEARWEEK(p.tanggal_penjualan, 1))
SELECT mulai, sampai, omzet,
       LAG(omzet) OVER (ORDER BY minggu) AS omzet_minggu_lalu,
       omzet - LAG(omzet) OVER (ORDER BY minggu) AS perubahan
FROM omzet_per_minggu
ORDER BY minggu;

-- W04 | KI-03 | Kalender Oktober lengkap: hari tanpa penjualan ikut tampil (CTE rekursif)
WITH RECURSIVE kalender_oktober AS (
  SELECT DATE('2026-10-01') AS tanggal
  UNION ALL
  SELECT tanggal + INTERVAL 1 DAY FROM kalender_oktober WHERE tanggal < '2026-10-31'),
nota_per_hari AS (
  SELECT DATE(tanggal_penjualan) AS tanggal, COUNT(*) AS nota
  FROM penjualan
  GROUP BY DATE(tanggal_penjualan))
SELECT k.tanggal, DAYNAME(k.tanggal) AS hari, IFNULL(n.nota, 0) AS nota
FROM kalender_oktober k
LEFT JOIN nota_per_hari n ON n.tanggal = k.tanggal
WHERE IFNULL(n.nota, 0) = 0;
