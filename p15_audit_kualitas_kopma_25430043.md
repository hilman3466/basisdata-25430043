# Audit Kualitas Data Kopma – Impor Calon Anggota

**Nama:** Hilman Ahmad Rosyad  **NIM:** 25430043  **Kelas:** B
**Basis data:** `kopma_043`
**Sumber:** `anggota_impor` (10 formulir pendaftaran PKKMB September 2026, dimuat dari `kopma_impor_kotor_25430043.sql`)
**Alur:** `anggota_impor` → `anggota_bersih` → `anggota_keputusan` → `anggota`
**Skrip:** `p15_kualitas_kopma_25430043.sql`

## 1. Kerangka Kualitas (Dimensi dan Target)

| Dimensi | Aturan Kopma | Target di tabel `anggota` |
|---|---|---|
| Kelengkapan | Nama wajib terisi | 0 nama kosong |
| Validitas | NIM 10 digit angka; HP diawali 08 dengan 10–13 digit; tanggal daftar benar-benar ada | 0 NIM salah format, 0 HP salah format (boleh kosong), 0 tanggal mustahil |
| Keunikan | Satu NIM hanya satu anggota (AB-05) | 0 NIM ganda |
| Konsistensi | Nama prodi ditulis baku | 0 prodi di luar daftar baku |
| Akurasi (E.2) | Dua digit awal NIM = angkatan | Selisih ditandai untuk diperiksa |

## 2. Profil Awal (Sebelum Pembersihan)

| Dimensi | Masalah | Jumlah kasus | Baris |
|---|---|---|---|
| Kelengkapan | Nama kosong (hanya spasi) | 1 | 5 |
| Validitas | NIM bukan 10 digit (ada tanda strip) | 1 | 2 |
| Validitas | HP tidak baku (`-`, strip, `+62`, tanpa `0`, kosong) | 5 | 1, 2, 4, 6, 9 |
| Validitas | Tanggal tidak valid (`31/09/2026`) | 1 | 7 |
| Keunikan | NIM sudah terdaftar di `anggota` (A-0457) | 1 | 3 |
| Keunikan | NIM ganda di dalam berkas | 1 pasang | 1 dan 8 |
| Konsistensi | Prodi tidak baku (`ilkom`, `IK`, `SI`, `TI`, `Pend. Matematika`, spasi ganda) | 6 | 2, 3, 4, 5, 6, 8 |

## 3. Prioritas dan Tindakan

| Prioritas | Masalah | Dampak bagi Kopma | Tindakan |
|---|---|---|---|
| 1 (tinggi) | NIM sudah terdaftar, NIM ganda di berkas | Satu orang punya dua nomor anggota, diskon dan SHU ganda, melanggar AB-05 | Tolak, kembalikan ke panitia |
| 2 (tinggi) | Nama kosong, tanggal mustahil | Anggota tanpa identitas; tanggal salah merusak laporan pendaftaran dan ditolak kolom DATE | Tolak, kembalikan ke panitia untuk dikonfirmasi |
| 3 (sedang) | NIM bertanda strip, prodi tidak baku | Pencarian NIM gagal, laporan per prodi terpecah | Perbaiki otomatis di tabel penampung |
| 4 (rendah) | HP tidak baku | HP hanya untuk kabar SHU, tidak wajib | Perbaiki otomatis (`+62`/`8` → `08`); yang tidak bisa diperbaiki diterima kosong dengan catatan |
| 5 (rendah) | Huruf kapital nama | Hanya tampilan | Perbaiki otomatis huruf awal (E.1 untuk tiap kata) |

## 4. Hasil Sesudah Perbaikan

| Ukuran | Sebelum (berkas impor) | Sesudah (anggota hasil impor) |
|---|---|---|
| Nama kosong | 1 | 0 |
| NIM bukan 10 digit | 1 | 0 |
| NIM ganda | 1 pasang + 1 sudah terdaftar | 0 |
| HP tidak baku (terisi) | 5 | 0 |
| HP kosong (diterima dengan catatan) | – | 2 (A-0472, A-0473) |
| Tanggal tidak valid | 1 | 0 |
| Prodi tidak baku | 6 | 0 |
| Baris masuk | – | 6 anggota baru, A-0469 s.d. A-0474 |

Anggota baru: A-0469 Nadia putri, A-0470 Okta ramadhan, A-0471 Putra aji pangestu, A-0472 Rara septiani, A-0473 Tomi hidayat, A-0474 Wahyu pratama.

## 5. Daftar Baris yang Ditolak (Dikembalikan ke Panitia)

| Baris | NIM | Nama | Alasan | Yang perlu dilakukan panitia |
|---|---|---|---|---|
| 3 | 2541007712 | Fadhil Ramadhan | NIM sudah terdaftar (A-0457) | Konfirmasi: sudah anggota, tidak perlu daftar ulang |
| 5 | 2642008814 | (kosong) | Nama kosong | Lengkapi nama dari formulir asli |
| 7 | 2642008815 | Sinta Dewi Anggraini | Tanggal tidak valid (`31/09/2026`) | Pastikan tanggal daftar sebenarnya |
| 8 | 2641012305 | Nadia Putri | NIM ganda di berkas (sama dengan baris 1) | Tidak perlu tindakan, baris 1 sudah diterima |

## 6. Temuan Akurasi (E.2)

| No. anggota | NIM | Angkatan dari NIM | Tahun daftar | Tindakan |
|---|---|---|---|---|
| A-0474 | 2441012310 | 2024 | 2026 | Diterima dengan catatan; pengurus memeriksa KTM saat pengambilan kartu anggota. Mahasiswa angkatan lama boleh baru mendaftar, jadi tidak otomatis ditolak. |
