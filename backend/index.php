<?php
declare(strict_types=1);
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Profil-Id');
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }
$config=require __DIR__.'/config.php';
function respond(bool $ok,string $message,mixed $data=null,int $status=200): never { http_response_code($status); echo json_encode(['success'=>$ok,'message'=>$message,'data'=>$data],JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES); exit; }
function input(): array { $v=json_decode(file_get_contents('php://input'),true); return is_array($v)?$v:[]; }
function need(array $d,array $keys): void { foreach($keys as $k) if(!isset($d[$k])||$d[$k]==='') respond(false,"Bagian $k wajib diisi.",null,422); }
function ageYears(?string $date): ?int { if(!$date)return null; return (new DateTimeImmutable($date))->diff(new DateTimeImmutable('today'))->y; }
function ageGroup(?int $age): string { if($age===null)return 'belum_diketahui'; return $age<13?'anak':($age<18?'remaja':($age>=60?'lansia':'dewasa')); }
function validBirthDate(mixed $value): bool { if(!is_string($value))return false;$date=DateTimeImmutable::createFromFormat('!Y-m-d',$value);return $date!==false&&$date->format('Y-m-d')===$value&&$value<=date('Y-m-d'); }
function bmiResult(PDO $pdo,array $member,?array $weight): array {
 if(!$weight||empty($member['tinggi_cm'])||$member['tanggal_lahir']===null)return ['bmi'=>null,'bmi_status'=>null,'bmi_zscore'=>null,'bmi_note'=>'Lengkapi tanggal lahir, tinggi, dan catatan berat untuk melihat ringkasan.'];
 $h=(float)$member['tinggi_cm']/100;$kg=(float)$weight['berat_kg'];if($h<=0||$kg<=0)return ['bmi'=>null,'bmi_status'=>null,'bmi_zscore'=>null,'bmi_note'=>'Data tinggi atau berat belum dapat digunakan.'];$bmi=round($kg/($h*$h),1);$age=ageYears($member['tanggal_lahir']);
 if($age!==null&&$age<18&&!in_array($member['jenis_kelamin'],['laki_laki','perempuan'],true))return ['bmi'=>$bmi,'bmi_status'=>'Perlu penilaian','bmi_zscore'=>null,'bmi_note'=>'Rujukan pertumbuhan WHO membutuhkan jenis kelamin dan usia yang lengkap. Diskusikan dengan tenaga kesehatan.'];
 if($age!==null&&$age<18&&in_array($member['jenis_kelamin'],['laki_laki','perempuan'],true)){
  $months=(new DateTimeImmutable($member['tanggal_lahir']))->diff(new DateTimeImmutable('today'))->days/30.4375;
  $q=$pdo->prepare('SELECT umur_bulan,l_value,m_value,s_value FROM bmi_for_age_lms WHERE jenis_kelamin=? ORDER BY ABS(umur_bulan-?) LIMIT 2');$q->execute([$member['jenis_kelamin'],$months]);$rows=$q->fetchAll();
  if(count($rows)<1)return ['bmi'=>$bmi,'bmi_status'=>'Perlu penilaian','bmi_zscore'=>null,'bmi_note'=>'Belum ada data rujukan untuk usia ini. Bicarakan dengan tenaga kesehatan.'];
  // WHO LMS z-score, interpolating between adjacent official monthly/day tables.
  $q=$pdo->prepare('SELECT umur_bulan,l_value,m_value,s_value FROM bmi_for_age_lms WHERE jenis_kelamin=? AND umur_bulan<=? ORDER BY umur_bulan DESC LIMIT 1');$q->execute([$member['jenis_kelamin'],$months]);$lo=$q->fetch();
  $q=$pdo->prepare('SELECT umur_bulan,l_value,m_value,s_value FROM bmi_for_age_lms WHERE jenis_kelamin=? AND umur_bulan>=? ORDER BY umur_bulan ASC LIMIT 1');$q->execute([$member['jenis_kelamin'],$months]);$hi=$q->fetch();
  if(!$lo||!$hi)return ['bmi'=>$bmi,'bmi_status'=>'Perlu penilaian','bmi_zscore'=>null,'bmi_note'=>'Usia di luar rentang tabel WHO yang tersedia.'];
  $ratio=(float)$hi['umur_bulan']==(float)$lo['umur_bulan']?0:($months-(float)$lo['umur_bulan'])/((float)$hi['umur_bulan']-(float)$lo['umur_bulan']);$L=(float)$lo['l_value']+(((float)$hi['l_value']-(float)$lo['l_value'])*$ratio);$M=(float)$lo['m_value']+(((float)$hi['m_value']-(float)$lo['m_value'])*$ratio);$S=(float)$lo['s_value']+(((float)$hi['s_value']-(float)$lo['s_value'])*$ratio);$z=$L==0?log($bmi/$M)/$S:(pow($bmi/$M,$L)-1)/($L*$S);$z=round($z,2);
  if($age<5)$status=$z>3?'Di atas rentang rujukan':($z>2?'Perlu perhatian':($z>1?'Pantau pertumbuhan':($z< -3?'Di bawah rentang rujukan':($z< -2?'Perlu perhatian':'Dalam rentang rujukan'))));
  else $status=$z>2?'Di atas rentang rujukan':($z>1?'Perlu perhatian':($z< -3?'Di bawah rentang rujukan':($z< -2?'Perlu perhatian':'Dalam rentang rujukan')));
  return ['bmi'=>$bmi,'bmi_status'=>$status,'bmi_zscore'=>$z,'bmi_note'=>'Perkiraan berdasarkan rujukan pertumbuhan WHO. Ini bukan diagnosis; tenaga kesehatan menilai pertumbuhan anak dari pengukuran berkala.'];
 }
 $status=$bmi<18.5?'Di bawah rentang rujukan':($bmi<25?'Dalam rentang rujukan':($bmi<30?'Perlu perhatian':'Di atas rentang rujukan'));
 return ['bmi'=>$bmi,'bmi_status'=>$status,'bmi_zscore'=>null,'bmi_note'=>$age!==null&&$age>=60?'Pembanding umum dewasa; sasaran lansia dapat disesuaikan kondisi kesehatan.':'Pembanding BMI dewasa untuk edukasi, bukan diagnosis.'];
}
function rangeStatus(PDO $pdo,array $member,string $parameter,float $value,string $condition='umum'): array {
 $age=ageYears($member['tanggal_lahir']??null);if($age===null)return ['label'=>'Perlu data usia','level'=>'info','pesan'=>'Isi tanggal lahir anggota agar hasil dapat dibandingkan dengan rentang usia yang sesuai.','sumber_url'=>null];$group=ageGroup($age);$q=$pdo->prepare('SELECT * FROM rentang_normal WHERE kelompok_usia=? AND parameter=? AND kondisi_ukur=?');$q->execute([$group,$parameter,$condition]);$r=$q->fetch();
 if(!$r)return ['label'=>'Perlu penilaian','level'=>'info','pesan'=>'Rentang pembanding belum tersedia.','sumber_url'=>null];
 if(in_array($parameter,['sistolik','diastolik'],true)&&in_array($group,['anak','remaja'],true))return ['label'=>'Perlu penilaian','level'=>'info','pesan'=>$r['keterangan'],'sumber_url'=>$r['sumber_url']];
 $dangerLow=$r['batas_bahaya_bawah']!==null&&$value<(float)$r['batas_bahaya_bawah'];$dangerHigh=$r['batas_bahaya_atas']!==null&&$value>(float)$r['batas_bahaya_atas'];
 if($dangerLow||$dangerHigh)return ['label'=>'Perlu bantuan segera','level'=>'danger','pesan'=>$parameter==='gula_puasa'||str_starts_with($parameter,'gula_')?'Ulangi pengukuran. Jika nilai sangat rendah/tinggi berulang atau badan terasa tidak sehat, segera hubungi tenaga medis.':'Ulangi setelah duduk tenang. Jika tetap sangat tinggi atau ada nyeri dada, sesak, lemah/kebas, gangguan penglihatan atau bicara, segera cari bantuan darurat.','sumber_url'=>$r['sumber_url']];
 $min=$r['minimum_normal'];$max=$r['maksimum_normal'];$isNormal=($min===null||$value>=(float)$min)&&($max===null||$value<=(float)$max);
 if($isNormal)return ['label'=>'Dalam rentang pembanding','level'=>'normal','pesan'=>$r['keterangan'],'sumber_url'=>$r['sumber_url']];
 return ['label'=>'Perlu perhatian','level'=>'attention','pesan'=>$r['keterangan'],'sumber_url'=>$r['sumber_url']];
}
try{$pdo=new PDO('mysql:host='.$config['db']['host'].';dbname='.$config['db']['name'].';charset='.$config['db']['charset'],$config['db']['user'],$config['db']['password'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC]);}
catch(Throwable $e){error_log($e->getMessage());respond(false,'Database belum tersedia. Periksa konfigurasi.',null,500);}
$method=$_SERVER['REQUEST_METHOD'];$path=trim(parse_url($_SERVER['REQUEST_URI'],PHP_URL_PATH)??'','/');$base=trim(dirname($_SERVER['SCRIPT_NAME']??''),'/');if($base!==''&&str_starts_with($path,$base))$path=trim(substr($path,strlen($base)),'/');$parts=explode('/',$path);if(($parts[0]??'')==='index.php')array_shift($parts);$route=$parts[0]??'';$id=isset($parts[1])?(int)$parts[1]:0;$data=input();
try{
 if($route===''||$route==='api')respond(true,'SehatKita API siap',['version'=>'1.1.0']);
 if($route==='register'&&$method==='POST'){
  need($data,['nama','email','password','tanggal_lahir','jenis_kelamin','privacy_accepted']);
  if(!filter_var($data['email'],FILTER_VALIDATE_EMAIL)||strlen($data['password'])<8)respond(false,'Email tidak valid atau kata sandi kurang dari 8 karakter.',null,422);
  if($data['privacy_accepted']!==true)respond(false,'Persetujuan privasi diperlukan untuk membuat akun.',null,422);
  if(!validBirthDate($data['tanggal_lahir']))respond(false,'Tanggal lahir tidak valid.',null,422);
  $age=ageYears($data['tanggal_lahir']);if($age===null||$age<13)respond(false,'Pengguna di bawah 13 tahun tidak dapat membuat akun sendiri. Orang tua dapat membuat profil anak dari akun mereka.',null,422);
  $pdo->beginTransaction();$q=$pdo->prepare('INSERT INTO users(nama,email,password_hash,privacy_accepted_at) VALUES(?,?,?,NOW())');$q->execute([trim($data['nama']),strtolower($data['email']),password_hash($data['password'],PASSWORD_DEFAULT)]);$uid=(int)$pdo->lastInsertId();$q=$pdo->prepare('INSERT INTO profil_anggota(user_id,nama,hubungan,tanggal_lahir,jenis_kelamin,tinggi_cm) VALUES(?,?,?,?,?,?)');$q->execute([$uid,trim($data['nama']),'Diri sendiri',$data['tanggal_lahir'],$data['jenis_kelamin'],$data['tinggi_cm']??null]);$pdo->commit();respond(true,'Akun berhasil dibuat. Profil keluarga utama sudah disiapkan.',['id'=>$uid],201);
 }
 if($route==='login'&&$method==='POST'){
  need($data,['email','password']);$q=$pdo->prepare('SELECT * FROM users WHERE email=?');$q->execute([strtolower($data['email'])]);$u=$q->fetch();if(!$u||!password_verify($data['password'],$u['password_hash']))respond(false,'Email atau kata sandi salah.',null,401);
  $token=bin2hex(random_bytes(32));$q=$pdo->prepare('INSERT INTO api_tokens(user_id,token_hash,expires_at) VALUES(?,?,DATE_ADD(NOW(),INTERVAL ? DAY))');$q->execute([$u['id'],hash('sha256',$token),(int)$config['token_ttl_days']]);unset($u['password_hash']);$u['privacy_accepted_at']=$u['privacy_accepted_at']??null;respond(true,'Login berhasil',['token'=>$token,'user'=>$u]);
 }
 $auth=$_SERVER['HTTP_AUTHORIZATION']??($_SERVER['REDIRECT_HTTP_AUTHORIZATION']??'');
if($auth===''&&function_exists('getallheaders')){foreach(getallheaders() as $name=>$value){if(strcasecmp($name,'Authorization')===0){$auth=$value;break;}}}
if(!preg_match('/^Bearer\s+(.+)$/i',$auth,$m))respond(false,'Token autentikasi diperlukan.',null,401);
 $tokenHash=hash('sha256',$m[1]);$q=$pdo->prepare('SELECT u.* FROM api_tokens t JOIN users u ON u.id=t.user_id WHERE t.token_hash=? AND t.expires_at>NOW()');$q->execute([$tokenHash]);$user=$q->fetch();if(!$user)respond(false,'Token tidak valid atau kedaluwarsa. Silakan masuk kembali.',null,401);$uid=(int)$user['id'];$passwordHash=$user['password_hash'];unset($user['password_hash']);
 if($route==='logout'&&$method==='POST'){$pdo->prepare('DELETE FROM api_tokens WHERE token_hash=?')->execute([$tokenHash]);respond(true,'Anda telah keluar.');}
 $requested=(int)($_SERVER['HTTP_X_PROFIL_ID']??($_GET['profil_id']??0));if($requested){$q=$pdo->prepare('SELECT * FROM profil_anggota WHERE id=? AND user_id=?');$q->execute([$requested,$uid]);$member=$q->fetch();if(!$member)respond(false,'Profil keluarga tidak ditemukan atau tidak dapat diakses.',null,403);}else{$q=$pdo->prepare("SELECT * FROM profil_anggota WHERE user_id=? ORDER BY (hubungan='Diri sendiri') DESC,id LIMIT 1");$q->execute([$uid]);$member=$q->fetch();}
 $profileId=(int)($member['id']??0);
 if($route==='profil'){
  if($method==='GET')respond(true,'Profil akun berhasil diambil',['id'=>$uid,'nama'=>$user['nama'],'email'=>$user['email'],'privacy_accepted_at'=>$user['privacy_accepted_at']]);
  if(($method==='PUT'||$method==='PATCH')&&$id>0){need($data,['nama','tanggal_lahir','jenis_kelamin']);if(!validBirthDate($data['tanggal_lahir']))respond(false,'Tanggal lahir tidak valid.',null,422);if(ageYears($data['tanggal_lahir'])<13)respond(false,'Tanggal lahir profil akun harus menunjukkan usia minimal 13 tahun.',null,422);$q=$pdo->prepare('UPDATE profil_anggota SET nama=?,tanggal_lahir=?,jenis_kelamin=?,tinggi_cm=? WHERE id=? AND user_id=?');$q->execute([$data['nama'],$data['tanggal_lahir'],$data['jenis_kelamin'],$data['tinggi_cm']??null,$id,$uid]);respond(true,'Profil anggota diperbarui',null);}
 }
 if($route==='anggota'){
  if($method==='GET'){$q=$pdo->prepare('SELECT id,nama,hubungan,tanggal_lahir,jenis_kelamin,tinggi_cm FROM profil_anggota WHERE user_id=? ORDER BY id');$q->execute([$uid]);$list=$q->fetchAll();foreach($list as &$p){$p['usia']=ageYears($p['tanggal_lahir']);$p['kelompok_usia']=ageGroup($p['usia']);}unset($p);respond(true,'Profil keluarga berhasil diambil',$list);}
  if($method==='POST'){need($data,['nama','hubungan','tanggal_lahir']);if(!validBirthDate($data['tanggal_lahir']))respond(false,'Tanggal lahir tidak valid.',null,422);$q=$pdo->prepare('INSERT INTO profil_anggota(user_id,nama,hubungan,tanggal_lahir,jenis_kelamin,tinggi_cm) VALUES(?,?,?,?,?,?)');$q->execute([$uid,trim($data['nama']),$data['hubungan'],$data['tanggal_lahir'],$data['jenis_kelamin']??null,$data['tinggi_cm']??null]);respond(true,'Profil anggota ditambahkan',['id'=>(int)$pdo->lastInsertId()],201);}
  if(($method==='PUT'||$method==='PATCH')&&$id){$sets=[];$vals=[];foreach(['nama','hubungan','tanggal_lahir','jenis_kelamin','tinggi_cm'] as $k)if(array_key_exists($k,$data)){if($k==='tanggal_lahir'&&!validBirthDate($data[$k]))respond(false,'Tanggal lahir tidak valid.',null,422);$sets[]="$k=?";$vals[]=$data[$k];}if(!$sets)respond(false,'Tidak ada perubahan untuk disimpan.',null,422);$vals[]=$id;$vals[]=$uid;$q=$pdo->prepare('UPDATE profil_anggota SET '.implode(',',$sets).' WHERE id=? AND user_id=?');$q->execute($vals);respond(true,'Profil anggota diperbarui',null);}
  if($method==='DELETE'&&$id){$q=$pdo->prepare("DELETE FROM profil_anggota WHERE id=? AND user_id=? AND hubungan<>'Diri sendiri'");$q->execute([$id,$uid]);if(!$q->rowCount())respond(false,'Profil tidak ditemukan atau profil utama tidak dapat dihapus di sini.',null,404);respond(true,'Profil dan semua catatannya dihapus',null);}
 }
 if($route==='akun'&&$method==='DELETE'){need($data,['password']);if(!password_verify($data['password'],$passwordHash))respond(false,'Kata sandi tidak cocok. Akun tidak dihapus.',null,401);$pdo->prepare('DELETE FROM users WHERE id=?')->execute([$uid]);respond(true,'Akun dan seluruh profil, catatan, serta tokennya telah dihapus.',null);}
 if(!$member)respond(false,'Profil keluarga belum tersedia. Silakan hubungi dukungan.',null,409);
 if($route==='dashboard'&&$method==='GET'){
  $latest=[];foreach(['catatan_berat','catatan_tekanan_darah','catatan_gula_darah','jurnal_harian'] as $t){$q=$pdo->prepare("SELECT * FROM `$t` WHERE profile_id=? ORDER BY tanggal DESC,id DESC LIMIT 1");$q->execute([$profileId]);$latest[$t]=$q->fetch()?:null;}
  $age=ageYears($member['tanggal_lahir']);$latest['profil']=$member;$latest['profil']['usia']=$age;$latest['profil']['kelompok_usia']=ageGroup($age);$latest=array_merge($latest,bmiResult($pdo,$member,$latest['catatan_berat']));
  if($latest['catatan_tekanan_darah']){$bp=$latest['catatan_tekanan_darah'];$a=rangeStatus($pdo,$member,'sistolik',(float)$bp['sistolik']);$b=rangeStatus($pdo,$member,'diastolik',(float)$bp['diastolik']);$bp['status']=in_array('danger',[$a['level'],$b['level']],true)?$a:(in_array('attention',[$a['level'],$b['level']],true)?$a:$b);if($age!==null&&$age<18)$bp['status']['label']='Perlu penilaian';$latest['catatan_tekanan_darah']=$bp;}
  if($latest['catatan_gula_darah']){$g=$latest['catatan_gula_darah'];$param='gula_'.$g['waktu_ukur'];$g['status']=rangeStatus($pdo,$member,$param,(float)$g['nilai_mgdl'],$g['waktu_ukur']);$latest['catatan_gula_darah']=$g;}
  respond(true,'Ringkasan kesehatan berhasil diambil',$latest);
 }
 if($route==='artikel'&&$method==='GET'){$group=ageGroup(ageYears($member['tanggal_lahir']));$q=$pdo->prepare("SELECT id,judul,isi,kategori,kelompok_usia,created_at FROM artikel_kesehatan WHERE kelompok_usia IN (?, 'semua') ORDER BY created_at DESC,id DESC");$q->execute([$group]);respond(true,'Artikel sesuai profil berhasil diambil',$q->fetchAll());}
 if($route==='rentang'&&$method==='GET'){$group=ageGroup(ageYears($member['tanggal_lahir']));$q=$pdo->prepare('SELECT * FROM rentang_normal WHERE kelompok_usia=? ORDER BY parameter,kondisi_ukur');$q->execute([$group]);respond(true,'Informasi rentang usia berhasil diambil',['kelompok_usia'=>$group,'data'=>$q->fetchAll()]);}
 if($route==='pengingat-obat'&&($parts[2]??'')==='sudah-diminum'&&$method==='POST'&&$id>0){$q=$pdo->prepare('SELECT id FROM pengingat_obat WHERE id=? AND profile_id=? AND aktif=1');$q->execute([$id,$profileId]);if(!$q->fetch())respond(false,'Pengingat obat tidak ditemukan pada profil aktif.',null,404);$pdo->prepare('INSERT INTO konsumsi_obat(profile_id,pengingat_id) VALUES(?,?)')->execute([$profileId,$id]);respond(true,'Asupan obat dicatat. Semoga lekas sehat.',['diminum_pada'=>date('Y-m-d H:i:s')],201);}
 $tables=['berat'=>['catatan_berat',['berat_kg','tanggal','catatan']], 'tekanan-darah'=>['catatan_tekanan_darah',['sistolik','diastolik','nadi','tanggal']], 'gula-darah'=>['catatan_gula_darah',['nilai_mgdl','waktu_ukur','tanggal']], 'pengingat-obat'=>['pengingat_obat',['nama_obat','dosis','jam','aktif']], 'jurnal'=>['jurnal_harian',['mood','jam_tidur','air_minum_gelas','langkah','catatan','tanggal']]];
 if(isset($tables[$route])){[$table,$fields]=$tables[$route];$sort=$table==='pengingat_obat'?'jam':'tanggal';
  if($method==='GET'){$q=$pdo->prepare("SELECT * FROM `$table` WHERE profile_id=? ORDER BY `$sort` DESC,id DESC");$q->execute([$profileId]);$items=$q->fetchAll();foreach($items as &$item){if($route==='tekanan-darah'){$s=rangeStatus($pdo,$member,'sistolik',(float)$item['sistolik']);$d=rangeStatus($pdo,$member,'diastolik',(float)$item['diastolik']);$item['status']=$s['level']==='danger'?$s:($d['level']==='danger'?$d:($s['level']==='attention'?$s:$d));if(ageYears($member['tanggal_lahir'])<18)$item['status']=['label'=>'Perlu penilaian','level'=>'info','pesan'=>'Tekanan darah anak/remaja dinilai berdasarkan usia, tinggi, dan jenis kelamin.'];}elseif($route==='gula-darah')$item['status']=rangeStatus($pdo,$member,'gula_'.$item['waktu_ukur'],(float)$item['nilai_mgdl'],$item['waktu_ukur']);}unset($item);respond(true,'Data berhasil diambil',$items);}
  if($method==='POST'){$req=array_values(array_filter($fields,fn($f)=>!in_array($f,['catatan','nadi','mood','jam_tidur','air_minum_gelas','langkah','aktif'],true)));need($data,$req);if($route==='gula-darah'&&!in_array($data['waktu_ukur'],['puasa','sesudah_makan','sewaktu'],true))respond(false,'Pilih waktu ukur yang tersedia.',null,422);$cols=array_merge(['profile_id'],$fields);$vals=[$profileId];foreach($fields as $f)$vals[]=$data[$f]??null;$sql="INSERT INTO `$table`(".implode(',',$cols).') VALUES('.implode(',',array_fill(0,count($cols),'?')).')';$pdo->prepare($sql)->execute($vals);respond(true,'Catatan berhasil disimpan',['id'=>(int)$pdo->lastInsertId()],201);}
  if(($method==='PUT'||$method==='PATCH')&&$id){$set=[];$vals=[];foreach($fields as $f)if(array_key_exists($f,$data)){$set[]="$f=?";$vals[]=$data[$f];}if(!$set)respond(false,'Tidak ada perubahan untuk disimpan.',null,422);$vals[]=$id;$vals[]=$profileId;$pdo->prepare("UPDATE `$table` SET ".implode(',',$set).' WHERE id=? AND profile_id=?')->execute($vals);respond(true,'Catatan diperbarui',null);}
  if($method==='DELETE'&&$id){$pdo->prepare("DELETE FROM `$table` WHERE id=? AND profile_id=?")->execute([$id,$profileId]);respond(true,'Catatan dihapus',null);}
 }
 respond(false,'Endpoint tidak ditemukan.',null,404);
}catch(PDOException $e){error_log($e->getMessage());respond(false,$e->getCode()==='23000'?'Data bertentangan atau tidak valid.':'Terjadi kesalahan pada server.',null,$e->getCode()==='23000'?409:500);}catch(Throwable $e){error_log($e->getMessage());respond(false,'Terjadi kesalahan pada server.',null,500);}
