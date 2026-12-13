-- P13 Role dan Akun - Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai root. Password asli TIDAK ditulis di berkas ini.

-- Petugas Toko
CREATE ROLE IF NOT EXISTS r_petugas_043;
GRANT SELECT         ON tokodaring_043.v_petugas_barang       TO r_petugas_043;
GRANT SELECT, UPDATE ON tokodaring_043.v_petugas_stok_menipis TO r_petugas_043;
CREATE USER IF NOT EXISTS 'petugas_043'@'localhost' IDENTIFIED BY '<password_petugas>';
GRANT r_petugas_043 TO 'petugas_043'@'localhost';
SET DEFAULT ROLE r_petugas_043 FOR 'petugas_043'@'localhost';

-- Admin Pesanan
CREATE ROLE IF NOT EXISTS r_admin_043;
GRANT SELECT ON tokodaring_043.v_admin_pesanan TO r_admin_043;
CREATE USER IF NOT EXISTS 'admin_043'@'localhost' IDENTIFIED BY '<password_admin>';
GRANT r_admin_043 TO 'admin_043'@'localhost';
SET DEFAULT ROLE r_admin_043 FOR 'admin_043'@'localhost';

-- Pengelola Toko
CREATE ROLE IF NOT EXISTS r_pengelola_043;
GRANT SELECT ON tokodaring_043.v_pengelola_omzet_harian TO r_pengelola_043;
GRANT SELECT ON tokodaring_043.v_pengelola_tagihan      TO r_pengelola_043;
GRANT SELECT ON tokodaring_043.v_petugas_stok_menipis   TO r_pengelola_043;
CREATE USER IF NOT EXISTS 'pengelola_043'@'localhost' IDENTIFIED BY '<password_pengelola>';
GRANT r_pengelola_043 TO 'pengelola_043'@'localhost';
SET DEFAULT ROLE r_pengelola_043 FOR 'pengelola_043'@'localhost';
