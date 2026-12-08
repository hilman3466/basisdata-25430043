-- P09 Laporan Ringkasan Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
USE tokodaring_043;

-- semua laporan dijalankan dengan mode ketat pengelompokan
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- L01 | KI-03 | Barang apa yang paling laris (terjual minimal 30 buah)?   [HAVING]
-- Hasil yang diharapkan: 6 barang, paling atas Indomie Goreng 54 bungkus
SELECT b.kode_barang, b.nama_barang,
       SUM(d.qty) AS total_qty,
       SUM(d.qty * d.harga_satuan) AS omzet
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty) >= 30
ORDER BY total_qty DESC;

-- L02 | KI-03 | Berapa omzet setiap kategori barang, dan totalnya?   [WITH ROLLUP]
-- Hasil yang diharapkan: 5 kategori, Sembako paling besar (Rp4.194.500),
-- baris NULL = total Oktober Rp6.650.100 dari 80 nota
SELECT b.kategori,
       COUNT(DISTINCT d.id_penjualan) AS nota,
       SUM(d.qty) AS qty,
       SUM(d.qty * d.harga_satuan) AS omzet
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.kategori WITH ROLLUP;

-- L03 | KI-01 | Ada berapa pesanan di setiap status?
-- Hasil yang diharapkan: 6 status, terbanyak "diambil" (9 pesanan)
SELECT status_pesanan,
       COUNT(*) AS jumlah,
       MIN(tanggal_pesanan) AS terlama,
       MAX(tanggal_pesanan) AS terbaru
FROM pesanan
GROUP BY status_pesanan
ORDER BY jumlah DESC;

-- L04 | KI-06 | Berapa jumlah dan nilai tagihan pemasok di setiap status pembayaran?
-- Hasil yang diharapkan: 3 status; belum dibayar 2 tagihan (Rp957.600)
SELECT status_pembayaran,
       COUNT(*) AS tagihan,
       SUM(jumlah_tagihan) AS total,
       MIN(jatuh_tempo) AS jatuh_tempo_terdekat
FROM tagihan_pemasok
GROUP BY status_pembayaran;

-- L05 | KI-04 | Kategori mana yang paling banyak barang stoknya menipis?
-- Hasil yang diharapkan: 5 kategori; Jajanan dan Minuman masing-masing 1 barang menipis
SELECT kategori,
       COUNT(*) AS jenis_barang,
       SUM(stok) AS total_stok,
       SUM(stok < stok_minimum) AS menipis
FROM barang
GROUP BY kategori
ORDER BY menipis DESC, total_stok;
