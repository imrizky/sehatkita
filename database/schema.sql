CREATE DATABASE IF NOT EXISTS sehatkita CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sehatkita;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  privacy_accepted_at DATETIME NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS api_tokens (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) NOT NULL UNIQUE,
  expires_at DATETIME NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX(expires_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS profil_anggota (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  nama VARCHAR(120) NOT NULL,
  hubungan VARCHAR(40) NOT NULL,
  tanggal_lahir DATE NULL,
  jenis_kelamin ENUM('laki_laki','perempuan','lainnya') NULL,
  tinggi_cm DECIMAL(5,2) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX(user_id,nama)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS catatan_berat (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  profile_id BIGINT UNSIGNED NOT NULL,
  berat_kg DECIMAL(5,2) NOT NULL,
  tanggal DATE NOT NULL,
  catatan TEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE,
  INDEX(profile_id,tanggal)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS catatan_tekanan_darah (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  profile_id BIGINT UNSIGNED NOT NULL,
  sistolik SMALLINT UNSIGNED NOT NULL,
  diastolik SMALLINT UNSIGNED NOT NULL,
  nadi SMALLINT UNSIGNED NULL,
  tanggal DATETIME NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE,
  INDEX(profile_id,tanggal)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS catatan_gula_darah (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  profile_id BIGINT UNSIGNED NOT NULL,
  nilai_mgdl DECIMAL(6,2) NOT NULL,
  waktu_ukur ENUM('puasa','sesudah_makan','sewaktu') NOT NULL,
  tanggal DATETIME NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE,
  INDEX(profile_id,tanggal)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS pengingat_obat (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  profile_id BIGINT UNSIGNED NOT NULL,
  nama_obat VARCHAR(150) NOT NULL,
  dosis VARCHAR(100) NOT NULL,
  jam TIME NOT NULL,
  aktif TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE,
  INDEX(profile_id,aktif)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS jurnal_harian (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  profile_id BIGINT UNSIGNED NOT NULL,
  mood VARCHAR(40) NULL,
  jam_tidur DECIMAL(4,1) NULL,
  air_minum_gelas SMALLINT UNSIGNED DEFAULT 0,
  langkah INT UNSIGNED DEFAULT 0,
  catatan TEXT NULL,
  tanggal DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE,
  INDEX(profile_id,tanggal)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS artikel_kesehatan (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  judul VARCHAR(200) NOT NULL,
  isi MEDIUMTEXT NOT NULL,
  kategori VARCHAR(80) NOT NULL,
  kelompok_usia ENUM('anak','remaja','dewasa','lansia','semua') NOT NULL DEFAULT 'semua',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX(kelompok_usia,kategori,created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rentang_normal (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  kelompok_usia ENUM('anak','remaja','dewasa','lansia') NOT NULL,
  parameter VARCHAR(32) NOT NULL,
  kondisi_ukur VARCHAR(32) NOT NULL DEFAULT 'umum',
  min_value DECIMAL(7,2) NULL,
  max_value DECIMAL(7,2) NULL,
  satuan VARCHAR(20) NOT NULL DEFAULT '',
  minimum_normal DECIMAL(7,2) NULL,
  maksimum_normal DECIMAL(7,2) NULL,
  batas_perhatian_bawah DECIMAL(7,2) NULL,
  batas_perhatian_atas DECIMAL(7,2) NULL,
  batas_bahaya_bawah DECIMAL(7,2) NULL,
  batas_bahaya_atas DECIMAL(7,2) NULL,
  keterangan VARCHAR(500) NOT NULL,
  sumber_url VARCHAR(500) NOT NULL,
  UNIQUE KEY uq_rentang(kelompok_usia,parameter,kondisi_ukur)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS konsumsi_obat (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  profile_id BIGINT UNSIGNED NOT NULL,
  pengingat_id BIGINT UNSIGNED NOT NULL,
  diminum_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE,
  FOREIGN KEY(pengingat_id) REFERENCES pengingat_obat(id) ON DELETE CASCADE,
  INDEX(profile_id,diminum_pada)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bmi_for_age_lms (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  jenis_kelamin ENUM('laki_laki','perempuan') NOT NULL,
  umur_bulan DECIMAL(8,5) NOT NULL,
  l_value DECIMAL(12,8) NOT NULL,
  m_value DECIMAL(12,8) NOT NULL,
  s_value DECIMAL(12,8) NOT NULL,
  standar VARCHAR(32) NOT NULL,
  UNIQUE KEY uq_bmi_age(jenis_kelamin,umur_bulan),
  INDEX(umur_bulan)
) ENGINE=InnoDB;
