-- P13 Role dan Akun - Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai root. Password asli TIDAK ditulis di berkas ini.

-- ===== D.2 Role dan akun kasir =====
CREATE ROLE IF NOT EXISTS r_kasir_043;
GRANT SELECT ON kopma_043.v_kasir_anggota TO r_kasir_043;
GRANT SELECT ON kopma_043.v_kasir_barang  TO r_kasir_043;
CREATE USER IF NOT EXISTS 'kasir_043'@'localhost' IDENTIFIED BY '<password_kasir>';
GRANT r_kasir_043 TO 'kasir_043'@'localhost';
SET DEFAULT ROLE r_kasir_043 FOR 'kasir_043'@'localhost';

-- ===== E.1 Role dan akun ketua =====
CREATE ROLE IF NOT EXISTS r_ketua_043;
GRANT SELECT ON kopma_043.v_omzet_harian   TO r_ketua_043;
GRANT SELECT ON kopma_043.v_barang_menipis TO r_ketua_043;
CREATE USER IF NOT EXISTS 'ketua_043'@'localhost' IDENTIFIED BY '<password_ketua>';
GRANT r_ketua_043 TO 'ketua_043'@'localhost';
SET DEFAULT ROLE r_ketua_043 FOR 'ketua_043'@'localhost';

-- ===== E.2 Kasir berhenti bekerja: cabut role dan kunci akun =====
REVOKE r_kasir_043 FROM 'kasir_043'@'localhost';
ALTER USER 'kasir_043'@'localhost' ACCOUNT LOCK;
