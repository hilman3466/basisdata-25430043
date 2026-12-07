-- =====================================================================
-- install_uts_25430043.sql
-- Pertemuan 8: UTS Proyek Tahap 1 - instalasi bersih Toko Sempurna Hemat
-- Nama : Hilman Ahmad Rosyad | NIM : 25430043 | Kelas B
-- Jalankan dari folder repositori lewat Shell XAMPP:
--   cd <folder repositori>
--   mysql -u root -p
--   SOURCE install_uts_25430043.sql;
-- =====================================================================

DROP DATABASE IF EXISTS tokodaring_043;
CREATE DATABASE tokodaring_043
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

SOURCE p05_ddl_25430043.sql;
SOURCE p06_data_25430043.sql;

-- cek hasil instalasi
USE tokodaring_043;
SHOW TABLES;