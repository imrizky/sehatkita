import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/section_header.dart';
import 'auth_screen.dart';
import 'learning_screen.dart';
import 'record_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final Set<int> _visitedTabs = {0};

  @override
  Widget build(BuildContext context) {
    final tabs = <Widget>[
      const _DashboardPage(),
      const _RecordsPage(),
      const RecordScreen(route: 'jurnal', title: 'Jurnal harian'),
      const RecordScreen(route: 'artikel', title: 'Artikel kesehatan'),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          for (var i = 0; i < tabs.length; i++)
            _visitedTabs.contains(i) ? tabs[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() {
          _tab = index;
          _visitedTabs.add(index);
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Ringkasan'),
          NavigationDestination(
              icon: Icon(Icons.edit_note_outlined),
              selectedIcon: Icon(Icons.edit_note),
              label: 'Catatan'),
          NavigationDestination(
              icon: Icon(Icons.book_outlined),
              selectedIcon: Icon(Icons.book),
              label: 'Jurnal'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Artikel'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}

class _DashboardPage extends StatefulWidget {
  const _DashboardPage();

  @override
  State<_DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<_DashboardPage> {
  String? _loadError;

  Future<void> _load() async {
    final provider = context.read<AppProvider>();
    setState(() => _loadError = null);
    try {
      await provider.loadDashboard();
    } catch (error) {
      if (mounted) {
        setState(() =>
            _loadError = error.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final dashboard = provider.dashboard;
    final member = dashboard?['profil'] as Map?;
    final age = member?['usia'] as int?;
    final isChild = age != null && age < 13;
    final selectedMember = provider.members
        .where((item) => item['id'].toString() == provider.activeProfileId)
        .firstOrNull;
    final name = member?['nama']?.toString() ??
        selectedMember?['nama']?.toString() ??
        'keluarga';
    final weight = dashboard?['catatan_berat'] as Map?;
    final pressure = dashboard?['catatan_tekanan_darah'] as Map?;
    final glucose = dashboard?['catatan_gula_darah'] as Map?;
    final journal = dashboard?['jurnal_harian'] as Map?;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/images/sehatkita_logo.png',
                width: 40, height: 40, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_todayLabel().toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .6)),
                Text('Halo, $name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ]),
        actions: [
          IconButton(
            tooltip: 'Pengaturan profil dan tampilan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (provider.members.isEmpty)
              const Card(
                  child: ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Profil belum tersedia'),
                      subtitle: Text('Periksa koneksi lalu coba lagi.'))),
            if (provider.members.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: provider.activeProfileId,
                decoration: const InputDecoration(
                    labelText: 'Profil yang sedang dilihat',
                    prefixIcon: Icon(Icons.family_restroom),
                    border: OutlineInputBorder()),
                items: provider.members
                    .map((item) => DropdownMenuItem<String>(
                        value: item['id'].toString(),
                        child: Text('${item['nama']} · ${item['hubungan']}')))
                    .toList(),
                onChanged: (value) {
                  if (value != null) provider.selectMember(value);
                },
              ),
            const SizedBox(height: 14),
            _KidsLearningCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LearningScreen()),
              ),
            ),
            const SizedBox(height: 14),
            if (_loadError != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    const Icon(Icons.cloud_off_outlined, size: 32),
                    const SizedBox(height: 8),
                    Text('Ringkasan belum dapat dimuat. $_loadError'),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ]),
                ),
              ),
            if (dashboard == null && _loadError == null)
              const Card(
                  child: Padding(
                      padding: EdgeInsets.all(22),
                      child: Center(child: CircularProgressIndicator()))),
            if (dashboard != null) ...[
              _BmiBanner(
                childProfile: isChild,
                value: dashboard['bmi']?.toString(),
                status: dashboard['bmi_status']?.toString(),
                note: dashboard['bmi_note']?.toString(),
                weight: weight?['berat_kg']?.toString(),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text('Ringkasan terbaru',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  Text('Catatan keluarga',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary)),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: width,
                      child: _MetricCard(
                        title: 'Berat badan',
                        value:
                            weight == null ? '—' : '${weight['berat_kg']} kg',
                        detail: weight == null
                            ? 'Belum dicatat'
                            : 'Terakhir dicatat',
                        icon: Icons.monitor_weight_outlined,
                        tint: const Color(0xffe7f3ff),
                        iconColor: const Color(0xff1689cc),
                        onTap: () =>
                            _openRecord(context, 'berat', 'Berat badan'),
                      ),
                    ),
                    if (!isChild)
                      SizedBox(
                        width: width,
                        child: _MetricCard(
                          title: 'Tekanan darah',
                          value: pressure == null
                              ? '—'
                              : '${pressure['sistolik']}/${pressure['diastolik']}',
                          detail: pressure == null
                              ? 'Belum dicatat'
                              : 'mmHg · ${pressure['status']?['label'] ?? ''}',
                          icon: Icons.favorite_outline_rounded,
                          tint: const Color(0xffe5faf5),
                          iconColor: const Color(0xff109b7d),
                          onTap: () => _openRecord(
                              context, 'tekanan-darah', 'Tekanan darah'),
                        ),
                      ),
                    if (!isChild)
                      SizedBox(
                        width: width,
                        child: _MetricCard(
                          title: 'Gula darah',
                          value: glucose == null
                              ? '—'
                              : '${glucose['nilai_mgdl']} mg/dL',
                          detail: glucose == null
                              ? 'Belum dicatat'
                              : '${glucose['waktu_ukur']} · ${glucose['status']?['label'] ?? ''}',
                          icon: Icons.water_drop_outlined,
                          tint: const Color(0xfffff2df),
                          iconColor: const Color(0xffc27b12),
                          onTap: () =>
                              _openRecord(context, 'gula-darah', 'Gula darah'),
                        ),
                      ),
                    SizedBox(
                      width: width,
                      child: _MetricCard(
                        title: 'Aktivitas',
                        value: journal == null || journal['langkah'] == null
                            ? '—'
                            : '${journal['langkah']}',
                        detail: journal == null
                            ? 'Belum ada jurnal'
                            : 'langkah · ${journal['air_minum_gelas'] ?? 0} gelas air',
                        icon: Icons.directions_walk_rounded,
                        tint: const Color(0xfff0edff),
                        iconColor: const Color(0xff7163d8),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RecordScreen(
                                  route: 'jurnal', title: 'Jurnal harian')),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(20)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                        'Informasi ini untuk edukasi, bukan pengganti diagnosis dokter. Jika hasil ukur berbahaya atau ada gejala berat, segera hubungi tenaga medis.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen())),
                icon: const Icon(Icons.manage_accounts_outlined),
                label: const Text('Kelola profil keluarga')),
          ],
        ),
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }
}

void _openRecord(BuildContext context, String route, String title) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => RecordScreen(route: route, title: title)),
  );
}

class _KidsLearningCard extends StatelessWidget {
  const _KidsLearningCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xffe4f8f4), Color(0xffe6f4ff)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Text('🦸', style: TextStyle(fontSize: 30)),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Belajar Sehat',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text('Cerita, animasi, dan kuis untuk anak'),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _BmiBanner extends StatelessWidget {
  const _BmiBanner({
    required this.childProfile,
    required this.value,
    required this.status,
    required this.note,
    required this.weight,
  });
  final bool childProfile;
  final String? value;
  final String? status;
  final String? note;
  final String? weight;

  @override
  Widget build(BuildContext context) {
    final label = status ?? 'Belum cukup data';
    final isGood = label == 'Dalam rentang rujukan';
    final needsHelp = label == 'Perlu perhatian' ||
        label == 'Di atas rentang rujukan' ||
        label == 'Di bawah rentang rujukan';
    final mark = isGood ? 'Normal' : (needsHelp ? 'Perlu perhatian' : label);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff159fdf), Color(0xff10a981)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(childProfile ? 'INDEKS PERTUMBUHAN' : 'INDEKS MASSA TUBUH',
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: .8)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(value ?? '—',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              CircleAvatar(
                radius: 31,
                backgroundColor: Colors.white.withValues(alpha: .18),
                child: const Icon(Icons.monitor_heart_outlined,
                    color: Colors.white, size: 31),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                needsHelp ? Icons.info_rounded : Icons.check_circle_rounded,
                size: 17,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(mark,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (note != null && value == null) ...[
            const SizedBox(height: 7),
            Text(note!,
                style: const TextStyle(color: Colors.white, height: 1.35)),
          ],
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.scale_outlined, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('Berat terakhir  ${weight == null ? '—' : '$weight kg'}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (value != null && note != null) ...[
            const SizedBox(height: 9),
            Text(note!,
                style: const TextStyle(color: Colors.white, height: 1.3)),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.onTap,
  });
  final String title;
  final String value;
  final String detail;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: tint,
                    child: Icon(icon, size: 18, color: iconColor),
                  ),
                  const Spacer(),
                  Icon(Icons.add_circle_rounded,
                      color: iconColor.withValues(alpha: .8), size: 23),
                ]),
                const SizedBox(height: 12),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      );
}

class _RecordsPage extends StatelessWidget {
  const _RecordsPage();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final selected = provider.members
        .where((item) => item['id'].toString() == provider.activeProfileId)
        .firstOrNull;
    final age =
        selected == null ? null : int.tryParse(selected['usia'].toString());
    final isChild = age != null && age < 13;
    final records = <List<String>>[
      ['berat', 'Berat badan', 'Catat dan lihat riwayat berat badan'],
      if (!isChild)
        [
          'tekanan-darah',
          'Tekanan darah',
          'Catat angka atas, bawah, dan denyut nadi'
        ],
      if (!isChild)
        ['gula-darah', 'Gula darah', 'Catat hasil dan waktu pemeriksaan'],
      ['pengingat-obat', 'Pengingat obat', 'Atur pengingat minum obat'],
    ];
    return Scaffold(
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const SectionHeader(
              title: 'Catatan Kesehatan',
              subtitle:
                  'Pilih jenis catatan untuk melihat riwayat dan perkembangannya.',
            ),
            const GradientBanner(
              title: 'Pantau Kesehatanmu',
              subtitle: 'Akses dan catat perkembangan tubuhmu setiap hari.',
              icon: Icons.favorite_rounded,
            ),
            const SizedBox(height: 14),
            ...records.map((item) {
              final icon = switch (item[0]) {
                'berat' => Icons.monitor_weight_outlined,
                'tekanan-darah' => Icons.favorite_outline,
                'gula-darah' => Icons.water_drop_outlined,
                _ => Icons.medication_outlined
              };
              return Card(
                child: ListTile(
                  minVerticalPadding: 16,
                  minLeadingWidth: 48,
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(icon,
                        color: Theme.of(context).colorScheme.primary),
                  ),
                  title: Text(item[1],
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(item[2]),
                  ),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 17),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RecordScreen(route: item[0], title: item[1]),
                    ),
                  ),
                ),
              );
            }),
          ]),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _memberDialog(BuildContext context, AppProvider provider,
      {Map? existing}) async {
    final name =
        TextEditingController(text: existing?['nama']?.toString() ?? '');
    final relation =
        TextEditingController(text: existing?['hubungan']?.toString() ?? '');
    final birth = TextEditingController(
        text: existing?['tanggal_lahir']?.toString() ?? '');
    final height =
        TextEditingController(text: existing?['tinggi_cm']?.toString() ?? '');
    var sex = existing == null
        ? 'perempuan'
        : (existing['jenis_kelamin']?.toString() ?? 'perempuan');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(existing == null
              ? 'Tambah anggota keluarga'
              : 'Ubah profil anggota'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null),
                TextFormField(
                    controller: relation,
                    decoration: const InputDecoration(
                        labelText: 'Hubungan (misalnya anak, ibu)'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Hubungan wajib diisi'
                        : null),
                TextFormField(
                    controller: birth,
                    keyboardType: TextInputType.datetime,
                    decoration: const InputDecoration(
                        labelText: 'Tanggal lahir (YYYY-MM-DD)'),
                    validator: (value) => value == null ||
                            !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)
                        ? 'Masukkan tanggal YYYY-MM-DD'
                        : null),
                TextFormField(
                    controller: height,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Tinggi badan (cm)')),
                DropdownButtonFormField<String>(
                    initialValue: sex,
                    decoration: const InputDecoration(
                        labelText: 'Jenis kelamin untuk rujukan pertumbuhan'),
                    items: const [
                      DropdownMenuItem(
                          value: 'perempuan', child: Text('Perempuan')),
                      DropdownMenuItem(
                          value: 'laki_laki', child: Text('Laki-laki')),
                      DropdownMenuItem(
                          value: 'lainnya',
                          child: Text('Tidak ingin menyebutkan'))
                    ],
                    onChanged: (value) =>
                        setDialogState(() => sex = value ?? 'perempuan')),
              ]),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Simpan'))
          ],
        ),
      ),
    );
    if (saved == true) {
      final payload = {
        'nama': name.text.trim(),
        'hubungan': relation.text.trim(),
        'tanggal_lahir': birth.text,
        'jenis_kelamin': sex,
        'tinggi_cm': double.tryParse(height.text)
      };
      if (existing == null) {
        await provider.addMember(payload);
      } else {
        await provider.updateMember(existing['id'] as int, payload);
      }
    }
    name.dispose();
    relation.dispose();
    birth.dispose();
    height.dispose();
  }

  Future<void> _deleteAccount(
      BuildContext context, AppProvider provider) async {
    final password = TextEditingController();
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('Hapus akun dan semua data?'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text(
                    'Tindakan ini menghapus semua profil keluarga, catatan kesehatan, jurnal, dan token. Tindakan tidak dapat dibatalkan.'),
                TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                        labelText: 'Masukkan kata sandi untuk konfirmasi'))
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Batal')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Hapus semua data'))
              ],
            ));
    if (confirmed == true) {
      try {
        await provider.deleteAccount(password.text);
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const AuthScreen()),
              (_) => false);
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', ''))));
        }
      }
    }
    password.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final showAppBar = Navigator.of(context).canPop();
    return Scaffold(
      appBar:
          showAppBar ? AppBar(title: const Text('Profil & Pengaturan')) : null,
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (!showAppBar) const SectionHeader(title: 'Profil & Pengaturan'),
            Text('Tampilan',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  DropdownButtonFormField<String>(
                      initialValue: provider.textSize,
                      decoration:
                          const InputDecoration(labelText: 'Ukuran teks'),
                      items: const [
                        DropdownMenuItem(
                            value: 'normal', child: Text('Normal')),
                        DropdownMenuItem(value: 'besar', child: Text('Besar')),
                        DropdownMenuItem(
                            value: 'sangat_besar', child: Text('Sangat Besar'))
                      ],
                      onChanged: (value) {
                        if (value != null) provider.setTextSize(value);
                      }),
                  SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: const Text('Mode gelap'),
                      subtitle: const Text('Gunakan tema gelap atau terang'),
                      value: provider.darkMode,
                      onChanged: provider.setDarkMode),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: Text('Anggota keluarga',
                      style: Theme.of(context).textTheme.titleLarge)),
              FilledButton.icon(
                  onPressed: () => _memberDialog(context, provider),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Tambah'))
            ]),
            const SizedBox(height: 6),
            ...provider.members.map((member) => Card(
                child: ListTile(
                    minVerticalPadding: 12,
                    leading:
                        const CircleAvatar(child: Icon(Icons.person_outline)),
                    title: Text(member['nama'].toString()),
                    subtitle: Text(
                        '${member['hubungan']} · ${member['usia'] ?? 'Usia tidak diketahui'} tahun'),
                    onTap: () =>
                        _memberDialog(context, provider, existing: member),
                    trailing: member['hubungan'] == 'Diri sendiri'
                        ? const Icon(Icons.edit_outlined)
                        : PopupMenuButton<String>(
                            tooltip: 'Aksi anggota',
                            onSelected: (action) {
                              if (action == 'edit') {
                                _memberDialog(context, provider,
                                    existing: member);
                              }
                              if (action == 'delete') {
                                provider.removeMember(member['id'] as int);
                              }
                            },
                            itemBuilder: (_) => const [
                                  PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Ubah profil')),
                                  PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Hapus profil dan catatan'))
                                ])))),
            const SizedBox(height: 20),
            Text('Akun', style: Theme.of(context).textTheme.titleLarge),
            ListTile(
                title: Text(provider.user?['nama']?.toString() ?? ''),
                subtitle: Text(provider.user?['email']?.toString() ?? ''),
                leading: const Icon(Icons.account_circle_outlined)),
            OutlinedButton.icon(
                onPressed: () async {
                  await provider.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                        (_) => false);
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar')),
            const SizedBox(height: 10),
            TextButton.icon(
                onPressed: () => _deleteAccount(context, provider),
                icon: const Icon(Icons.delete_forever_outlined),
                label: const Text('Hapus akun dan seluruh data')),
          ]),
    );
  }
}
