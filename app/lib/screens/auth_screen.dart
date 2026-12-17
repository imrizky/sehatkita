import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _birth = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _consent = false;
  String _sex = 'perempuan';
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _birth.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
        context: context,
        initialDate: DateTime(now.year - 18, now.month, now.day),
        firstDate: DateTime(1900),
        lastDate: now,
        helpText: 'Pilih tanggal lahir');
    if (picked != null) _birth.text = DateFormat('yyyy-MM-dd').format(picked);
  }

  Future<void> _privacy() async {
    await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Persetujuan privasi'),
                content: const SingleChildScrollView(
                    child: Text(
                        'SehatKita menyimpan profil keluarga dan catatan kesehatan pada server yang Anda pilih. Data ini sensitif: gunakan kata sandi yang kuat, batasi akses perangkat, dan gunakan HTTPS saat server diakses melalui internet. Anda dapat menghapus akun dan semua catatan dari menu Profil. Aplikasi hanya untuk edukasi dan bukan pengganti pemeriksaan dokter. Dengan mencentang persetujuan, Anda menyatakan telah membaca informasi ini dan berwenang mengelola data yang dimasukkan.')),
                actions: [
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Saya mengerti'))
                ]));
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_register && !_consent) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Baca dan setujui informasi privasi untuk melanjutkan.')));
      return;
    }
    setState(() => _busy = true);
    try {
      final p = context.read<AppProvider>();
      if (_register) {
        await p.register({
          'nama': _name.text.trim(),
          'email': _email.text.trim(),
          'password': _password.text,
          'tanggal_lahir': _birth.text,
          'jenis_kelamin': _sex,
          'privacy_accepted': _consent
        });
        await p.login(_email.text.trim(), _password.text);
      } else {
        await p.login(_email.text.trim(), _password.text);
      }
      if (mounted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                      key: _form,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: Image.asset(
                                    'assets/images/sehatkita_logo.png',
                                    width: 112,
                                    height: 112,
                                    fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                                _register
                                    ? 'Buat akun keluarga'
                                    : 'Selamat datang kembali',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            if (!_register)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Catat kesehatanmu dan keluarga dengan lebih mudah.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            if (_register)
                              const Padding(
                                  padding: EdgeInsets.only(top: 8),
                                  child: Text(
                                      'Akun hanya untuk pengguna usia 13 tahun ke atas. Orang tua menambahkan profil anak dari akun keluarga.',
                                      textAlign: TextAlign.center)),
                            const SizedBox(height: 24),
                            if (_register)
                              TextFormField(
                                  controller: _name,
                                  decoration: const InputDecoration(
                                      labelText: 'Nama lengkap',
                                      prefixIcon: Icon(Icons.person),
                                      border: OutlineInputBorder()),
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? 'Nama wajib diisi'
                                          : null),
                            if (_register) const SizedBox(height: 12),
                            TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.email),
                                    border: OutlineInputBorder()),
                                validator: (v) => v == null || !v.contains('@')
                                    ? 'Masukkan email yang valid'
                                    : null),
                            const SizedBox(height: 12),
                            TextFormField(
                                controller: _password,
                                obscureText: true,
                                decoration: InputDecoration(
                                    labelText: _register
                                        ? 'Kata sandi (minimal 8 karakter)'
                                        : 'Kata sandi',
                                    prefixIcon: const Icon(Icons.lock),
                                    border: const OutlineInputBorder()),
                                validator: (v) => v == null || v.length < 8
                                    ? 'Gunakan minimal 8 karakter'
                                    : null),
                            if (_register) const SizedBox(height: 12),
                            if (_register)
                              TextFormField(
                                  controller: _birth,
                                  readOnly: true,
                                  onTap: _pickBirthDate,
                                  decoration: const InputDecoration(
                                      labelText: 'Tanggal lahir',
                                      helperText:
                                          'Pengguna berusia di bawah 13 tahun tidak dapat membuat akun sendiri.',
                                      prefixIcon: Icon(Icons.calendar_month),
                                      border: OutlineInputBorder()),
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Tanggal lahir wajib dipilih'
                                      : null),
                            if (_register) const SizedBox(height: 12),
                            if (_register)
                              DropdownButtonFormField<String>(
                                  initialValue: _sex,
                                  decoration: const InputDecoration(
                                      labelText:
                                          'Jenis kelamin untuk rujukan pertumbuhan',
                                      border: OutlineInputBorder()),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'perempuan',
                                        child: Text('Perempuan')),
                                    DropdownMenuItem(
                                        value: 'laki_laki',
                                        child: Text('Laki-laki')),
                                    DropdownMenuItem(
                                        value: 'lainnya',
                                        child: Text('Tidak ingin menyebutkan'))
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _sex = v ?? 'perempuan')),
                            if (_register)
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: _consent,
                                onChanged: (v) =>
                                    setState(() => _consent = v ?? false),
                                title: Wrap(children: [
                                  const Text('Saya telah membaca '),
                                  InkWell(
                                      onTap: _privacy,
                                      child: const Text('persetujuan privasi',
                                          style: TextStyle(
                                              decoration:
                                                  TextDecoration.underline,
                                              fontWeight: FontWeight.bold))),
                                  const Text(
                                      ' dan berwenang mengelola data ini.')
                                ]),
                              ),
                            const SizedBox(height: 14),
                            SizedBox(
                                height: 52,
                                child: FilledButton(
                                    onPressed: _busy ? null : _submit,
                                    child: _busy
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2))
                                        : Text(
                                            _register ? 'Daftar' : 'Masuk'))),
                            TextButton(
                                onPressed: () =>
                                    setState(() => _register = !_register),
                                child: Text(_register
                                    ? 'Sudah punya akun? Masuk'
                                    : 'Belum punya akun? Daftar'))
                          ]))))));
}
