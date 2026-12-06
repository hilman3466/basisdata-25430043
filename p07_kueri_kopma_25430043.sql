-- P07 Kueri Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
USE kopma_043;

-- ===== D.1 Proyeksi dan Penyaringan =====

-- KI-03 | Barang apa yang stoknya di bawah stok minimum dan perlu dipesan ulang?
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_barang < stok_min_barang
ORDER BY kurang DESC;

-- Titik Analisis 1: WHERE kurang > 0 menghasilkan galat #1054 Unknown column 'kurang',
-- karena WHERE dikerjakan sebelum SELECT, jadi alias "kurang" belum ada.
-- Versi yang galat (sengaja dijadikan komentar):
-- SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
--        stok_min_barang - stok_barang AS kurang
-- FROM barang WHERE kurang > 0;
-- Versi benar, syaratnya ditulis ulang tanpa alias:
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_min_barang - stok_barang > 0;

-- Barang kategori ATK atau minuman (IN)
SELECT kode_barang, nama_barang, kategori_barang, harga_jual_barang
FROM barang
WHERE kategori_barang IN ('ATK', 'minuman');

-- Nota penjualan selama September 2026 (BETWEEN)
SELECT no_nota_penjualan, tgl_penjualan, bayar_penjualan
FROM penjualan
WHERE tgl_penjualan BETWEEN '2026-09-01 00:00:00' AND '2026-09-30 23:59:59';

-- Anggota yang belum punya nomor HP (IS NULL)
SELECT no_anggota, nama_anggota, no_hp_anggota
FROM anggota
WHERE no_hp_anggota IS NULL;

-- ===== D.2 Pola Teks dan Nilai Kosong =====

-- Label anggota yang namanya mengandung huruf "a"
SELECT CONCAT(nama_anggota, ' (', no_anggota, ')')   AS anggota,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y')   AS tgl_daftar_anggota,
       IFNULL(no_hp_anggota, '-')                    AS hp,
       CASE status_anggota WHEN 'aktif' THEN 'Diskon 5%'
            ELSE 'Tanpa diskon' END                  AS keterangan
FROM anggota
WHERE nama_anggota LIKE '%a%'
ORDER BY tgl_daftar_anggota DESC
LIMIT 5;

-- Titik Analisis 2: versi salah, = NULL selalu 0 baris karena NULL artinya
-- "tidak diketahui", jadi tidak bisa dibandingkan pakai tanda =.
SELECT no_anggota, nama_anggota
FROM anggota
WHERE no_hp_anggota = NULL;
-- Versi benar pakai IS NULL ada di kueri "Anggota yang belum punya nomor HP" di atas.

-- ===== D.3 Tanggal dan Perhitungan per Baris =====

-- Lama keanggotaan dalam hari, kategori baru (< 180 hari) atau lama
SELECT no_anggota, nama_anggota, tgl_daftar_anggota,
       DATEDIFF(CURDATE(), tgl_daftar_anggota) AS lama_hari,
       IF(DATEDIFF(CURDATE(), tgl_daftar_anggota) < 180, 'baru', 'lama') AS kategori
FROM anggota
ORDER BY lama_hari;

-- Subtotal tiap baris nota PJ-2609-0142 (id_penjualan = 1)
SELECT id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan,
       qty_detail_penjualan * harga_satuan_detail_penjualan AS subtotal
FROM detail_penjualan
WHERE id_penjualan = 1;

-- ===== E. Latihan dan Modifikasi =====

-- E.1 Nama barang huruf kapital dan harga format Rp4.000
SELECT UPPER(nama_barang) AS nama_barang,
       CONCAT('Rp', FORMAT(harga_jual_barang, 0, 'id_ID')) AS harga
FROM barang;

-- E.2 SALAH: tanpa kurung, AND dikerjakan duluan, jadi semua ATK ikut keluar
-- walaupun stoknya 50 ke atas
SELECT kode_barang, nama_barang, kategori_barang, stok_barang
FROM barang
WHERE kategori_barang = 'ATK' OR kategori_barang = 'minuman' AND stok_barang < 50;

-- E.2 BENAR: OR dibungkus kurung, jadi syarat stok < 50 berlaku ke dua kategori
SELECT kode_barang, nama_barang, kategori_barang, stok_barang
FROM barang
WHERE (kategori_barang = 'ATK' OR kategori_barang = 'minuman') AND stok_barang < 50;
