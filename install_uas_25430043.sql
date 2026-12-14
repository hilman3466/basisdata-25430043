-- =====================================================================
-- install_uas_25430043.sql
-- Pertemuan 16: UAS Proyek Final - instalasi bersih Toko Sempurna Hemat
-- Nama : Hilman Ahmad Rosyad | NIM : 25430043 | Kelas B
-- Jalankan dari folder repositori lewat Shell XAMPP:
--   cd <folder repositori>
--   mysql -u root -p
--   SOURCE install_uas_25430043.sql;
-- Urutan: DDL (P05) -> data (P06) -> view per peran (P13) -> kualitas data (P15)
-- p13_role_25430043.sql dijalankan terpisah sebagai root, setelah placeholder
-- <password_...> diganti password asli (password tidak disimpan di repositori).
-- =====================================================================

DROP DATABASE IF EXISTS tokodaring_043;
CREATE DATABASE tokodaring_043
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

SOURCE p05_ddl_25430043.sql;
SOURCE p06_data_25430043.sql;
SOURCE p13_view_25430043.sql;
SOURCE p15_kualitas_25430043.sql;

-- =====================================================================
-- Pemeriksaan hasil instalasi
-- =====================================================================
USE tokodaring_043;
SELECT
  (SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = 'tokodaring_043' AND TABLE_TYPE = 'BASE TABLE')          AS tabel,
  (SELECT COUNT(*) FROM information_schema.VIEWS
    WHERE TABLE_SCHEMA = 'tokodaring_043')                                         AS view_peran,
  (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = 'tokodaring_043' AND CONSTRAINT_TYPE = 'FOREIGN KEY')     AS foreign_key,
  (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = 'tokodaring_043' AND CONSTRAINT_TYPE = 'CHECK')           AS check_constraint,
  (SELECT COUNT(*) FROM barang)            AS barang,
  (SELECT COUNT(*) FROM penjualan)         AS nota_penjualan,
  (SELECT COUNT(*) FROM detail_penjualan)  AS detail_penjualan,
  (SELECT COUNT(*) FROM pesanan)           AS pesanan,
  (SELECT COUNT(*) FROM pelanggan)         AS pelanggan,
  (SELECT COUNT(*) FROM tagihan_pemasok)   AS tagihan;
