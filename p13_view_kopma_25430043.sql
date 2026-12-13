-- P13 View per Peran - Kopma
-- Hilman Ahmad Rosyad | 25430043 | Kelas B
-- Dijalankan sebagai mhs_043 (DEFINER view = mhs_043)
USE kopma_043;

-- Kasir: data anggota tanpa nomor HP dan tanggal daftar
CREATE OR REPLACE VIEW v_kasir_anggota AS
  SELECT id_anggota, no_anggota, nim_anggota, nama_anggota, status_anggota
  FROM anggota;

-- Kasir: data barang untuk transaksi, tanpa stok minimum
CREATE OR REPLACE VIEW v_kasir_barang AS
  SELECT kode_barang, nama_barang, harga_jual_barang, stok_barang
  FROM barang;

-- Gudang: hanya barang yang stoknya di bawah minimum, tanpa harga jual
CREATE OR REPLACE VIEW v_barang_menipis AS
  SELECT kode_barang, nama_barang, stok_barang, stok_min_barang
  FROM barang
  WHERE stok_barang < stok_min_barang
  WITH CHECK OPTION;

-- Ketua: omzet dan jumlah nota per hari (kueri KI-01 Pertemuan 9), tanpa rincian nota
CREATE OR REPLACE VIEW v_omzet_harian AS
  SELECT DATE(p.tgl_penjualan) AS tanggal,
         COUNT(DISTINCT p.id_penjualan) AS nota,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY DATE(p.tgl_penjualan);

-- Periksa DEFINER
SHOW CREATE VIEW v_kasir_anggota;

-- D.4 Uji WITH CHECK OPTION: stok Roti Cokelat 50 membuat baris keluar dari view
-- Hasil yang diharapkan: ERROR 1369 CHECK OPTION failed
-- UPDATE v_barang_menipis SET stok_barang = 50 WHERE kode_barang = 'MKN-001';
