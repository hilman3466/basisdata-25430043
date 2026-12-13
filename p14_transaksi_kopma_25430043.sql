-- P14 Transaksi dan Integritas Data - Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai mhs_043 di XAMPP Shell (CLI), basis data kopma_043
-- Data awal: kopma_data_lanjutan revisi 2 (Roti Cokelat MKN-001 stok 6)
-- P = 8, batas item per nota = P + 2 = 10
-- Keputusan COMMIT/ROLLBACK diambil setelah melihat hasil pemeriksaan
-- (ROW_COUNT() / jumlah barang / @@in_transaction) yang tampil di layar.
-- Skrip dijalankan sekali; nomor nota PJ-2611-09xx dan faktur TG-2611-167 bersifat unik.
USE kopma_043;

-- =====================================================================
-- D.1a Penjualan 10 Roti Cokelat (stok hanya 6) -> ROLLBACK
-- =====================================================================
SELECT kode_barang, nama_barang, stok_barang FROM barang WHERE kode_barang = 'MKN-001';

START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0900', '2026-11-02 09:00:00', 3, 1, 50000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 10, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
SELECT COUNT(*) AS jumlah_barang FROM detail_penjualan WHERE id_penjualan = @id;
UPDATE barang SET stok_barang = stok_barang - 10
WHERE kode_barang = 'MKN-001' AND stok_barang >= 10;
SELECT ROW_COUNT() AS baris_stok_berubah;   -- 0 = stok tidak cukup
ROLLBACK;

SELECT COUNT(*) AS nota_0900 FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0900';  -- 0
SELECT stok_barang FROM barang WHERE kode_barang = 'MKN-001';                          -- tetap 6

-- =====================================================================
-- D.1b Penjualan 2 Roti Cokelat -> COMMIT
-- =====================================================================
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0900', '2026-11-02 09:00:00', 3, 1, 10000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 2, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
SELECT COUNT(*) AS jumlah_barang FROM detail_penjualan WHERE id_penjualan = @id;
UPDATE barang SET stok_barang = stok_barang - 2
WHERE kode_barang = 'MKN-001' AND stok_barang >= 2;
SELECT ROW_COUNT() AS baris_stok_berubah;   -- 1 = stok cukup
COMMIT;

SELECT no_nota_penjualan, tgl_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0900';
SELECT stok_barang FROM barang WHERE kode_barang = 'MKN-001';                          -- 4

-- =====================================================================
-- D.2 Galat constraint tidak menutup transaksi
-- =====================================================================
START TRANSACTION;
UPDATE barang SET stok_barang = stok_barang - 10 WHERE kode_barang = 'MKN-001';  -- ERROR 4025
SELECT @@in_transaction;                                                          -- 1
ROLLBACK;
SELECT @@in_transaction;                                                          -- 0

-- =====================================================================
-- D.3 Simulasi listrik padam (dua jendela Shell, keduanya sebagai mhs_043)
-- =====================================================================
-- Jendela 1:
--   USE kopma_043;
--   START TRANSACTION;
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0901', '2026-11-02 10:00:00', 3, 2, 6500);
--   INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
--   SELECT LAST_INSERT_ID(), id_barang, 1, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-002';
--   SELECT no_nota_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0901';  -- terlihat di jendela 1
--   SELECT @@in_transaction;                                                          -- 1
--   (tutup jendela dengan tombol X, tanpa COMMIT)
-- Jendela 2:
--   USE kopma_043;
--   SELECT COUNT(*) AS nota_0901 FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0901';  -- 0

-- =====================================================================
-- D.4a Commit implisit oleh DDL
-- =====================================================================
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0902', '2026-11-02 11:00:00', 3, NULL, 0);
CREATE TABLE uji_commit (x INT);   -- commit implisit
ROLLBACK;
SELECT no_nota_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';  -- tetap ada
-- bersihkan
DELETE FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';
DROP TABLE uji_commit;
SELECT COUNT(*) AS nota_0902 FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';  -- 0

-- =====================================================================
-- D.4b SAVEPOINT: stok Pulpen Gel 0.5 hanya bertambah 1
-- =====================================================================
SELECT stok_barang AS stok_awal FROM barang WHERE kode_barang = 'ATK-001';          -- 96
START TRANSACTION;
UPDATE barang SET stok_barang = stok_barang + 1 WHERE kode_barang = 'ATK-001';
SAVEPOINT setelah_tambah_1;
UPDATE barang SET stok_barang = stok_barang + 100 WHERE kode_barang = 'ATK-001';
SELECT stok_barang AS stok_sementara FROM barang WHERE kode_barang = 'ATK-001';     -- 197
ROLLBACK TO SAVEPOINT setelah_tambah_1;
COMMIT;
SELECT stok_barang AS stok_akhir FROM barang WHERE kode_barang = 'ATK-001';         -- 97

-- =====================================================================
-- E.1 Penerimaan barang dari pemasok
-- =====================================================================
-- Persiapan: pesanan pembelian baru berstatus 'dipesan' (PB-03, Roti Cokelat di bawah minimum)
START TRANSACTION;
INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, id_pemasok, status_pembelian)
VALUES ('TG-2611-167', '2026-11-03', 2, 'dipesan');
SET @beli := LAST_INSERT_ID();
INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian)
SELECT @beli, id_barang, 30, 3800 FROM barang WHERE kode_barang = 'MKN-001'
UNION ALL
SELECT @beli, id_barang, 24, 4300 FROM barang WHERE kode_barang = 'MNM-002';
COMMIT;

-- E.1a Barang datang: status dipesan -> diterima, stok semua barangnya ditambah -> COMMIT
SELECT kode_barang, stok_barang FROM barang WHERE kode_barang IN ('MKN-001', 'MNM-002');  -- 4, 30
START TRANSACTION;
UPDATE pembelian SET status_pembelian = 'diterima'
WHERE no_faktur_pembelian = 'TG-2611-167' AND id_pemasok = 2 AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS status_berubah;        -- 1 = statusnya memang 'dipesan'
UPDATE barang b
JOIN detail_pembelian d ON d.id_barang = b.id_barang
JOIN pembelian p ON p.id_pembelian = d.id_pembelian
SET b.stok_barang = b.stok_barang + d.qty_detail_pembelian
WHERE p.no_faktur_pembelian = 'TG-2611-167' AND p.id_pemasok = 2;
SELECT ROW_COUNT() AS barang_bertambah;      -- 2
COMMIT;
SELECT kode_barang, stok_barang FROM barang WHERE kode_barang IN ('MKN-001', 'MNM-002');  -- 34, 54

-- E.1b Faktur yang sama diterima lagi (status sudah 'diterima') -> ROLLBACK
START TRANSACTION;
UPDATE pembelian SET status_pembelian = 'diterima'
WHERE no_faktur_pembelian = 'TG-2611-167' AND id_pemasok = 2 AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS status_berubah;        -- 0 = bukan 'dipesan', batalkan
ROLLBACK;
SELECT kode_barang, stok_barang FROM barang WHERE kode_barang IN ('MKN-001', 'MNM-002');  -- tetap 34, 54

-- =====================================================================
-- E.2 Batas item per nota P + 2 = 10 baris detail
-- =====================================================================
-- E.2a Nota tiga barang -> COMMIT
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0903', '2026-11-03 10:15:00', 3, 2, 30000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, IF(kode_barang = 'MNM-002', 1, 2), harga_jual_barang
FROM barang WHERE kode_barang IN ('ATK-002', 'ATK-001', 'MNM-002');
UPDATE barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
SET b.stok_barang = b.stok_barang - d.qty_detail_penjualan
WHERE d.id_penjualan = @id AND b.stok_barang >= d.qty_detail_penjualan;
SET @stok_berubah := ROW_COUNT();
SELECT COUNT(*) AS jumlah_baris, 10 AS batas_p_plus_2, @stok_berubah AS baris_stok_berubah,
       SUM(qty_detail_penjualan * harga_satuan_detail_penjualan) AS total
FROM detail_penjualan WHERE id_penjualan = @id;   -- 3 <= 10 dan stok 3 baris -> COMMIT
COMMIT;

-- E.2b Nota sebelas barang -> ROLLBACK
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0904', '2026-11-03 10:30:00', 3, 5, 70000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 1, harga_jual_barang FROM barang WHERE kode_barang <> 'MKN-004';
UPDATE barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
SET b.stok_barang = b.stok_barang - d.qty_detail_penjualan
WHERE d.id_penjualan = @id AND b.stok_barang >= d.qty_detail_penjualan;
SET @stok_berubah := ROW_COUNT();
SELECT COUNT(*) AS jumlah_baris, 10 AS batas_p_plus_2, @stok_berubah AS baris_stok_berubah
FROM detail_penjualan WHERE id_penjualan = @id;   -- 11 > 10 -> ROLLBACK
ROLLBACK;
SELECT no_nota_penjualan FROM penjualan WHERE no_nota_penjualan IN ('PJ-2611-0903', 'PJ-2611-0904');  -- hanya 0903
