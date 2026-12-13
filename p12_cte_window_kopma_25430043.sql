-- P12 CTE dan Window Function - Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Data: kopma_data_lanjutan_25430043.sql revisi 2
USE kopma_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ===== D.1 CTE dan peringkat per kategori =====
-- Hasil yang diharapkan: peringkat 1 ATK = Buku Tulis 58, makanan = Keripik Singkong,
-- minuman = Kopi Susu Kaleng
WITH omzet_barang AS (
  SELECT b.kategori_barang, b.nama_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM detail_penjualan d JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori_barang, b.nama_barang)
SELECT kategori_barang, nama_barang, omzet,
       RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
FROM omzet_barang
ORDER BY kategori_barang, peringkat;

-- Titik Analisis 1: versi galat (sengaja dijadikan komentar), peringkat belum dikenal di WHERE
-- ... FROM omzet_barang WHERE peringkat = 1;   -> ERROR 1054 Unknown column 'peringkat'
-- Versi benar: peringkat dihitung di CTE kedua, lalu disaring di kueri luar
-- Hasil yang diharapkan: 3 baris (satu barang teratas per kategori)
WITH omzet_barang AS (
  SELECT b.kategori_barang, b.nama_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM detail_penjualan d JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori_barang, b.nama_barang),
peringkat_barang AS (
  SELECT kategori_barang, nama_barang, omzet,
         RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
  FROM omzet_barang)
SELECT kategori_barang, nama_barang, omzet
FROM peringkat_barang
WHERE peringkat = 1;

-- ===== D.2 CTE rekursif: hari tanpa penjualan 1-14 Oktober =====
WITH RECURSIVE kalender AS (
  SELECT DATE('2026-10-01') AS tgl_kalender
  UNION ALL
  SELECT tgl_kalender + INTERVAL 1 DAY FROM kalender WHERE tgl_kalender < '2026-10-14')
SELECT k.tgl_kalender, COUNT(p.id_penjualan) AS nota
FROM kalender k
LEFT JOIN penjualan p ON DATE(p.tgl_penjualan) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING nota = 0;

-- Titik Analisis 2: membedakan "tutup" (Minggu) dari "buka tetapi tidak ada penjualan"
-- DAYOFWEEK() = 1 artinya hari Minggu
WITH RECURSIVE kalender AS (
  SELECT DATE('2026-10-01') AS tgl_kalender
  UNION ALL
  SELECT tgl_kalender + INTERVAL 1 DAY FROM kalender WHERE tgl_kalender < '2026-10-14')
SELECT k.tgl_kalender, COUNT(p.id_penjualan) AS nota,
       IF(DAYOFWEEK(k.tgl_kalender) = 1, 'tutup (Minggu)', 'buka, tidak ada penjualan') AS keterangan
FROM kalender k
LEFT JOIN penjualan p ON DATE(p.tgl_penjualan) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING nota = 0;

-- ===== D.3 Total berjalan dan perubahan harian =====
-- Hasil yang diharapkan: empat hari penjualan dengan kumulatif akhir Rp64.000
WITH harian AS (
  SELECT DATE(p.tgl_penjualan) AS tanggal,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-10-11'
  GROUP BY DATE(p.tgl_penjualan))
SELECT tanggal, omzet,
       SUM(omzet) OVER (ORDER BY tanggal) AS kumulatif,
       omzet - LAG(omzet) OVER (ORDER BY tanggal) AS selisih
FROM harian;

-- ===== E. Latihan dan Modifikasi =====
-- E.1 Satu nota dengan belanja terbesar untuk setiap anggota (ROW_NUMBER)
-- Hasil yang diharapkan: 10 baris, satu untuk setiap anggota yang pernah berbelanja
WITH total_nota AS (
  SELECT a.no_anggota, a.nama_anggota, p.no_nota_penjualan,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
  FROM anggota a
  JOIN penjualan p ON p.id_anggota = a.id_anggota
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota, p.id_penjualan, p.no_nota_penjualan),
urutan_nota AS (
  SELECT no_anggota, nama_anggota, no_nota_penjualan, total,
         ROW_NUMBER() OVER (PARTITION BY no_anggota ORDER BY total DESC, no_nota_penjualan) AS urutan
  FROM total_nota)
SELECT no_anggota, nama_anggota, no_nota_penjualan, total
FROM urutan_nota
WHERE urutan = 1
ORDER BY no_anggota;

-- E.2 Pangsa omzet setiap kategori terhadap total bulanan (persen)
-- Hasil yang diharapkan: 6 baris, persen setiap bulan berjumlah 100
WITH omzet_kategori AS (
  SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan, b.kategori_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang)
SELECT bulan, kategori_barang, omzet,
       SUM(omzet) OVER (PARTITION BY bulan) AS total_bulan,
       ROUND(100 * omzet / SUM(omzet) OVER (PARTITION BY bulan), 1) AS persen
FROM omzet_kategori
ORDER BY bulan, persen DESC;
