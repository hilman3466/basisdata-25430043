-- P07 Kueri Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
USE tokodaring_043;

-- Q01 | KI-04 | Barang apa yang stoknya di bawah batas minimum?
-- Harapan: Aqua, gula pasir, minyak goreng 1 liter, dan bumbu dapur.
-- Catatan: ternyata cuma 2 barang, Aqua 600 ml (stok 4, min 24) dan Keripik Pisang
--          (stok 6, min 8). Gula pasir stoknya 40, masih jauh di atas minimum 12.
--          Minyak 1 liter dan bumbu dapur nggak ada di data barang toko.
SELECT kode_barang, nama_barang, stok, stok_minimum,
       stok_minimum - stok AS kurang
FROM barang
WHERE stok < stok_minimum
ORDER BY kurang DESC;

-- Q02 | KI-07 | Barang apa aja yang namanya ada kata "mie", berapa harganya, barcodenya apa?
-- Harapan: Indomie Goreng sama Mie Sedaap, harganya sekitar 3 ribuan.
-- Catatan: sesuai, keluar 2 barang: Indomie Goreng Rp3.500 dan Mie Sedaap Soto Rp3.200.
--          Indomie ikut keluar walaupun tulisannya "Indomie", karena LIKE '%mie%'
--          nyari "mie" di posisi mana aja dan nggak peduli huruf besar/kecil.
SELECT kode_barang, nama_barang, harga_jual, IFNULL(barcode, '-') AS barcode
FROM barang
WHERE nama_barang LIKE '%mie%' OR kode_barang LIKE 'MIE%';

-- Q03 | KI-07 | Barang apa yang belum punya barcode?
-- Harapan: telur, karena telur dijual kiloan jadi nggak ada barcodenya.
-- Catatan: ternyata 3 barang: Telur Ayam 1 kg, Kerupuk Kemplang Lampung, dan Keripik
--          Pisang Coklat. Jajanan oleh-oleh lokal juga nggak pakai barcode pabrik.
SELECT kode_barang, nama_barang, stok
FROM barang
WHERE barcode IS NULL;

-- Q04 | KI-01 | Pesanan mana yang belum selesai (masih baru, diproses, atau disiapkan)?
-- Harapan: sekitar 5 pesanan.
-- Catatan: cuma 3 pesanan: ORD-26013 (diproses), ORD-26014 (baru), ORD-26012
--          (disiapkan). Semuanya masuk lewat aplikasi.
SELECT no_pesanan, tanggal_pesanan, sumber_pesanan, status_pesanan
FROM pesanan
WHERE status_pesanan IN ('baru', 'diproses', 'disiapkan')
ORDER BY tanggal_pesanan;

-- Q05 | KI-03 | Ada berapa nota penjualan di minggu pertama Oktober (1-7 Oktober)?
-- Harapan: sekitar 15 nota, kira-kira 2 nota sehari.
-- Catatan: ternyata 19 nota (NT-2610001 sampai NT-2610019), rata-rata hampir 3 nota
--          sehari. Batas akhirnya harus ditulis '23:59:59'. Kalau cuma '2026-10-07',
--          nota tanggal 7 nggak ikut keluar karena dianggap jam 00:00.
SELECT no_nota, tanggal_penjualan, metode_pembayaran
FROM penjualan
WHERE tanggal_penjualan BETWEEN '2026-10-01 00:00:00' AND '2026-10-07 23:59:59'
ORDER BY tanggal_penjualan;

-- Q06 | KI-06 | Tagihan pemasok mana yang belum lunas, dan sudah lewat jatuh tempo belum?
-- Harapan: ada 2 tagihan, belum ada yang lewat jatuh tempo.
-- Catatan: ada 3 tagihan (TGH-26003, 26004, 26005) dan pas dijalankan tanggal
--          5 Desember 2026 ketiganya sudah "lewat jatuh tempo" (jatuh tempo 13, 21,
--          dan 23 November). Hasil kolom ini berubah tergantung tanggal dijalankan,
--          karena pakai CURDATE().
SELECT no_tagihan, no_faktur, jumlah_tagihan, jatuh_tempo, status_pembayaran,
       DATEDIFF(jatuh_tempo, CURDATE()) AS sisa_hari,
       CASE
           WHEN DATEDIFF(jatuh_tempo, CURDATE()) < 0   THEN 'lewat jatuh tempo'
           WHEN DATEDIFF(jatuh_tempo, CURDATE()) <= 14 THEN 'segera dibayar'
           ELSE 'masih lama'
       END AS keterangan
FROM tagihan_pemasok
WHERE status_pembayaran <> 'lunas'
ORDER BY jatuh_tempo;

-- Q07 | KI-01 | Pelanggan mana yang nggak punya WA atau nomornya Telkomsel 0813?
-- Harapan: 2 orang, 1 nggak punya WA dan 1 nomornya 0813.
-- Catatan: ternyata 3 orang: Pak Supriyadi (nggak punya WA, tampil "-"), Mas Bayu
--          Prakoso dan Bu Wartini (nomor 0813). Pakai IS NULL, bukan = NULL,
--          karena = NULL selalu kosong.
SELECT UPPER(nama_pelanggan) AS pelanggan, IFNULL(no_whatsapp, '-') AS wa
FROM pelanggan
WHERE no_whatsapp IS NULL OR no_whatsapp LIKE '0813%';

-- Q08 | KI-08 | Program hadiah apa aja yang masih jalan di bulan November?
-- Harapan: cuma program Lifebuoy.
-- Catatan: keluar 3 program: Kupon Undian Indomie (Sep-Nov), Cashback Rinso
--          (Okt-Nov), dan Hadiah Langsung Sabun Lifebuoy (Nov). Program yang periodenya
--          "September-November" juga kena karena LIKE '%November%'. Tapi Tukar Tutup
--          Botol Teh Pucuk (Okt-Des) nggak keluar padahal November juga masih jalan,
--          karena kata "November" nggak tertulis di periodenya.
SELECT nama_program, periode
FROM program_hadiah
WHERE periode LIKE '%November%';

-- Q09 | KI-07 | Barang sembako dan mi instan masuk golongan harga murah, sedang, atau mahal?
-- Harapan: mi instan murah, gula sama telur sedang, beras sama minyak mahal.
-- Catatan: hampir sesuai, tapi telur (Rp29.000) dan kecap (Rp23.500) masuk "mahal"
--          karena batas sedang cuma sampai Rp20.000. Yang "sedang" cuma gula pasir.
SELECT kode_barang, nama_barang, harga_jual,
       CASE
           WHEN harga_jual < 5000   THEN 'murah'
           WHEN harga_jual <= 20000 THEN 'sedang'
           ELSE 'mahal'
       END AS golongan
FROM barang
WHERE kategori IN ('Sembako', 'Mi Instan')
ORDER BY harga_jual;

-- Q10 | KI-05 | Penerimaan barang mana yang jumlahnya beda sama pesanan?
-- Harapan: 1 penerimaan.
-- Catatan: ada 2, TRM-26002 (7-10-2026) dan TRM-26004 (22-10-2026). Barang mana
--          yang selisih dan berapa selisihnya ada di tabel detail, jadi baru bisa
--          dilihat pakai JOIN.
SELECT no_penerimaan, tanggal_penerimaan, status_penerimaan
FROM penerimaan_barang
WHERE status_penerimaan = 'ada selisih';

-- KI yang belum bisa dijawab dengan satu tabel (nunggu JOIN / GROUP BY):
-- KI-02 perubahan pesanan: perlu gabung pesanan + detail perubahan
-- KI-03 barang terlaris: perlu SUM qty per barang (GROUP BY)
-- KI-05 rincian selisih per barang: perlu gabung penerimaan + detailnya
-- KI-08 nama pelanggan yang klaim: perlu gabung klaim_hadiah + pelanggan + program_hadiah
