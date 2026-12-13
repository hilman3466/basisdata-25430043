-- P11 Subquery dan Operasi Himpunan - Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Data: kopma_data_lanjutan_25430043.sql revisi 2
USE kopma_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ===== D.1 Subquery skalar =====
-- Barang yang harganya di atas rata-rata semua barang
-- Hasil yang diharapkan: enam barang, dipimpin Kopi Susu Kaleng
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC;

-- ===== D.2 NOT IN dibandingkan NOT EXISTS =====
-- Cara 1: NOT IN (hasil: 0 baris, karena penjualan.id_anggota berisi NULL untuk pembeli umum)
SELECT no_anggota, nama_anggota FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- Cara 2: NOT EXISTS (hasil: A-0459 dan A-0466)
SELECT a.no_anggota, a.nama_anggota, a.status_anggota FROM anggota a
WHERE NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota);

-- Titik Analisis 1: Cara 1 diperbaiki tanpa mengganti NOT IN
-- Hasil yang diharapkan: A-0459 dan A-0466, sama dengan Cara 2
SELECT no_anggota, nama_anggota FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan WHERE id_anggota IS NOT NULL);

-- ===== D.3 Tabel turunan =====
-- Rata-rata total per nota. Hasil yang diharapkan: 15980 (Rp1.198.500 / 75 nota)
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (SELECT d.id_penjualan,
             SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
      FROM detail_penjualan d
      GROUP BY d.id_penjualan) AS t;

-- Titik Analisis 2: AVG langsung pada tabel detail
-- Hasil yang diharapkan: 8209, yaitu rata-rata per BARIS detail (Rp1.198.500 / 146 baris)
SELECT ROUND(AVG(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan), 0) AS rata_baris_detail
FROM detail_penjualan d;

-- ===== D.4 Operasi himpunan =====
-- Barang yang pernah dibeli dari pemasok DAN pernah terjual. Hasil: id_barang 1 sampai 11
SELECT id_barang FROM detail_pembelian
INTERSECT
SELECT id_barang FROM detail_penjualan;

-- Barang yang dibeli tetapi belum pernah terjual. Hasil yang diharapkan: id_barang 12 (Wafer Cokelat)
SELECT id_barang FROM detail_pembelian
EXCEPT
SELECT id_barang FROM detail_penjualan;

-- ===== E. Latihan dan Modifikasi =====
-- E.1 Kueri INTERSECT ditulis ulang dengan IN dan EXISTS. Hasil: id_barang 1 sampai 11 (sama)
SELECT DISTINCT id_barang FROM detail_pembelian
WHERE id_barang IN (SELECT id_barang FROM detail_penjualan)
ORDER BY id_barang;

SELECT DISTINCT db.id_barang FROM detail_pembelian db
WHERE EXISTS (SELECT 1 FROM detail_penjualan dj WHERE dj.id_barang = db.id_barang)
ORDER BY db.id_barang;

-- E.2 Daftar kontak gabungan anggota dan pemasok, urut nama
-- Hasil yang diharapkan: 14 baris (12 anggota + 2 pemasok)
SELECT nama_anggota AS nama, no_hp_anggota AS kontak, 'anggota' AS jenis FROM anggota
UNION ALL
SELECT nama_pemasok, telepon_pemasok, 'pemasok' FROM pemasok
ORDER BY nama;
