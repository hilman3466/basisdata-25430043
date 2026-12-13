-- P14 Transaksi Bisnis Utama - Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai dev_043 di XAMPP Shell (CLI), basis data tokodaring_043
-- P = 8, batas item per transaksi = P + 2 = 10 (total qty dalam satu nota)
-- Skrip dijalankan sekali setelah p05_ddl + p06_data; nomor nota NT-2611001 s.d. NT-2611003 unik.
--
-- Transaksi utama: penjualan langsung di kasir (PB-03, PB-13, PB-14)
--   Langkah 1  START TRANSACTION                         batas awal: sebelum nota dicatat
--   Langkah 2  INSERT penjualan (nota)                   AB-17 riwayat transaksi tersimpan
--   Langkah 3  INSERT detail_penjualan, harga dari barang AB-10 harga saat transaksi
--   Langkah 4  UPDATE stok dengan syarat stok >= qty     AB-04 stok tidak boleh negatif
--   Langkah 5  Pemeriksaan: minimal 1 barang, total item <= 10, semua stok berubah
--              (utang desain UJ-P12: batas P + 2 = 10 item per nota)
--   Langkah 6  COMMIT jika semua lolos, ROLLBACK jika ada yang gagal   batas akhir
USE tokodaring_043;

-- =====================================================================
-- Skenario 1: NT-2611001, 3 barang total 6 item -> COMMIT
-- =====================================================================
SELECT kode_barang, nama_barang, stok FROM barang
WHERE kode_barang IN ('MIE-001', 'MNM-001', 'SMB-003');

START TRANSACTION;
INSERT INTO penjualan (no_nota, tanggal_penjualan, id_petugas, metode_pembayaran)
VALUES ('NT-2611001', '2026-11-02 08:15:00', 2, 'tunai');
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty, harga_satuan)
SELECT @id, b.id_barang, x.qty, b.harga_jual
FROM barang b
JOIN (SELECT 'MIE-001' AS kode, 3 AS qty
      UNION ALL SELECT 'MNM-001', 2
      UNION ALL SELECT 'SMB-003', 1) x ON x.kode = b.kode_barang;
UPDATE barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
SET b.stok = b.stok - d.qty
WHERE d.id_penjualan = @id AND b.stok >= d.qty;
SET @stok_berubah := ROW_COUNT();
SELECT COUNT(*) AS jumlah_barang, SUM(d.qty) AS total_item, 10 AS batas_item,
       @stok_berubah AS stok_berubah, SUM(d.qty * d.harga_satuan) AS total_bayar,
       CASE WHEN COUNT(*) >= 1 AND SUM(d.qty) <= 10 AND @stok_berubah = COUNT(*)
            THEN 'COMMIT' ELSE 'ROLLBACK' END AS keputusan
FROM detail_penjualan d WHERE d.id_penjualan = @id;
COMMIT;

SELECT p.no_nota, b.nama_barang, d.qty, d.harga_satuan, b.stok AS stok_sekarang
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
WHERE p.no_nota = 'NT-2611001';

-- =====================================================================
-- Skenario 2: NT-2611002, 3 barang qty 5 = 15 item > 10 -> ROLLBACK
-- (mengulang UJ-P12 yang dulu GAGAL karena CHECK hanya per baris)
-- =====================================================================
START TRANSACTION;
INSERT INTO penjualan (no_nota, tanggal_penjualan, id_petugas, metode_pembayaran)
VALUES ('NT-2611002', '2026-11-02 09:40:00', 2, 'QRIS');
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty, harga_satuan)
SELECT @id, id_barang, 5, harga_jual FROM barang
WHERE kode_barang IN ('MIE-001', 'MIE-002', 'MNM-003');
UPDATE barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
SET b.stok = b.stok - d.qty
WHERE d.id_penjualan = @id AND b.stok >= d.qty;
SET @stok_berubah := ROW_COUNT();
SELECT COUNT(*) AS jumlah_barang, SUM(d.qty) AS total_item, 10 AS batas_item,
       @stok_berubah AS stok_berubah,
       CASE WHEN COUNT(*) >= 1 AND SUM(d.qty) <= 10 AND @stok_berubah = COUNT(*)
            THEN 'COMMIT' ELSE 'ROLLBACK' END AS keputusan
FROM detail_penjualan d WHERE d.id_penjualan = @id;
ROLLBACK;

SELECT COUNT(*) AS nota_2611002 FROM penjualan WHERE no_nota = 'NT-2611002';   -- 0
SELECT kode_barang, stok FROM barang WHERE kode_barang IN ('MIE-001', 'MIE-002', 'MNM-003');

-- =====================================================================
-- Skenario 3: NT-2611003, Aqua 600 ml qty 6 padahal stok 4 -> ROLLBACK
-- =====================================================================
START TRANSACTION;
INSERT INTO penjualan (no_nota, tanggal_penjualan, id_petugas, metode_pembayaran)
VALUES ('NT-2611003', '2026-11-02 10:05:00', 3, 'tunai');
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty, harga_satuan)
SELECT @id, b.id_barang, x.qty, b.harga_jual
FROM barang b
JOIN (SELECT 'MNM-002' AS kode, 6 AS qty
      UNION ALL SELECT 'JJN-003', 1) x ON x.kode = b.kode_barang;
UPDATE barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
SET b.stok = b.stok - d.qty
WHERE d.id_penjualan = @id AND b.stok >= d.qty;
SET @stok_berubah := ROW_COUNT();
SELECT COUNT(*) AS jumlah_barang, SUM(d.qty) AS total_item, 10 AS batas_item,
       @stok_berubah AS stok_berubah,
       CASE WHEN COUNT(*) >= 1 AND SUM(d.qty) <= 10 AND @stok_berubah = COUNT(*)
            THEN 'COMMIT' ELSE 'ROLLBACK' END AS keputusan
FROM detail_penjualan d WHERE d.id_penjualan = @id;
ROLLBACK;

SELECT COUNT(*) AS nota_2611003 FROM penjualan WHERE no_nota = 'NT-2611003';   -- 0
SELECT kode_barang, nama_barang, stok FROM barang WHERE kode_barang IN ('MNM-002', 'JJN-003');  -- 4, 36
