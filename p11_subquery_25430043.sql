-- P11 Subquery dan Operasi Himpunan - Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
USE tokodaring_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- S01 | KI-07 | Barang apa saja yang harganya di atas rata-rata harga semua barang?   [subquery skalar]
SELECT kode_barang, nama_barang, kategori, harga_jual
FROM barang
WHERE harga_jual > (SELECT AVG(harga_jual) FROM barang)
ORDER BY harga_jual DESC;

-- S02 | KI-01 | Petugas mana yang belum pernah menyiapkan pesanan?   [NOT EXISTS]
SELECT pt.nama_petugas, pt.peran_petugas
FROM petugas pt
WHERE NOT EXISTS (SELECT 1 FROM pesanan ps WHERE ps.id_petugas_penyiap = pt.id_petugas);

-- S02a | Uji jebakan NOT IN untuk kebutuhan yang sama
-- pesanan ORD-26014 (status baru) belum punya penyiap, jadi id_petugas_penyiap bernilai NULL
-- Hasil: 0 baris, padahal ada petugas yang belum pernah menyiapkan pesanan
SELECT pt.nama_petugas, pt.peran_petugas
FROM petugas pt
WHERE pt.id_petugas NOT IN (SELECT id_petugas_penyiap FROM pesanan);

-- S02b | Perbaikan NOT IN: buang NULL dari daftar subquery
SELECT pt.nama_petugas, pt.peran_petugas
FROM petugas pt
WHERE pt.id_petugas NOT IN (SELECT id_petugas_penyiap FROM pesanan
                            WHERE id_petugas_penyiap IS NOT NULL);

-- S03 | KI-03 | Berapa rata-rata total belanja per nota untuk setiap metode pembayaran?   [tabel turunan]
SELECT t.metode_pembayaran, COUNT(*) AS nota, ROUND(AVG(t.total), 0) AS rata_per_nota
FROM (SELECT p.id_penjualan, p.metode_pembayaran,
             SUM(d.qty * d.harga_satuan) AS total
      FROM penjualan p
      JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
      GROUP BY p.id_penjualan, p.metode_pembayaran) AS t
GROUP BY t.metode_pembayaran
ORDER BY rata_per_nota DESC;

-- S04 | KI-08 | Barang program hadiah mana yang sudah pernah terjual di toko?   [INTERSECT]
SELECT b.kode_barang, b.nama_barang
FROM barang b JOIN program_hadiah_barang hb ON hb.id_barang = b.id_barang
INTERSECT
SELECT b.kode_barang, b.nama_barang
FROM barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang;

-- S05 | KI-01 | Barang apa yang belum pernah dipesan pelanggan lewat WA/aplikasi?   [EXCEPT]
SELECT b.kode_barang, b.nama_barang FROM barang b
EXCEPT
SELECT b.kode_barang, b.nama_barang
FROM barang b JOIN detail_pesanan dp ON dp.id_barang = b.id_barang;

-- S06 | Perbandingan subquery dan JOIN untuk kebutuhan yang sama:
-- KI-01 | pelanggan yang belum pernah memesan (versi JOIN ada di P10 J04)
SELECT pl.nama_pelanggan, pl.no_whatsapp
FROM pelanggan pl
WHERE NOT EXISTS (SELECT 1 FROM pesanan ps WHERE ps.id_pelanggan = pl.id_pelanggan);
