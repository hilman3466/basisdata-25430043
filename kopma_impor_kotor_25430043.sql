-- kopma_impor_kotor_25430043.sql
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Tabel penampung anggota_impor: 10 baris formulir pendaftaran anggota baru Kopma
-- dari panitia PKKMB September 2026 (diketik ulang dari formulir kertas).
-- Semua kolom teks dan tanpa constraint, sesuai konsep tabel penampung (C.3).
USE kopma_043;

DROP TABLE IF EXISTS anggota_impor;
CREATE TABLE anggota_impor (
  baris      INT          NOT NULL PRIMARY KEY,
  nim        VARCHAR(20)  NULL,
  nama       VARCHAR(100) NULL,
  prodi      VARCHAR(60)  NULL,
  no_hp      VARCHAR(20)  NULL,
  tgl_daftar VARCHAR(20)  NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO anggota_impor (baris, nim, nama, prodi, no_hp, tgl_daftar) VALUES
( 1, '2641012305',  '  nadia putri ',       'Ilmu Komputer',         '0812-7734-2051',    '01/09/2026'),
( 2, '2641-012306', 'OKTA RAMADHAN',        'ilkom',                 '+62 852 6190 3348', '01/09/2026'),
( 3, '2541007712',  'Fadhil Ramadhan',      'IK',                    '081278341105',      '02/09/2026'),
( 4, '2641012307',  'putra aji pangestu',   'SI',                    '82177420916',       '02/09/2026'),
( 5, '2642008814',  '   ',                  'Pend. Matematika',      '085768120473',      '03/09/2026'),
( 6, '2643004429',  'Rara Septiani',        'TI',                    '-',                 '03/09/2026'),
( 7, '2642008815',  'Sinta Dewi Anggraini', 'Pendidikan Matematika', '089630214775',      '31/09/2026'),
( 8, '2641012305',  'Nadia Putri',          'Ilmu  Komputer',        '081277342051',      '01/09/2026'),
( 9, '2643004430',  'TOMI HIDAYAT',         'Teknik Informatika',    NULL,                '04/09/2026'),
(10, '2441012310',  'Wahyu Pratama',        'Sistem Informasi',      '081379245108',      '04/09/2026');

SELECT COUNT(*) AS baris_impor FROM anggota_impor;
