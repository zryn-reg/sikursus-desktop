-- OPSIONAL. Aplikasi membuat tabel kehadiran otomatis saat modul dibuka.
-- Jalankan manual hanya kalau mau lihat/siapkan tabelnya dari phpMyAdmin.
-- phpMyAdmin > db_sikursus > tab SQL > tempel > Go
USE db_sikursus;

CREATE TABLE IF NOT EXISTS kehadiran (
    id_kehadiran INT AUTO_INCREMENT PRIMARY KEY,
    id_pendaftaran INT NOT NULL,
    pertemuan INT NOT NULL,
    tanggal DATE NOT NULL,
    status ENUM('HADIR','IZIN','SAKIT','ALPA') NOT NULL DEFAULT 'HADIR',
    keterangan VARCHAR(255) NULL,
    UNIQUE KEY uk_pendaftaran_pertemuan (id_pendaftaran, pertemuan),
    CONSTRAINT fk_kehadiran_pendaftaran FOREIGN KEY (id_pendaftaran)
        REFERENCES pendaftaran(id_pendaftaran)
);

-- Data contoh kehadiran (dicari lewat NIM dan nama kelas; INSERT IGNORE = aman dijalankan ulang)
INSERT IGNORE INTO kehadiran (id_pendaftaran, pertemuan, tanggal, status, keterangan)
SELECT p.id_pendaftaran, 1, '2026-11-10', 'HADIR', NULL
FROM pendaftaran p JOIN peserta ps ON ps.id_peserta = p.id_peserta
JOIN kelas kl ON kl.id_kelas = p.id_kelas
WHERE ps.nim='252001' AND kl.nama_kelas='Java-A';

INSERT IGNORE INTO kehadiran (id_pendaftaran, pertemuan, tanggal, status, keterangan)
SELECT p.id_pendaftaran, 2, '2026-11-17', 'IZIN', 'Ada keperluan keluarga'
FROM pendaftaran p JOIN peserta ps ON ps.id_peserta = p.id_peserta
JOIN kelas kl ON kl.id_kelas = p.id_kelas
WHERE ps.nim='252001' AND kl.nama_kelas='Java-A';

INSERT IGNORE INTO kehadiran (id_pendaftaran, pertemuan, tanggal, status, keterangan)
SELECT p.id_pendaftaran, 1, '2026-11-12', 'HADIR', NULL
FROM pendaftaran p JOIN peserta ps ON ps.id_peserta = p.id_peserta
JOIN kelas kl ON kl.id_kelas = p.id_kelas
WHERE ps.nim='252002' AND kl.nama_kelas='DS-A';

-- Bukti uji (untuk screenshot)
SELECT k.id_kehadiran, ps.nim, ps.nama, kl.nama_kelas, k.pertemuan, k.tanggal, k.status, k.keterangan
FROM kehadiran k
JOIN pendaftaran p ON k.id_pendaftaran = p.id_pendaftaran
JOIN peserta ps ON p.id_peserta = ps.id_peserta
JOIN kelas kl ON p.id_kelas = kl.id_kelas
ORDER BY k.id_kehadiran;
