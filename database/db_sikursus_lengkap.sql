-- ============================================================
-- DATABASE LENGKAP SIKURSUS (db_sikursus) - untuk laptop baru
-- Cara pakai:
--   1. Nyalakan Laragon (Start All), buka phpMyAdmin
--   2. Klik tab "SQL" (JANGAN pilih database dulu), tempel semua isi file ini, klik Go
--      atau tab "Import" > pilih file ini > Go
-- Isi: tabel users, peserta, instruktur, kursus, kelas, pendaftaran, pembayaran
--      + data contoh + akun login:
--        admin    / Admin@123
--        operator / Operator@123
-- Aman dijalankan ulang (tidak menimpa data yang sudah ada).
-- CATATAN: data peserta buatanmu sendiri di laptop lama TIDAK ikut,
--          karena itu ada di database laptop lama.
-- ============================================================
CREATE DATABASE IF NOT EXISTS db_sikursus
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE db_sikursus;

-- ---------- 1. Tabel users (login + profil) ----------
CREATE TABLE IF NOT EXISTS users (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('ADMIN','OPERATOR') NOT NULL DEFAULT 'OPERATOR',
    aktif BOOLEAN NOT NULL DEFAULT TRUE,
    nama_lengkap VARCHAR(100) NULL,
    email VARCHAR(120) NULL,
    no_hp VARCHAR(25) NULL,
    foto_profil LONGBLOB NULL
);

-- ---------- 2. Tabel peserta ----------
CREATE TABLE IF NOT EXISTS peserta (
    id_peserta INT AUTO_INCREMENT PRIMARY KEY,
    nim VARCHAR(30) NOT NULL UNIQUE,
    nama VARCHAR(100) NOT NULL,
    jenis_kelamin ENUM('L','P') NOT NULL,
    prodi VARCHAR(100) NOT NULL,
    no_hp VARCHAR(25),
    email VARCHAR(120)
);

-- ---------- 3. Tabel instruktur, kursus, kelas, pendaftaran, pembayaran ----------
CREATE TABLE IF NOT EXISTS instruktur (
    id_instruktur INT AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    keahlian VARCHAR(120) NOT NULL,
    no_hp VARCHAR(25),
    email VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS kursus (
    id_kursus INT AUTO_INCREMENT PRIMARY KEY,
    kode_kursus VARCHAR(20) NOT NULL UNIQUE,
    nama_kursus VARCHAR(120) NOT NULL,
    level ENUM('BASIC','INTERMEDIATE','ADVANCED') NOT NULL,
    biaya DECIMAL(12,2) NOT NULL CHECK (biaya >= 0)
);

CREATE TABLE IF NOT EXISTS kelas (
    id_kelas INT AUTO_INCREMENT PRIMARY KEY,
    id_kursus INT NOT NULL,
    id_instruktur INT NOT NULL,
    nama_kelas VARCHAR(100) NOT NULL,
    tanggal_mulai DATE NOT NULL,
    kapasitas INT NOT NULL DEFAULT 20,
    FOREIGN KEY (id_kursus) REFERENCES kursus(id_kursus),
    FOREIGN KEY (id_instruktur) REFERENCES instruktur(id_instruktur)
);

CREATE TABLE IF NOT EXISTS pendaftaran (
    id_pendaftaran INT AUTO_INCREMENT PRIMARY KEY,
    id_peserta INT NOT NULL,
    id_kelas INT NOT NULL,
    tanggal_daftar DATE NOT NULL,
    status ENUM('DAFTAR','AKTIF','SELESAI','BATAL') NOT NULL DEFAULT 'DAFTAR',
    UNIQUE KEY uk_peserta_kelas (id_peserta, id_kelas),
    FOREIGN KEY (id_peserta) REFERENCES peserta(id_peserta),
    FOREIGN KEY (id_kelas) REFERENCES kelas(id_kelas)
);

CREATE TABLE IF NOT EXISTS pembayaran (
    id_pembayaran INT AUTO_INCREMENT PRIMARY KEY,
    id_pendaftaran INT NOT NULL,
    tanggal_bayar DATE NOT NULL,
    nominal DECIMAL(12,2) NOT NULL CHECK (nominal > 0),
    metode ENUM('TUNAI','TRANSFER','QRIS') NOT NULL,
    status ENUM('MENUNGGU','LUNAS','BATAL') NOT NULL DEFAULT 'MENUNGGU',
    FOREIGN KEY (id_pendaftaran) REFERENCES pendaftaran(id_pendaftaran)
);

-- ---------- 3b. Tabel kehadiran (UAS III) ----------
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

-- ---------- 4. Data contoh ----------
-- Peserta: kalau NIM 252001/252002 sudah ada, dipakai ulang (nim UNIQUE).
INSERT IGNORE INTO peserta (nim,nama,jenis_kelamin,prodi,no_hp,email) VALUES
('252001','Ahmad Fauzan','L','Informatika','081234567801','ahmad@example.test'),
('252002','Siti Rahmah','P','Informatika','081234567802','siti@example.test');

INSERT INTO instruktur (nama,keahlian,no_hp,email)
SELECT 'Dina Pratama','Java Desktop','081211110001','dina@example.test' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM instruktur WHERE nama='Dina Pratama');

INSERT INTO instruktur (nama,keahlian,no_hp,email)
SELECT 'Rizal Maulana','Data Science','081211110002','rizal@example.test' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM instruktur WHERE nama='Rizal Maulana');

INSERT IGNORE INTO kursus (kode_kursus,nama_kursus,level,biaya) VALUES
('JAVA-BSC','Java Desktop Fundamental','BASIC',500000),
('DS-BSC','Data Science Fundamental','BASIC',650000);

INSERT INTO kelas (id_kursus,id_instruktur,nama_kelas,tanggal_mulai,kapasitas)
SELECT k.id_kursus, i.id_instruktur, 'Java-A', '2026-11-10', 25
FROM kursus k JOIN instruktur i ON i.nama='Dina Pratama'
WHERE k.kode_kursus='JAVA-BSC'
  AND NOT EXISTS (SELECT 1 FROM kelas WHERE nama_kelas='Java-A');

INSERT INTO kelas (id_kursus,id_instruktur,nama_kelas,tanggal_mulai,kapasitas)
SELECT k.id_kursus, i.id_instruktur, 'DS-A', '2026-11-12', 20
FROM kursus k JOIN instruktur i ON i.nama='Rizal Maulana'
WHERE k.kode_kursus='DS-BSC'
  AND NOT EXISTS (SELECT 1 FROM kelas WHERE nama_kelas='DS-A');

-- Pendaftaran dicari lewat NIM dan nama kelas, jadi tidak bergantung ID peserta.
INSERT IGNORE INTO pendaftaran (id_peserta,id_kelas,tanggal_daftar,status)
SELECT ps.id_peserta, kl.id_kelas, '2026-11-01', 'AKTIF'
FROM peserta ps JOIN kelas kl ON kl.nama_kelas='Java-A'
WHERE ps.nim='252001';

INSERT IGNORE INTO pendaftaran (id_peserta,id_kelas,tanggal_daftar,status)
SELECT ps.id_peserta, kl.id_kelas, '2026-11-02', 'AKTIF'
FROM peserta ps JOIN kelas kl ON kl.nama_kelas='DS-A'
WHERE ps.nim='252002';

INSERT INTO pembayaran (id_pendaftaran,tanggal_bayar,nominal,metode,status)
SELECT p.id_pendaftaran, '2026-11-03', 500000, 'TRANSFER', 'LUNAS'
FROM pendaftaran p
JOIN peserta ps ON ps.id_peserta = p.id_peserta
JOIN kelas kl ON kl.id_kelas = p.id_kelas
WHERE ps.nim='252001' AND kl.nama_kelas='Java-A'
  AND NOT EXISTS (SELECT 1 FROM pembayaran pb WHERE pb.id_pendaftaran = p.id_pendaftaran);

INSERT INTO pembayaran (id_pendaftaran,tanggal_bayar,nominal,metode,status)
SELECT p.id_pendaftaran, '2026-11-04', 650000, 'QRIS', 'LUNAS'
FROM pendaftaran p
JOIN peserta ps ON ps.id_peserta = p.id_peserta
JOIN kelas kl ON kl.id_kelas = p.id_kelas
WHERE ps.nim='252002' AND kl.nama_kelas='DS-A'
  AND NOT EXISTS (SELECT 1 FROM pembayaran pb WHERE pb.id_pendaftaran = p.id_pendaftaran);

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

-- ---------- 5. Cek hasil: semua angka harus >= 2 ----------
SELECT
    (SELECT COUNT(*) FROM peserta)     AS jumlah_peserta,
    (SELECT COUNT(*) FROM instruktur)  AS jumlah_instruktur,
    (SELECT COUNT(*) FROM kursus)      AS jumlah_kursus,
    (SELECT COUNT(*) FROM kelas)       AS jumlah_kelas,
    (SELECT COUNT(*) FROM pendaftaran) AS jumlah_pendaftaran,
    (SELECT COUNT(*) FROM pembayaran)  AS jumlah_pembayaran,
    (SELECT COUNT(*) FROM kehadiran)   AS jumlah_kehadiran;

-- ---------- Akun login (password sudah di-hash, sama seperti hasil UserSeeder) ----------
INSERT IGNORE INTO users (username, password_hash, role, aktif) VALUES
('admin',    '120000:rlyX1jNq5gpOaDQ/f0RKLA==:WHW9W0twvJcsTay1iB/7vwcyIvyew6GPez6IFFYy5iY=', 'ADMIN', 1),
('operator', '120000:6nXYdLMdpyPSDVlOD2j0xQ==:uun/tCiBqAKuw2UM3rcCyXeEZb49fprSGBqzYA4/eGg=', 'OPERATOR', 1);
