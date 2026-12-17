<?php
declare(strict_types=1);

$cfg = require __DIR__ . '/../backend/config.php';
$pdo = new PDO('mysql:host='.$cfg['db']['host'].';dbname='.$cfg['db']['name'].';charset=utf8mb4', $cfg['db']['user'], $cfg['db']['password'], [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
$statements = static function(string $sql): array {
    $parts=[]; $current=''; $quoted=false; $n=strlen($sql);
    for($i=0;$i<$n;$i++){$c=$sql[$i];if($c==="'"&&($i+1>=$n||$sql[$i+1]!=="'"))$quoted=!$quoted;if($c===';'&&!$quoted){if(trim($current)!=='')$parts[]=trim($current);$current='';}else{$current.=$c;if($c==="'"&&$quoted&&$i+1<$n&&$sql[$i+1]==="'"){$current.=$sql[++$i];}}}
    if(trim($current)!=='')$parts[]=trim($current);return $parts;
};

// Ensure new reference/profile tables exist. Existing record tables are migrated below.
foreach ($statements(file_get_contents(__DIR__.'/schema.sql')) as $sql) $pdo->exec($sql);
$rangeColumns=['min_value'=>'DECIMAL(7,2) NULL','max_value'=>'DECIMAL(7,2) NULL','satuan'=>"VARCHAR(20) NOT NULL DEFAULT ''"];
foreach($rangeColumns as $column=>$definition){$q=$pdo->prepare('SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=\'rentang_normal\' AND COLUMN_NAME=?');$q->execute([$column]);if(!(int)$q->fetchColumn())$pdo->exec("ALTER TABLE rentang_normal ADD `$column` $definition");}

$hasColumn = static function(string $table, string $column) use ($pdo): bool {
    $q=$pdo->prepare('SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=? AND COLUMN_NAME=?');
    $q->execute([$table,$column]); return (bool)$q->fetchColumn();
};

if (!$hasColumn('users','privacy_accepted_at')) {
    $pdo->exec('ALTER TABLE users ADD privacy_accepted_at DATETIME NULL');
    $pdo->exec('UPDATE users SET privacy_accepted_at=created_at WHERE privacy_accepted_at IS NULL');
    $pdo->exec('ALTER TABLE users MODIFY privacy_accepted_at DATETIME NOT NULL');
}

$pdo->exec("INSERT INTO profil_anggota(user_id,nama,hubungan,tanggal_lahir,jenis_kelamin,tinggi_cm)
 SELECT u.id,u.nama,'Diri sendiri',u.tanggal_lahir,u.jenis_kelamin,u.tinggi_cm FROM users u
 WHERE NOT EXISTS (SELECT 1 FROM profil_anggota p WHERE p.user_id=u.id)");
$pdo->exec('ALTER TABLE profil_anggota MODIFY tanggal_lahir DATE NULL, MODIFY jenis_kelamin ENUM(\'laki_laki\',\'perempuan\',\'lainnya\') NULL');

foreach (['catatan_berat','catatan_tekanan_darah','catatan_gula_darah','pengingat_obat','jurnal_harian'] as $table) {
    if (!$hasColumn($table,'user_id')) continue; // already migrated
    if (!$hasColumn($table,'profile_id')) $pdo->exec("ALTER TABLE `$table` ADD profile_id BIGINT UNSIGNED NULL");
    $pdo->exec("UPDATE `$table` t JOIN profil_anggota p ON p.user_id=t.user_id AND p.hubungan='Diri sendiri' SET t.profile_id=p.id WHERE t.profile_id IS NULL");

    $fk=$pdo->prepare('SELECT DISTINCT CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=? AND COLUMN_NAME=\'user_id\' AND REFERENCED_TABLE_NAME IS NOT NULL');
    $fk->execute([$table]); foreach($fk->fetchAll(PDO::FETCH_COLUMN) as $name) $pdo->exec("ALTER TABLE `$table` DROP FOREIGN KEY `$name`");
    $idx=$pdo->prepare('SELECT DISTINCT INDEX_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=? AND COLUMN_NAME=\'user_id\' AND INDEX_NAME<>\'PRIMARY\'');
    $idx->execute([$table]); foreach($idx->fetchAll(PDO::FETCH_COLUMN) as $name) $pdo->exec("ALTER TABLE `$table` DROP INDEX `$name`");
    $pdo->exec("ALTER TABLE `$table` MODIFY profile_id BIGINT UNSIGNED NOT NULL, DROP COLUMN user_id, ADD INDEX `idx_{$table}_profile_date` (profile_id, ".($table==='pengingat_obat'?'aktif':'tanggal')."), ADD CONSTRAINT `fk_{$table}_profile` FOREIGN KEY(profile_id) REFERENCES profil_anggota(id) ON DELETE CASCADE");
}

if (!$hasColumn('artikel_kesehatan','kelompok_usia')) $pdo->exec("ALTER TABLE artikel_kesehatan ADD kelompok_usia ENUM('anak','remaja','dewasa','lansia','semua') NOT NULL DEFAULT 'semua', ADD INDEX(kelompok_usia,kategori,created_at)");
$pdo->exec("UPDATE artikel_kesehatan SET kelompok_usia=CASE kategori WHEN 'Anak' THEN 'anak' WHEN 'Remaja' THEN 'remaja' WHEN 'Dewasa' THEN 'dewasa' WHEN 'Lansia' THEN 'lansia' ELSE kelompok_usia END");

$csvPath=__DIR__.'/who_bmi_lms.csv';
if (!is_file($csvPath)) throw new RuntimeException('who_bmi_lms.csv tidak ditemukan.');
$insert=$pdo->prepare('INSERT INTO bmi_for_age_lms(jenis_kelamin,umur_bulan,l_value,m_value,s_value,standar) VALUES(?,?,?,?,?,?) ON DUPLICATE KEY UPDATE l_value=VALUES(l_value),m_value=VALUES(m_value),s_value=VALUES(s_value)');
$fh=fopen($csvPath,'rb'); fgetcsv($fh); $count=0;
while(($row=fgetcsv($fh))!==false){if(count($row)<5)continue;$insert->execute([$row[0],$row[1],$row[2],$row[3],$row[4],(float)$row[1]<60?'WHO 2006':'WHO 2007']);$count++;}
fclose($fh);

foreach ($statements(file_get_contents(__DIR__.'/seed.sql')) as $sql) $pdo->exec($sql);
echo "Migrasi keluarga selesai. Data BMI WHO LMS: {$count} baris.".PHP_EOL;
