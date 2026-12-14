-- Bukti uji Kuitansi (phpMyAdmin > db_sikursus > tab SQL)
USE db_sikursus;

-- 1. Daftar pembayaran + ID-nya (harus sama dengan kolom ID Pembayaran di JTable)
SELECT pb.id_pembayaran, ps.nim, ps.nama, krs.nama_kursus, kls.nama_kelas,
       pb.tanggal_bayar, pb.nominal, pb.metode, pb.status
FROM pembayaran pb
JOIN pendaftaran p  ON pb.id_pendaftaran = p.id_pendaftaran
JOIN peserta ps     ON p.id_peserta = ps.id_peserta
JOIN kelas kls      ON p.id_kelas = kls.id_kelas
JOIN kursus krs     ON kls.id_kursus = krs.id_kursus
ORDER BY pb.id_pembayaran;

-- 2. Isi kuitansi untuk SATU pembayaran (ganti angka 1 dengan ID yang dicetak)
SELECT pb.id_pembayaran AS no_transaksi, ps.nama, ps.nim, krs.nama_kursus,
       kls.nama_kelas, pb.tanggal_bayar, pb.metode, pb.nominal, pb.status
FROM pembayaran pb
JOIN pendaftaran p  ON pb.id_pendaftaran = p.id_pendaftaran
JOIN peserta ps     ON p.id_peserta = ps.id_peserta
JOIN kelas kls      ON p.id_kelas = kls.id_kelas
JOIN kursus krs     ON kls.id_kursus = krs.id_kursus
WHERE pb.id_pembayaran = 1;
