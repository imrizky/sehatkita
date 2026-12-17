USE sehatkita;

INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Jaga kebiasaan sehat sejak kecil','Ajak anak bermain aktif, makan beragam, dan beristirahat teratur. Tumbuh kembang tiap anak berbeda. Bicarakan kekhawatiran dengan tenaga kesehatan.','Anak','anak'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Jaga kebiasaan sehat sejak kecil');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Keseimbangan untuk remaja','Tidur cukup, bergerak, dan makan teratur membantu kegiatan belajar. Hindari membandingkan bentuk tubuh dengan orang lain.','Remaja','remaja'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Keseimbangan untuk remaja');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Bangun kebiasaan sehat saat dewasa','Jadwalkan pemeriksaan kesehatan sesuai saran tenaga kesehatan. Gerak rutin, tidur cukup, dan makanan beragam mendukung kesehatan jangka panjang.','Dewasa','dewasa'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Bangun kebiasaan sehat saat dewasa');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Piring makan seimbang','Isi piring dengan sayur dan buah, sumber protein, serta makanan pokok secukupnya. Variasikan bahan pangan setiap hari.','Nutrisi','dewasa'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Piring makan seimbang');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Aktif di usia lanjut','Pilih kegiatan gerak yang aman dan sesuai kemampuan. Bila memiliki keluhan atau kondisi kesehatan, minta saran tenaga kesehatan.','Lansia','lansia'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Aktif di usia lanjut');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Cukup minum air','Kebutuhan cairan berbeda untuk setiap orang. Minumlah berkala dan sesuaikan dengan aktivitas, cuaca, serta kondisi kesehatan.','Kebiasaan sehat','semua'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Cukup minum air');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Pentingnya tidur berkualitas','Jadwal tidur yang konsisten dan lingkungan yang nyaman mendukung istirahat berkualitas. Konsultasikan gangguan tidur berkepanjangan.','Tidur','semua'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Pentingnya tidur berkualitas');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Memantau tekanan darah','Ukur tekanan darah saat tubuh tenang dan catat hasil beserta waktunya. Angka tunggal bukan diagnosis. Bicarakan hasil yang mengkhawatirkan dengan tenaga kesehatan.','Pencegahan','semua'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Memantau tekanan darah');
INSERT INTO artikel_kesehatan(judul,isi,kategori,kelompok_usia)
SELECT 'Kenali gula darah','Waktu pemeriksaan memengaruhi arti hasil. Pemeriksaan rumahan tidak sama dengan pemeriksaan laboratorium dan tidak menetapkan diagnosis.','Pencegahan','semua'
WHERE NOT EXISTS(SELECT 1 FROM artikel_kesehatan WHERE judul='Kenali gula darah');

INSERT INTO rentang_normal(kelompok_usia,parameter,kondisi_ukur,minimum_normal,maksimum_normal,batas_perhatian_bawah,batas_perhatian_atas,batas_bahaya_bawah,batas_bahaya_atas,keterangan,sumber_url) VALUES
('dewasa','sistolik','umum',90,119,90,179,NULL,180,'Rentang pembanding edukasi tekanan darah dewasa; angka ≥180 mmHg perlu perhatian medis segera, terutama bila ada gejala.','https://www.heart.org/en/health-topics/high-blood-pressure/understanding-blood-pressure-readings'),
('dewasa','diastolik','umum',60,79,60,119,NULL,120,'Rentang pembanding edukasi tekanan darah dewasa; angka ≥120 mmHg perlu perhatian medis segera, terutama bila ada gejala.','https://www.heart.org/en/health-topics/high-blood-pressure/understanding-blood-pressure-readings'),
('lansia','sistolik','umum',90,119,90,179,NULL,180,'Menggunakan pembanding dewasa; sasaran lansia dapat berbeda menurut kondisi dan obat. Diskusikan hasil dengan tenaga kesehatan.','https://www.heart.org/en/health-topics/high-blood-pressure/understanding-blood-pressure-readings'),
('lansia','diastolik','umum',60,79,60,119,NULL,120,'Menggunakan pembanding dewasa; sasaran lansia dapat berbeda menurut kondisi dan obat. Diskusikan hasil dengan tenaga kesehatan.','https://www.heart.org/en/health-topics/high-blood-pressure/understanding-blood-pressure-readings'),
('anak','sistolik','umum',NULL,NULL,NULL,NULL,NULL,NULL,'Tidak ada satu rentang angka yang aman untuk semua anak. Penilaian memerlukan usia, jenis kelamin, tinggi badan dan tabel persentil klinis.','https://www.heart.org/en/health-topics/high-blood-pressure/know-your-risk-factors-for-high-blood-pressure/high-blood-pressure-in-children'),
('anak','diastolik','umum',NULL,NULL,NULL,NULL,NULL,NULL,'Tidak ada satu rentang angka yang aman untuk semua anak. Penilaian memerlukan usia, jenis kelamin, tinggi badan dan tabel persentil klinis.','https://www.heart.org/en/health-topics/high-blood-pressure/know-your-risk-factors-for-high-blood-pressure/high-blood-pressure-in-children'),
('remaja','sistolik','umum',NULL,NULL,NULL,NULL,NULL,NULL,'Penilaian anak/remaja membutuhkan usia, jenis kelamin, tinggi badan dan panduan klinis. Aplikasi tidak menebak status dari angka saja.','https://www.heart.org/en/health-topics/high-blood-pressure/know-your-risk-factors-for-high-blood-pressure/high-blood-pressure-in-children'),
('remaja','diastolik','umum',NULL,NULL,NULL,NULL,NULL,NULL,'Penilaian anak/remaja membutuhkan usia, jenis kelamin, tinggi badan dan panduan klinis. Aplikasi tidak menebak status dari angka saja.','https://www.heart.org/en/health-topics/high-blood-pressure/know-your-risk-factors-for-high-blood-pressure/high-blood-pressure-in-children'),
('anak','gula_puasa','puasa',70,99,70,125,54,300,'Angka laboratorium puasa sebagai informasi umum, bukan sasaran pengobatan anak. Hasil anak perlu dibahas dengan orang tua dan tenaga kesehatan.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('remaja','gula_puasa','puasa',70,99,70,125,54,300,'Angka laboratorium puasa sebagai informasi umum, bukan sasaran pengobatan remaja. Hasil perlu dinilai tenaga kesehatan.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('dewasa','gula_puasa','puasa',70,99,70,125,54,300,'Pembanding pemeriksaan laboratorium puasa: ≤99 mg/dL. Rentang 100–125 perlu dibahas dan ≥126 perlu dinilai tenaga kesehatan. Alat rumah bukan diagnosis.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('lansia','gula_puasa','puasa',70,99,70,125,54,300,'Pembanding laboratorium dewasa; sasaran lansia dengan diabetes dapat berbeda. Hasil alat rumah bukan diagnosis.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('anak','gula_sesudah_makan','sesudah_makan',70,139,70,199,54,300,'Nilai pembanding tes toleransi glukosa 2 jam di laboratorium; hasil setelah makan biasa tidak dapat dibandingkan langsung.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('remaja','gula_sesudah_makan','sesudah_makan',70,139,70,199,54,300,'Nilai pembanding tes toleransi glukosa 2 jam di laboratorium; hasil setelah makan biasa tidak dapat dibandingkan langsung.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('dewasa','gula_sesudah_makan','sesudah_makan',70,139,70,199,54,300,'Nilai pembanding tes toleransi glukosa 2 jam di laboratorium; hasil setelah makan biasa tidak dapat dibandingkan langsung.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('lansia','gula_sesudah_makan','sesudah_makan',70,139,70,199,54,300,'Nilai pembanding tes toleransi glukosa 2 jam di laboratorium; hasil setelah makan biasa tidak dapat dibandingkan langsung.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('anak','gula_sewaktu','sewaktu',70,NULL,70,NULL,54,300,'Pemeriksaan sewaktu perlu ditafsirkan bersama gejala dan arahan klinisi; satu angka alat rumah bukan diagnosis.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('remaja','gula_sewaktu','sewaktu',70,NULL,70,NULL,54,300,'Pemeriksaan sewaktu perlu ditafsirkan bersama gejala dan arahan klinisi; satu angka alat rumah bukan diagnosis.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('dewasa','gula_sewaktu','sewaktu',70,NULL,70,NULL,54,300,'Pemeriksaan sewaktu perlu ditafsirkan bersama gejala dan arahan klinisi; satu angka alat rumah bukan diagnosis.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis'),
('lansia','gula_sewaktu','sewaktu',70,NULL,70,NULL,54,300,'Pemeriksaan sewaktu perlu ditafsirkan bersama gejala dan arahan klinisi; satu angka alat rumah bukan diagnosis.','https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis')
ON DUPLICATE KEY UPDATE minimum_normal=VALUES(minimum_normal),maksimum_normal=VALUES(maksimum_normal),batas_perhatian_bawah=VALUES(batas_perhatian_bawah),batas_perhatian_atas=VALUES(batas_perhatian_atas),batas_bahaya_bawah=VALUES(batas_bahaya_bawah),batas_bahaya_atas=VALUES(batas_bahaya_atas),keterangan=VALUES(keterangan),sumber_url=VALUES(sumber_url);

UPDATE rentang_normal SET min_value=minimum_normal,max_value=maksimum_normal,
  satuan=CASE WHEN parameter IN ('sistolik','diastolik') THEN 'mmHg' WHEN parameter LIKE 'gula_%' THEN 'mg/dL' ELSE '' END;
