import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/section_header.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key, required this.route, required this.title});
  final String route, title;
  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final _api = FlutterLocalNotificationsPlugin();
  final Map<String, TextEditingController> _c = {};
  String _time = 'puasa';
  final DateTime _date = DateTime.now();
  bool _busy = false;
  Future<Map<String, dynamic>>? _articlesRequest;
  String _mood = 'Senang';
  int _water = 0;
  String _articleQuery = '';
  String _articleCategory = 'Semua';
  String get _dateText => DateFormat('yyyy-MM-dd').format(_date);
  @override
  void initState() {
    super.initState();
    for (final k in _keys) {
      _c[k] = TextEditingController();
    }
    if (widget.route == 'jurnal') {
      _c['mood']!.text = _mood;
      _c['air_minum_gelas']!.text = '0';
    }
    if (widget.route == 'artikel') {
      _articlesRequest = context.read<AppProvider>().api.request('artikel');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  List<String> get _keys => switch (widget.route) {
        'berat' => ['berat_kg', 'catatan'],
        'tekanan-darah' => ['sistolik', 'diastolik', 'nadi'],
        'gula-darah' => ['nilai_mgdl'],
        'pengingat-obat' => ['nama_obat', 'dosis', 'jam'],
        'jurnal' => [
            'mood',
            'jam_tidur',
            'air_minum_gelas',
            'langkah',
            'catatan'
          ],
        _ => []
      };
  String _label(String k) => switch (k) {
        'berat_kg' => 'Berat (kg)',
        'catatan' => 'Catatan',
        'sistolik' => 'Sistolik (mmHg)',
        'diastolik' => 'Diastolik (mmHg)',
        'nadi' => 'Nadi (bpm)',
        'nilai_mgdl' => 'Gula darah (mg/dL)',
        'nama_obat' => 'Nama obat',
        'dosis' => 'Dosis',
        'jam' => 'Jam (HH:mm)',
        'mood' => 'Suasana hati',
        'jam_tidur' => 'Lama tidur (jam)',
        'air_minum_gelas' => 'Air minum (gelas)',
        'langkah' => 'Jumlah langkah',
        _ => k
      };
  bool get _article => widget.route == 'artikel';
  Future<void> _load() async {
    if (_article) return;
    try {
      await context.read<AppProvider>().loadRecords(widget.route);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final payload = <String, dynamic>{};
      for (final k in _keys) {
        final t = _c[k]!.text.trim();
        if (t.isNotEmpty) {
          payload[k] = [
            'berat_kg',
            'sistolik',
            'diastolik',
            'nadi',
            'nilai_mgdl',
            'jam_tidur',
            'air_minum_gelas',
            'langkah'
          ].contains(k)
              ? num.tryParse(t.replaceAll(',', '.'))
              : t;
        }
      }
      final required = switch (widget.route) {
        'berat' => ['berat_kg'],
        'tekanan-darah' => ['sistolik', 'diastolik'],
        'gula-darah' => ['nilai_mgdl'],
        'pengingat-obat' => ['nama_obat', 'dosis', 'jam'],
        _ => <String>[]
      };
      for (final key in required) {
        if (_c[key]!.text.trim().isEmpty) {
          throw Exception('${_label(key)} wajib diisi.');
        }
      }
      for (final key in [
        'berat_kg',
        'sistolik',
        'diastolik',
        'nadi',
        'nilai_mgdl',
        'jam_tidur',
        'air_minum_gelas',
        'langkah'
      ]) {
        final value = _c[key]?.text.trim();
        if (value != null &&
            value.isNotEmpty &&
            num.tryParse(value.replaceAll(',', '.')) == null) {
          throw Exception('${_label(key)} harus berupa angka.');
        }
      }
      if (widget.route == 'pengingat-obat' &&
          !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?$')
              .hasMatch(_c['jam']!.text.trim())) {
        throw Exception('Jam harus memakai format 24 jam, misalnya 08:30.');
      }
      if (widget.route == 'berat' || widget.route == 'jurnal') {
        payload['tanggal'] = _dateText;
      }
      if (widget.route == 'tekanan-darah' || widget.route == 'gula-darah') {
        payload['tanggal'] =
            '$_dateText ${DateFormat('HH:mm:ss').format(DateTime.now())}';
      }
      if (widget.route == 'gula-darah') payload['waktu_ukur'] = _time;
      if (widget.route == 'pengingat-obat') {
        payload.addAll({
          'aktif': 1,
          'jam': _c['jam']!.text.length == 5
              ? '${_c['jam']!.text}:00'
              : _c['jam']!.text
        });
      }
      await context.read<AppProvider>().createRecord(widget.route, payload);
      if (widget.route == 'pengingat-obat') {
        try {
          await _schedule(
              payload['nama_obat'].toString(), payload['jam'].toString());
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    'Catatan obat tersimpan, tetapi notifikasi gagal diatur: $error')));
          }
        }
      }
      for (final c in _c.values) {
        c.clear();
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Catatan tersimpan.')));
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

  Future<void> _schedule(String name, String time) async {
    const android = AndroidInitializationSettings('app_icon');
    await _api.initialize(const InitializationSettings(android: android));
    await _api
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone));
    final bits = time.split(':');
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day,
        int.tryParse(bits[0]) ?? 9, int.tryParse(bits[1]) ?? 0);
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));
    await _api.zonedSchedule(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        'Waktunya minum obat',
        name,
        when,
        const NotificationDetails(
            android: AndroidNotificationDetails('obat', 'Pengingat obat',
                channelDescription: 'Jadwal minum obat',
                importance: Importance.high,
                priority: Priority.high)),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time);
  }

  @override
  Widget build(BuildContext context) {
    if (_article) return _articles(context);
    final p = context.watch<AppProvider>();
    final isJournal = widget.route == 'jurnal';
    final showPageHeader = isJournal && !Navigator.of(context).canPop();
    return Scaffold(
        appBar: showPageHeader ? null : AppBar(title: Text(widget.title)),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (showPageHeader) const SectionHeader(title: 'Jurnal Harian'),
              if (isJournal) ...[
                const GradientBanner(
                  title: 'Tambah Catatan Hari Ini',
                  subtitle:
                      'Catat aktivitas dan kondisi tubuhmu secara berkala.',
                  icon: Icons.edit_note_rounded,
                ),
                const SizedBox(height: 14),
              ],
              if (widget.route == 'berat' ||
                  widget.route == 'gula-darah' ||
                  widget.route == 'tekanan-darah')
                _chart(p.records),
              if (!isJournal)
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Tambah catatan',
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 14),
                              ..._keys.map((k) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: TextField(
                                      controller: _c[k],
                                      keyboardType: [
                                        'catatan',
                                        'nama_obat',
                                        'dosis',
                                        'mood',
                                        'jam'
                                      ].contains(k)
                                          ? TextInputType.text
                                          : const TextInputType
                                              .numberWithOptions(decimal: true),
                                      decoration: InputDecoration(
                                          labelText: _label(k),
                                          border:
                                              const OutlineInputBorder())))),
                              if (widget.route == 'gula-darah')
                                DropdownButtonFormField<String>(
                                    initialValue: _time,
                                    decoration: const InputDecoration(
                                        labelText: 'Waktu ukur'),
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'puasa', child: Text('Puasa')),
                                      DropdownMenuItem(
                                          value: 'sesudah_makan',
                                          child: Text('Sesudah makan')),
                                      DropdownMenuItem(
                                          value: 'sewaktu',
                                          child: Text('Sewaktu'))
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _time = v ?? 'puasa')),
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                  onPressed: _busy ? null : _save,
                                  icon: _busy
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Icon(Icons.save_outlined),
                                  label: const Text('Simpan catatan'))
                            ]))),
              if (isJournal)
                ..._keys.map(_journalInput)
              else
                const SizedBox.shrink(),
              if (isJournal)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 10),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xff13ae9c), Color(0xff0799dc)]),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x261299c1),
                            blurRadius: 12,
                            offset: Offset(0, 5))
                      ],
                    ),
                    child: SizedBox(
                      height: 56,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17)),
                        ),
                        onPressed: _busy ? null : _save,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.note_add_outlined),
                        label: const Text('Simpan Catatan'),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text('Riwayat',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (p.records.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      Icon(Icons.sticky_note_2_outlined,
                          size: 38,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 8),
                      const Text(
                          'Belum ada catatan. Yuk tambahkan catatan pertamamu!',
                          textAlign: TextAlign.center),
                    ]),
                  ),
                ),
              ...p.records.map((r) => _recordCard(context, r))
            ]));
  }

  Widget _journalInput(String key) {
    final options = <String, (IconData, Color, Color)>{
      'mood': (
        Icons.sentiment_satisfied_alt_rounded,
        const Color(0xfffff0d2),
        const Color(0xffb77916)
      ),
      'jam_tidur': (
        Icons.nightlight_outlined,
        const Color(0xffeeebff),
        const Color(0xff7567d8)
      ),
      'air_minum_gelas': (
        Icons.water_drop_outlined,
        const Color(0xffe1f6fb),
        const Color(0xff168eae)
      ),
      'langkah': (
        Icons.directions_walk_rounded,
        const Color(0xffe5f7ef),
        const Color(0xff1c9a70)
      ),
      'catatan': (
        Icons.edit_note_rounded,
        const Color(0xfffff0d2),
        const Color(0xffb77916)
      ),
    };
    final (icon, tint, accent) = options[key]!;
    Widget control;
    if (key == 'mood') {
      control = DropdownButtonFormField<String>(
        initialValue: _mood,
        decoration: InputDecoration(
            labelText: _label(key),
            prefixIcon: Icon(icon, color: accent),
            border: InputBorder.none),
        items: const [
          DropdownMenuItem(value: 'Senang', child: Text('😊  Senang')),
          DropdownMenuItem(value: 'Biasa', child: Text('😐  Biasa')),
          DropdownMenuItem(value: 'Sedih', child: Text('😔  Sedih')),
          DropdownMenuItem(value: 'Lelah', child: Text('😴  Lelah')),
        ],
        onChanged: (value) => setState(() {
          _mood = value ?? 'Senang';
          _c['mood']!.text = _mood;
        }),
      );
    } else if (key == 'air_minum_gelas') {
      control = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Row(children: [
          Icon(icon, color: accent),
          const SizedBox(width: 10),
          Expanded(child: Text(_label(key))),
          IconButton.filledTonal(
            tooltip: 'Kurangi satu gelas',
            onPressed: _water == 0 ? null : () => _setWater(_water - 1),
            icon: const Icon(Icons.remove),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('$_water',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          IconButton.filledTonal(
            tooltip: 'Tambah satu gelas',
            onPressed: () => _setWater(_water + 1),
            icon: const Icon(Icons.add),
          ),
        ]),
      );
    } else {
      control = TextField(
        controller: _c[key],
        minLines: key == 'catatan' ? 3 : 1,
        maxLines: key == 'catatan' ? 4 : 1,
        keyboardType: key == 'catatan'
            ? TextInputType.multiline
            : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: _label(key),
          prefixIcon: Icon(icon, color: accent),
          suffixText: key == 'jam_tidur'
              ? 'jam'
              : (key == 'langkah' ? 'langkah' : null),
          border: InputBorder.none,
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Color(0x100d3144), blurRadius: 10, offset: Offset(0, 3))
        ],
      ),
      child: key == 'mood'
          ? control
          : key == 'air_minum_gelas'
              ? control
              : Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: control),
    );
  }

  void _setWater(int value) {
    setState(() {
      _water = value;
      _c['air_minum_gelas']!.text = '$_water';
    });
  }

  Widget _recordCard(BuildContext context, dynamic record) {
    final status = record['status'] as Map<String, dynamic>?;
    final isMedicine = widget.route == 'pengingat-obat';
    final level = status?['level'];
    final color = level == 'danger'
        ? Theme.of(context).colorScheme.error
        : level == 'attention'
            ? const Color(0xff8a5100)
            : level == 'normal'
                ? const Color(0xff006b50)
                : Theme.of(context).colorScheme.primary;
    final icon = level == 'danger'
        ? Icons.warning_amber_rounded
        : level == 'attention'
            ? Icons.info_outline
            : level == 'normal'
                ? Icons.check_circle_outline
                : Icons.medical_information_outlined;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_recordTitle(record)),
            subtitle: Text(record['tanggal']?.toString() ??
                record['jam']?.toString() ??
                ''),
            trailing: IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => context
                  .read<AppProvider>()
                  .deleteRecord(widget.route, record['id'] as int),
            ),
          ),
          if (status != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon, color: color, size: 30),
              title: Text(status['label']?.toString() ?? 'Perlu penilaian'),
              subtitle: Text(status['pesan']?.toString() ?? ''),
              isThreeLine: true,
            ),
          if (isMedicine)
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: () async {
                  try {
                    await context
                        .read<AppProvider>()
                        .markMedicationTaken(record['id'] as int);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Waktu minum obat dicatat.')));
                    }
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(error
                              .toString()
                              .replaceFirst('Exception: ', ''))));
                    }
                  }
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Sudah diminum'),
              ),
            ),
        ]),
      ),
    );
  }

  String _recordTitle(dynamic r) => switch (widget.route) {
        'berat' => '${r['berat_kg']} kg',
        'tekanan-darah' =>
          '${r['sistolik']}/${r['diastolik']} mmHg · nadi ${r['nadi'] ?? '—'}',
        'gula-darah' => '${r['nilai_mgdl']} mg/dL · ${r['waktu_ukur']}',
        'pengingat-obat' => '${r['nama_obat']} · ${r['dosis']} (${r['jam']})',
        'jurnal' => '${r['mood'] ?? 'Jurnal'} · ${r['langkah'] ?? 0} langkah',
        _ => 'Catatan'
      };
  Widget _chart(List<dynamic> records) {
    if (records.length < 2) return const SizedBox(height: 8);
    final field = widget.route == 'berat'
        ? 'berat_kg'
        : widget.route == 'gula-darah'
            ? 'nilai_mgdl'
            : 'sistolik';
    final values = records.take(7).toList().reversed.toList();
    final spots = <FlSpot>[];
    for (var i = 0; i < values.length; i++) {
      final n = double.tryParse(values[i][field].toString());
      if (n != null) spots.add(FlSpot(i.toDouble(), n));
    }
    if (spots.length < 2) return const SizedBox.shrink();
    return SizedBox(
        height: 190,
        child: Card(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: LineChart(LineChartData(
                    gridData: const FlGridData(show: true),
                    titlesData: const FlTitlesData(
                        leftTitles: AxisTitles(
                            sideTitles:
                                SideTitles(showTitles: true, reservedSize: 38)),
                        bottomTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false))),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: Theme.of(context).colorScheme.primary,
                          barWidth: 3,
                          dotData: const FlDotData(show: true))
                    ])))));
  }

  Widget _articles(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
        future: _articlesRequest,
        builder: (context, s) {
          final items = (s.data?['data'] as List?) ?? [];
          final categories = [
            'Semua',
            ...items
                .map((item) => item['kategori']?.toString() ?? 'Umum')
                .toSet()
          ];
          final filtered = items.where((item) {
            final category = item['kategori']?.toString() ?? 'Umum';
            final matchesCategory =
                _articleCategory == 'Semua' || category == _articleCategory;
            final query = _articleQuery.toLowerCase();
            final matchesQuery = query.isEmpty ||
                item['judul'].toString().toLowerCase().contains(query) ||
                category.toLowerCase().contains(query) ||
                item['isi'].toString().toLowerCase().contains(query);
            return matchesCategory && matchesQuery;
          }).toList();
          final topLevel = !Navigator.of(context).canPop();
          return Scaffold(
              appBar: topLevel ? null : AppBar(title: Text(widget.title)),
              body: s.hasError
                  ? Center(child: Text('Gagal memuat artikel: ${s.error}'))
                  : s.connectionState != ConnectionState.done
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                          ? const Center(child: Text('Belum ada artikel.'))
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              children: [
                                if (topLevel)
                                  const SectionHeader(
                                      title: 'Artikel Kesehatan'),
                                TextField(
                                  onChanged: (value) => setState(
                                      () => _articleQuery = value.trim()),
                                  decoration: const InputDecoration(
                                    hintText: 'Cari artikel kesehatan…',
                                    prefixIcon: Icon(Icons.search_rounded),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: categories.map((category) {
                                      final selected =
                                          category == _articleCategory;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: ChoiceChip(
                                          label: Text(category),
                                          selected: selected,
                                          onSelected: (_) => setState(() =>
                                              _articleCategory = category),
                                          showCheckmark: false,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (filtered.isEmpty)
                                  const Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(24),
                                      child: Text(
                                          'Artikel tidak ditemukan. Coba kata pencarian lain.',
                                          textAlign: TextAlign.center),
                                    ),
                                  ),
                                ...filtered.map((article) => Card(
                                      child: ExpansionTile(
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              const Color(0xffe2f7f2),
                                          child: Icon(
                                              Icons.health_and_safety_outlined,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary),
                                        ),
                                        title: Text(article['judul'].toString(),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600)),
                                        subtitle: Text(
                                            article['kategori'].toString()),
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                18, 0, 18, 18),
                                            child:
                                                Text(article['isi'].toString()),
                                          ),
                                        ],
                                      ),
                                    )),
                              ],
                            ));
        });
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }
}
