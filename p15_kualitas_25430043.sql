-- P15 Mengelola Kualitas Data - Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai dev_043 (atau dari install_uas sebagai root) di tokodaring_043.
-- Kasus: daftar barang baru dari sales pemasok (berkas Excel) yang akan ditambahkan
-- ke katalog barang (PB-01 kelola data barang). Data dimuat ke tabel penampung dulu.
-- Aman dijalankan ulang: penampung memakai INSERT IGNORE, tabel kerja dibuat ulang,
-- pemindahan memakai NOT EXISTS, sehingga barang tidak pernah masuk dua kali.
USE tokodaring_043;
-- Samakan collation sesi dengan tabel (utf8mb4_unicode_ci), supaya kolom hasil
-- CREATE TABLE ... AS bisa dibandingkan dengan tabel utama tanpa ERROR 1267.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- =====================================================================
-- 1. Tabel penampung (semua kolom teks, tanpa constraint)
-- =====================================================================
CREATE TABLE IF NOT EXISTS barang_impor (
  baris      INT          NOT NULL PRIMARY KEY,
  nama       VARCHAR(150) NULL,
  kategori   VARCHAR(60)  NULL,
  harga_beli VARCHAR(30)  NULL,
  harga_jual VARCHAR(30)  NULL,
  barcode    VARCHAR(50)  NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO barang_impor (baris, nama, kategori, harga_beli, harga_jual, barcode) VALUES
( 1, 'Mie Sedaap Goreng',       'mi instan',    '2.900',  'Rp 3.300', '8998866200301'),
( 2, 'Teh Gelas 170 ml',        'Minuman',      '900',    '1000',     '8998009010231'),
( 3, 'Indomie Goreng',          'Mi Instan',    '3.000',  '3.500',    '089686010947'),
( 4, '  ',                      'Jajanan',      '8.000',  '9.500',    '8992760221028'),
( 5, 'Sari Roti Tawar',         'roti',         '13.500', '15.000',   NULL),
( 6, 'Kopi ABC Susu',           'MINUMAN',      '1.200',  '1.000',    '8991002101654'),
( 7, 'teh gelas 170 ml',        'minuman',      '900',    '1.000',    '8998009010231'),
( 8, 'So Klin Lantai 780 ml',   'rumah tangga', '11.000', '13.000',   '899270'),
( 9, 'Minyak Goreng Sania 1 L', 'SEMBAKO',      '17.500', 'Rp19.000', '8993496110345'),
(10, 'Beng-Beng',               'jajanan',      '1.800',  '2.000',    '8996001302002'),
(11, 'Pocari Sweat 500 ml',     'Minuman',      '6.200',  '-',        '8997035600010'),
(12, 'Sunlight 755 ml',         'Rumah Tangga', '14.000', '16.500',   '8999999049461');

-- =====================================================================
-- 2. Profil kualitas awal (5 dimensi)
-- =====================================================================
SELECT
  SUM(TRIM(COALESCE(nama, '')) = '')                                    AS nama_kosong,
  SUM(REGEXP_REPLACE(COALESCE(harga_jual, ''), '[^0-9]', '') = '')      AS harga_kosong,
  SUM(harga_jual REGEXP '[^0-9]' OR harga_beli REGEXP '[^0-9]')         AS harga_pakai_rp_titik,
  SUM(barcode IS NOT NULL AND barcode NOT REGEXP '^[0-9]{12,13}$')      AS barcode_tidak_valid,
  SUM(EXISTS (SELECT 1 FROM barang b WHERE b.barcode = i.barcode))      AS barcode_sudah_ada,
  (SELECT COUNT(*) FROM (SELECT barcode FROM barang_impor WHERE barcode IS NOT NULL
                         GROUP BY barcode HAVING COUNT(*) > 1) g)       AS barcode_ganda_berkas,
  SUM(kategori NOT IN ('Sembako', 'Mi Instan', 'Minuman', 'Jajanan', 'Rumah Tangga')) AS kategori_tidak_baku,
  SUM(REGEXP_REPLACE(harga_jual, '[^0-9]', '') <> ''
      AND CAST(REGEXP_REPLACE(harga_jual, '[^0-9]', '') AS UNSIGNED)
        < CAST(REGEXP_REPLACE(harga_beli, '[^0-9]', '') AS UNSIGNED))   AS jual_di_bawah_beli,
  COUNT(*)                                                              AS total_baris
FROM barang_impor i;

-- =====================================================================
-- 3. Pembersihan di tabel kerja
-- =====================================================================
DROP TABLE IF EXISTS barang_bersih;
CREATE TABLE barang_bersih AS
SELECT baris,
  TRIM(REGEXP_REPLACE(nama, ' +', ' ')) AS nama_barang,
  CASE UPPER(TRIM(kategori))
       WHEN 'SEMBAKO' THEN 'Sembako'   WHEN 'MI INSTAN' THEN 'Mi Instan'
       WHEN 'MINUMAN' THEN 'Minuman'   WHEN 'JAJANAN' THEN 'Jajanan'
       WHEN 'RUMAH TANGGA' THEN 'Rumah Tangga' END AS kategori,
  CASE UPPER(TRIM(kategori))
       WHEN 'SEMBAKO' THEN 'SMB'       WHEN 'MI INSTAN' THEN 'MIE'
       WHEN 'MINUMAN' THEN 'MNM'       WHEN 'JAJANAN' THEN 'JJN'
       WHEN 'RUMAH TANGGA' THEN 'RTG' END AS awalan_kode,
  CAST(NULLIF(REGEXP_REPLACE(COALESCE(harga_beli, ''), '[^0-9]', ''), '') AS DECIMAL(12,2)) AS harga_beli,
  CAST(NULLIF(REGEXP_REPLACE(COALESCE(harga_jual, ''), '[^0-9]', ''), '') AS DECIMAL(12,2)) AS harga_jual,
  CASE WHEN barcode REGEXP '^[0-9]{12,13}$' THEN barcode END AS barcode,
  CASE WHEN barcode IS NOT NULL AND barcode NOT REGEXP '^[0-9]{12,13}$'
       THEN 'barcode tidak valid, dikosongkan' END AS catatan
FROM barang_impor;

DROP TABLE IF EXISTS barang_keputusan;
CREATE TABLE barang_keputusan AS
SELECT b.*,
  CASE WHEN b.nama_barang = '' THEN 'nama kosong'
       WHEN b.harga_jual IS NULL THEN 'harga jual kosong'
       WHEN b.kategori IS NULL THEN 'kategori tidak dikenal'
       WHEN b.harga_jual < b.harga_beli THEN 'harga jual < harga beli (rugi)'
       WHEN EXISTS (SELECT 1 FROM barang k
                    WHERE k.barcode = b.barcode OR LOWER(k.nama_barang) = LOWER(b.nama_barang))
            THEN 'barang sudah ada di katalog'
       WHEN ROW_NUMBER() OVER (PARTITION BY COALESCE(b.barcode, LOWER(b.nama_barang))
                               ORDER BY b.baris) > 1
            THEN 'barcode ganda dalam berkas'
  END AS alasan_tolak
FROM barang_bersih b;

SELECT baris, nama_barang, kategori, harga_beli, harga_jual, barcode, catatan
FROM barang_bersih ORDER BY baris;

-- Daftar baris yang ditolak, dikembalikan ke sales pemasok
SELECT k.baris, i.nama, i.kategori, i.harga_beli, i.harga_jual, k.alasan_tolak
FROM barang_keputusan k JOIN barang_impor i ON i.baris = k.baris
WHERE k.alasan_tolak IS NOT NULL ORDER BY k.baris;

-- =====================================================================
-- 4. Pemindahan ke tabel utama dan pengukuran ulang
-- =====================================================================
INSERT INTO barang (kode_barang, nama_barang, kategori, harga_jual, stok, stok_minimum, barcode)
SELECT CONCAT(k.awalan_kode, '-', LPAD(COALESCE(m.n, 0)
              + ROW_NUMBER() OVER (PARTITION BY k.awalan_kode ORDER BY k.baris), 3, '0')),
       k.nama_barang, k.kategori, k.harga_jual, 0, 0, k.barcode
FROM barang_keputusan k
LEFT JOIN (SELECT LEFT(kode_barang, 3) AS awalan, MAX(CAST(SUBSTRING(kode_barang, 5) AS UNSIGNED)) AS n
           FROM barang GROUP BY LEFT(kode_barang, 3)) m ON m.awalan = k.awalan_kode
WHERE k.alasan_tolak IS NULL
  AND NOT EXISTS (SELECT 1 FROM barang x
                  WHERE x.barcode = k.barcode OR LOWER(x.nama_barang) = LOWER(k.nama_barang));

SELECT b.kode_barang, b.nama_barang, b.kategori, b.harga_jual, b.stok, b.barcode
FROM barang b JOIN barang_keputusan k ON LOWER(k.nama_barang) = LOWER(b.nama_barang)
WHERE k.alasan_tolak IS NULL ORDER BY b.kode_barang;

-- Profil sesudah: diukur pada tabel utama barang
SELECT
  SUM(TRIM(nama_barang) = '')                                           AS nama_kosong,
  SUM(harga_jual <= 0)                                                  AS harga_tidak_valid,
  SUM(barcode IS NOT NULL AND barcode NOT REGEXP '^[0-9]{12,13}$')      AS barcode_tidak_valid,
  (SELECT COUNT(*) FROM (SELECT barcode FROM barang WHERE barcode IS NOT NULL
                         GROUP BY barcode HAVING COUNT(*) > 1) g)       AS barcode_ganda,
  (SELECT COUNT(*) FROM (SELECT LOWER(nama_barang) FROM barang
                         GROUP BY LOWER(nama_barang) HAVING COUNT(*) > 1) g) AS nama_ganda,
  SUM(kategori NOT IN ('Sembako', 'Mi Instan', 'Minuman', 'Jajanan', 'Rumah Tangga')) AS kategori_tidak_baku,
  COUNT(*)                                                              AS jumlah_barang
FROM barang;
