-- P13 View per Peran - Proyek Toko Sempurna Hemat
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai dev_043 (DEFINER view = dev_043)
-- Peran mengikuti aktor di p02: Petugas Toko, Admin Pesanan, Pengelola Toko
-- Data pribadi di kamus data: nama_pelanggan dan no_whatsapp (penanggung jawab Admin Pesanan)
USE tokodaring_043;

-- Petugas Toko (PB-04 mencari barang dan harga saat transaksi)
CREATE OR REPLACE VIEW v_petugas_barang AS
  SELECT kode_barang, barcode, nama_barang, kategori, harga_jual, stok
  FROM barang;

-- Petugas Toko: barang yang perlu diisi ulang, boleh mengubah stok selama masih menipis
CREATE OR REPLACE VIEW v_petugas_stok_menipis AS
  SELECT kode_barang, nama_barang, stok, stok_minimum
  FROM barang
  WHERE stok < stok_minimum
  WITH CHECK OPTION;

-- Admin Pesanan: satu-satunya peran yang berhak melihat nama dan nomor WA pelanggan
CREATE OR REPLACE VIEW v_admin_pesanan AS
  SELECT ps.no_pesanan, ps.tanggal_pesanan, ps.sumber_pesanan, ps.status_pesanan,
         pl.nama_pelanggan, pl.no_whatsapp
  FROM pesanan ps
  JOIN pelanggan pl ON pl.id_pelanggan = ps.id_pelanggan;

-- Pengelola Toko: omzet harian tanpa rincian nota dan tanpa data pelanggan (KI-03)
CREATE OR REPLACE VIEW v_pengelola_omzet_harian AS
  SELECT DATE(p.tanggal_penjualan) AS tanggal,
         COUNT(DISTINCT p.id_penjualan) AS nota,
         SUM(d.qty * d.harga_satuan) AS omzet
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY DATE(p.tanggal_penjualan);

-- Pengelola Toko: tagihan pemasok (KI-06)
CREATE OR REPLACE VIEW v_pengelola_tagihan AS
  SELECT t.no_tagihan, pm.nama_pemasok, t.jumlah_tagihan, t.jatuh_tempo, t.status_pembayaran
  FROM tagihan_pemasok t
  JOIN pemasok pm ON pm.id_pemasok = t.id_pemasok;

-- Uji WITH CHECK OPTION (sebagai petugas_043):
-- UPDATE v_petugas_stok_menipis SET stok = 30 WHERE kode_barang = 'MNM-002';
-- Hasil yang diharapkan: ERROR 1369 CHECK OPTION failed
