-- P10 JOIN Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Jalur JOIN mengikuti ERD proyek (p04_erd_update_25430043.drawio / p05_erd_fisik_25430043.png)
USE tokodaring_043;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- J01 | KI-02 | Perubahan pesanan apa saja yang terjadi, milik pelanggan siapa, barang apa, dicatat siapa?
-- Jalur ERD: riwayat_perubahan_pesanan -> pesanan -> pelanggan
--            riwayat_perubahan_pesanan -> detail_pesanan -> barang
--            riwayat_perubahan_pesanan -> petugas
-- Hasil yang diharapkan: 3 catatan perubahan (2 batal barang, 1 tambah barang)
SELECT r.waktu_perubahan_pesanan, ps.no_pesanan, pl.nama_pelanggan,
       r.jenis_perubahan_pesanan, b.nama_barang, pt.nama_petugas AS dicatat_oleh
FROM riwayat_perubahan_pesanan r
JOIN pesanan        ps ON ps.id_pesanan        = r.id_pesanan
JOIN pelanggan      pl ON pl.id_pelanggan      = ps.id_pelanggan
JOIN detail_pesanan dp ON dp.id_detail_pesanan = r.id_detail_pesanan
JOIN barang         b  ON b.id_barang          = dp.id_barang
JOIN petugas        pt ON pt.id_petugas        = r.id_petugas
ORDER BY r.waktu_perubahan_pesanan;

-- J02 | KI-08 | Siapa pelanggan yang mengklaim hadiah, untuk program apa, dan bagaimana statusnya?
-- Jalur ERD: klaim_hadiah -> pelanggan ; klaim_hadiah -> program_hadiah   (tiga tabel)
-- Hasil yang diharapkan: 5 klaim dengan nama pelanggan dan nama program
SELECT k.tanggal_klaim, pl.nama_pelanggan, ph.nama_program, k.status_klaim
FROM klaim_hadiah k
JOIN pelanggan      pl ON pl.id_pelanggan = k.id_pelanggan
JOIN program_hadiah ph ON ph.id_program   = k.id_program
ORDER BY k.tanggal_klaim;

-- J03 | KI-05 | Barang apa yang jumlah diterimanya beda dari pesanan, di penerimaan mana?
-- Jalur ERD: penerimaan_barang -> detail_penerimaan -> barang   (tiga tabel)
-- Hasil yang diharapkan: baris dengan selisih tidak nol dari TRM-26002 dan TRM-26004
SELECT pb.no_penerimaan, pb.tanggal_penerimaan, b.nama_barang, dp.qty_terima, dp.selisih
FROM penerimaan_barang pb
JOIN detail_penerimaan dp ON dp.id_penerimaan = pb.id_penerimaan
JOIN barang            b  ON b.id_barang      = dp.id_barang
WHERE dp.selisih <> 0
ORDER BY pb.tanggal_penerimaan;

-- J04 | KI-01 | Pelanggan mana yang belum pernah memesan lewat WA/aplikasi?   [LEFT JOIN]
-- Jalur ERD: pelanggan -> pesanan (relasi 1:N, dicari sisi pelanggan tanpa pasangan)
-- Hasil yang diharapkan: 1 pelanggan (Bu Sri Wahyuni) dengan jumlah pesanan 0
SELECT pl.nama_pelanggan, pl.no_whatsapp, COUNT(ps.id_pesanan) AS jumlah_pesanan
FROM pelanggan pl
LEFT JOIN pesanan ps ON ps.id_pelanggan = pl.id_pelanggan
GROUP BY pl.id_pelanggan, pl.nama_pelanggan, pl.no_whatsapp
HAVING COUNT(ps.id_pesanan) = 0;

-- J05 | KI-06 | Berapa sisa tagihan setiap pemasok setelah dikurangi pembayaran?   [LEFT JOIN + agregasi]
-- Jalur ERD: tagihan_pemasok -> pemasok ; tagihan_pemasok -> pembayaran_tagihan
-- Hasil yang diharapkan: 5 tagihan; TGH-26004 dan TGH-26005 belum ada pembayaran (dibayar 0)
SELECT t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan,
       IFNULL(SUM(bt.jumlah_bayar), 0) AS dibayar,
       t.jumlah_tagihan - IFNULL(SUM(bt.jumlah_bayar), 0) AS sisa
FROM tagihan_pemasok t
JOIN pemasok pm ON pm.id_pemasok = t.id_pemasok
LEFT JOIN pembayaran_tagihan bt ON bt.id_tagihan = t.id_tagihan
GROUP BY t.id_tagihan, t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan
ORDER BY sisa DESC;

-- J05b | Perbandingan: kueri J05 dengan INNER JOIN ke pembayaran
-- Hasil yang diharapkan: hanya 3 tagihan; tagihan yang belum dibayar sama sekali hilang
SELECT t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan,
       SUM(bt.jumlah_bayar) AS dibayar
FROM tagihan_pemasok t
JOIN pemasok pm ON pm.id_pemasok = t.id_pemasok
JOIN pembayaran_tagihan bt ON bt.id_tagihan = t.id_tagihan
GROUP BY t.id_tagihan, t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan;
