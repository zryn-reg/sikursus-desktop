-- OPSIONAL. Aplikasi sudah menambah kolom ini otomatis saat Profil dibuka.
-- Jalankan hanya kalau mau membuatnya manual lewat phpMyAdmin.
-- Kalau muncul "Duplicate column name", artinya kolom sudah ada: abaikan.
USE db_sikursus;

ALTER TABLE users
    ADD COLUMN nama_lengkap VARCHAR(100) NULL,
    ADD COLUMN email VARCHAR(120) NULL,
    ADD COLUMN no_hp VARCHAR(25) NULL,
    ADD COLUMN foto_profil LONGBLOB NULL;

-- Cek hasil (untuk screenshot bukti): hash password harus BERUBAH setelah ganti password
SELECT id_user, username, role, nama_lengkap, email, no_hp,
       (foto_profil IS NOT NULL) AS ada_foto,
       LEFT(password_hash, 25) AS awal_hash
FROM users;
