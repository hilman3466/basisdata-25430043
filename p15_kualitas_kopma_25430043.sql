-- P15 Mengelola Kualitas Data - Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai mhs_043 setelah kopma_impor_kotor_25430043.sql dimuat.
-- Aman dijalankan ulang: tabel kerja dibuat ulang, pemindahan memakai NOT EXISTS.
USE kopma_043;
-- Samakan collation sesi dengan tabel (utf8mb4_unicode_ci), supaya kolom hasil
-- CREATE TABLE ... AS bisa dibandingkan dengan tabel utama tanpa ERROR 1267.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- =====================================================================
-- D.1 Profil kualitas awal (6 masalah dari 4 dimensi)
-- =====================================================================
SELECT
  SUM(TRIM(COALESCE(nama, '')) = '')                                   AS nama_kosong,
  SUM(nim NOT REGEXP '^[0-9]{10}$')                                    AS nim_bukan_10_digit,
  SUM(EXISTS (SELECT 1 FROM anggota a
              WHERE a.nim_anggota = REGEXP_REPLACE(i.nim, '[^0-9]', ''))) AS nim_sudah_terdaftar,
  SUM(no_hp IS NULL OR no_hp NOT REGEXP '^08[0-9]{8,11}$')             AS hp_tidak_baku,
  (SELECT COUNT(*) FROM (SELECT REGEXP_REPLACE(nim, '[^0-9]', '') n FROM anggota_impor
                         GROUP BY n HAVING COUNT(*) > 1) g)            AS nim_ganda_berkas,
  SUM(NOT (tgl_daftar REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
       AND CAST(LEFT(tgl_daftar, 2) AS UNSIGNED) BETWEEN 1 AND
           DAY(LAST_DAY(STR_TO_DATE(CONCAT('01', SUBSTRING(tgl_daftar, 3)), '%d/%m/%Y'))))) AS tgl_tidak_valid,
  SUM(prodi NOT IN ('Ilmu Komputer', 'Sistem Informasi', 'Teknik Informatika',
                    'Pendidikan Matematika'))                          AS prodi_tidak_baku,
  COUNT(*)                                                             AS total_baris
FROM anggota_impor i;

-- Titik Analisis 1
SELECT STR_TO_DATE('31/09/2026', '%d/%m/%Y') AS hasil_konversi;

-- =====================================================================
-- D.3 Membersihkan di tabel penampung
-- =====================================================================
DROP TABLE IF EXISTS anggota_bersih;
CREATE TABLE anggota_bersih AS
SELECT baris,
  REGEXP_REPLACE(nim, '[^0-9]', '') AS nim_anggota,
  CONCAT(UPPER(LEFT(TRIM(nama), 1)), LOWER(SUBSTRING(TRIM(nama), 2))) AS nama_anggota,
  CASE WHEN UPPER(REGEXP_REPLACE(TRIM(prodi), ' +', ' ')) IN ('ILMU KOMPUTER', 'ILKOM', 'IK')
            THEN 'Ilmu Komputer'
       WHEN UPPER(TRIM(prodi)) IN ('SISTEM INFORMASI', 'SI') THEN 'Sistem Informasi'
       WHEN UPPER(TRIM(prodi)) IN ('TEKNIK INFORMATIKA', 'TI') THEN 'Teknik Informatika'
       WHEN UPPER(TRIM(prodi)) IN ('PENDIDIKAN MATEMATIKA', 'PEND. MATEMATIKA')
            THEN 'Pendidikan Matematika' END AS prodi_anggota,
  CASE WHEN REGEXP_REPLACE(no_hp, '[^0-9]', '') REGEXP '^628[0-9]{7,10}$'
            THEN CONCAT('0', SUBSTRING(REGEXP_REPLACE(no_hp, '[^0-9]', ''), 3))
       WHEN REGEXP_REPLACE(no_hp, '[^0-9]', '') REGEXP '^8[0-9]{8,11}$'
            THEN CONCAT('0', REGEXP_REPLACE(no_hp, '[^0-9]', ''))
       WHEN REGEXP_REPLACE(no_hp, '[^0-9]', '') REGEXP '^08[0-9]{8,11}$'
            THEN REGEXP_REPLACE(no_hp, '[^0-9]', '') END AS no_hp_anggota,
  CASE WHEN tgl_daftar REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        AND CAST(LEFT(tgl_daftar, 2) AS UNSIGNED) BETWEEN 1 AND
            DAY(LAST_DAY(STR_TO_DATE(CONCAT('01', SUBSTRING(tgl_daftar, 3)), '%d/%m/%Y')))
       THEN STR_TO_DATE(tgl_daftar, '%d/%m/%Y') END AS tgl_daftar_anggota
FROM anggota_impor;

-- Keputusan per baris dibuat sebelum pemindahan, supaya daftar tolak tetap benar
DROP TABLE IF EXISTS anggota_keputusan;
CREATE TABLE anggota_keputusan AS
SELECT b.*,
  CASE WHEN b.nama_anggota = '' THEN 'nama kosong'
       WHEN b.tgl_daftar_anggota IS NULL THEN 'tanggal tidak valid'
       WHEN b.prodi_anggota IS NULL THEN 'prodi tidak dikenal'
       WHEN b.nim_anggota NOT REGEXP '^[0-9]{10}$' THEN 'NIM bukan 10 digit'
       WHEN EXISTS (SELECT 1 FROM anggota a WHERE a.nim_anggota = b.nim_anggota)
            THEN 'NIM sudah terdaftar'
       WHEN ROW_NUMBER() OVER (PARTITION BY b.nim_anggota ORDER BY b.baris) > 1
            THEN 'NIM ganda dalam berkas'
  END AS alasan_tolak
FROM anggota_bersih b;

SELECT baris, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota
FROM anggota_bersih ORDER BY baris;

-- Daftar baris yang ditolak, dikembalikan ke panitia
SELECT k.baris, i.nim, i.nama, i.tgl_daftar, k.alasan_tolak
FROM anggota_keputusan k JOIN anggota_impor i ON i.baris = k.baris
WHERE k.alasan_tolak IS NOT NULL ORDER BY k.baris;

-- =====================================================================
-- D.4 Memindahkan data bersih dan mengukur ulang
-- =====================================================================
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota,
                     no_hp_anggota, status_anggota, tgl_daftar_anggota)
SELECT CONCAT('A-', LPAD(maks.n + ROW_NUMBER() OVER (ORDER BY k.baris), 4, '0')),
       k.nim_anggota, k.nama_anggota, k.prodi_anggota, k.no_hp_anggota,
       'aktif', k.tgl_daftar_anggota
FROM anggota_keputusan k
CROSS JOIN (SELECT MAX(CAST(SUBSTRING(no_anggota, 3) AS UNSIGNED)) AS n FROM anggota) AS maks
WHERE k.alasan_tolak IS NULL
  AND NOT EXISTS (SELECT 1 FROM anggota a WHERE a.nim_anggota = k.nim_anggota);

SELECT no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota
FROM anggota WHERE no_anggota >= 'A-0469' ORDER BY no_anggota;

-- Profil sesudah: kolom yang sama, diukur pada anggota hasil impor
SELECT
  SUM(TRIM(nama_anggota) = '')                                         AS nama_kosong,
  SUM(nim_anggota NOT REGEXP '^[0-9]{10}$')                            AS nim_bukan_10_digit,
  (SELECT COUNT(*) FROM (SELECT nim_anggota FROM anggota GROUP BY nim_anggota
                         HAVING COUNT(*) > 1) g)                       AS nim_ganda,
  SUM(no_hp_anggota NOT REGEXP '^08[0-9]{8,11}$')                      AS hp_tidak_baku,
  SUM(no_hp_anggota IS NULL)                                           AS hp_kosong_dicatat,
  SUM(prodi_anggota NOT IN ('Ilmu Komputer', 'Sistem Informasi', 'Teknik Informatika',
                            'Pendidikan Matematika'))                  AS prodi_tidak_baku,
  COUNT(*)                                                             AS anggota_baru
FROM anggota WHERE no_anggota >= 'A-0469';

-- =====================================================================
-- E.1 Huruf awal kapital setiap kata (CTE rekursif)
-- =====================================================================
WITH RECURSIVE kata AS (
  SELECT no_anggota, nama_anggota AS asli, 1 AS ke,
         SUBSTRING_INDEX(nama_anggota, ' ', 1) AS potongan,
         CHAR_LENGTH(nama_anggota) - CHAR_LENGTH(REPLACE(nama_anggota, ' ', '')) + 1 AS jml
  FROM anggota WHERE no_anggota >= 'A-0469'
  UNION ALL
  SELECT no_anggota, asli, ke + 1,
         SUBSTRING_INDEX(SUBSTRING_INDEX(asli, ' ', ke + 1), ' ', -1), jml
  FROM kata WHERE ke < jml
)
SELECT no_anggota, asli AS nama_sekarang,
       GROUP_CONCAT(CONCAT(UPPER(LEFT(potongan, 1)), LOWER(SUBSTRING(potongan, 2)))
                    ORDER BY ke SEPARATOR ' ') AS nama_kapital
FROM kata GROUP BY no_anggota, asli ORDER BY no_anggota;

-- =====================================================================
-- E.2 Dimensi akurasi: dua digit awal NIM dibanding tahun daftar
-- =====================================================================
SELECT no_anggota, nim_anggota, nama_anggota, tgl_daftar_anggota,
       CONCAT('20', LEFT(nim_anggota, 2)) AS angkatan_dari_nim,
       CASE WHEN LEFT(nim_anggota, 2) = RIGHT(YEAR(tgl_daftar_anggota), 2) THEN 'cocok'
            ELSE 'periksa KTM' END AS akurasi
FROM anggota WHERE no_anggota >= 'A-0469' ORDER BY no_anggota;
