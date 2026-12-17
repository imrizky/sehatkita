import 'package:flutter/material.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _mascotController;
  final Set<int> _completed = {};
  int? _openLesson;

  static const _lessons = <_Lesson>[
    _Lesson(
      title: 'Tangan bersih, badan sehat',
      subtitle: 'Belajar cuci tangan dengan benar',
      emoji: '🫧',
      color: Color(0xffdff7f2),
      iconColor: Color(0xff087c70),
      steps: [
        'Basahi tangan dengan air bersih.',
        'Pakai sabun, lalu gosok telapak tangan.',
        'Bersihkan sela jari, punggung tangan, dan kuku.',
        'Bilas sampai bersih dan keringkan.',
      ],
      question: 'Kapan sebaiknya kita mencuci tangan?',
      answers: ['Sebelum makan', 'Hanya saat tangan terlihat kotor'],
      correctIndex: 0,
    ),
    _Lesson(
      title: 'Warna-warni di piringku',
      subtitle: 'Makanan beragam bantu tubuh tumbuh',
      emoji: '🥗',
      color: Color(0xfffff0d8),
      iconColor: Color(0xffa45d00),
      steps: [
        'Pilih makanan pokok seperti nasi, jagung, atau kentang.',
        'Tambahkan lauk, sayur, dan buah yang beragam.',
        'Makan secukupnya dan nikmati dengan perlahan.',
      ],
      question: 'Apa yang membuat isi piring lebih beragam?',
      answers: ['Hanya makan satu jenis makanan', 'Ada lauk, sayur, dan buah'],
      correctIndex: 1,
    ),
    _Lesson(
      title: 'Ayo minum air',
      subtitle: 'Ingat minum saat beraktivitas',
      emoji: '💧',
      color: Color(0xffe2f2ff),
      iconColor: Color(0xff0875b7),
      steps: [
        'Pilih air putih sebagai minuman sehari-hari.',
        'Minum setelah bermain dan saat merasa haus.',
        'Bawa botol minum bersih jika bepergian.',
      ],
      question: 'Minuman apa yang baik dibawa saat bermain?',
      answers: ['Air putih', 'Minuman sangat manis'],
      correctIndex: 0,
    ),
    _Lesson(
      title: 'Gerak, istirahat, dan tidur',
      subtitle: 'Tubuh perlu bergerak dan beristirahat',
      emoji: '🌙',
      color: Color(0xffeeeaff),
      iconColor: Color(0xff6250ac),
      steps: [
        'Pilih permainan aktif yang kamu sukai.',
        'Beristirahat jika tubuh terasa lelah.',
        'Biasakan tidur cukup dengan waktu tidur yang teratur.',
      ],
      question: 'Apa yang dilakukan jika tubuh terasa lelah?',
      answers: ['Terus bermain tanpa henti', 'Beristirahat sejenak'],
      correctIndex: 1,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _mascotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _mascotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / _lessons.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Belajar Sehat')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _welcomeCard(context),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text('Pilih pelajaran',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Text('${_completed.length}/${_lessons.length} selesai',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < _lessons.length; i++) _lessonCard(context, i),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Belajar sehat bisa dilakukan sedikit demi sedikit. Kalau ada yang membuatmu khawatir, ceritakan kepada orang tua atau orang dewasa yang kamu percaya.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff09a9c4), Color(0xff10ae8b)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Petualangan sehat dimulai! ✨',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 7),
                const Text(
                  'Belajar kebiasaan baik lewat cerita singkat dan kuis seru.',
                  style: TextStyle(color: Colors.white, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _AnimatedHealthMascot(controller: _mascotController),
        ],
      ),
    );
  }

  Widget _lessonCard(BuildContext context, int index) {
    final lesson = _lessons[index];
    final done = _completed.contains(index);
    final open = _openLesson == index;
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => setState(() => _openLesson = open ? null : index),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: lesson.color, shape: BoxShape.circle),
                    child: Text(lesson.emoji,
                        style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lesson.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text(lesson.subtitle,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    done
                        ? Icons.check_circle
                        : (open ? Icons.expand_less : Icons.expand_more),
                    color: done ? const Color(0xff13845e) : lesson.iconColor,
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Text('Ayo coba!',
                            style: TextStyle(
                                color: lesson.iconColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 17)),
                        const SizedBox(height: 8),
                        for (var step = 0; step < lesson.steps.length; step++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: lesson.color,
                                  child: Text('${step + 1}',
                                      style: TextStyle(
                                          color: lesson.iconColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12)),
                                ),
                                const SizedBox(width: 9),
                                Expanded(child: Text(lesson.steps[step])),
                              ],
                            ),
                          ),
                        const SizedBox(height: 7),
                        Text(lesson.question,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        for (var answer = 0;
                            answer < lesson.answers.length;
                            answer++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: done
                                    ? null
                                    : () => _answer(context, index, answer),
                                child: Text(lesson.answers[answer]),
                              ),
                            ),
                          ),
                        if (done)
                          const Row(
                            children: [
                              Icon(Icons.stars_rounded,
                                  color: Color(0xffd58a00)),
                              SizedBox(width: 6),
                              Text('Hebat! Lencana belajar didapat.',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xff087c55))),
                            ],
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  void _answer(BuildContext context, int lessonIndex, int answerIndex) {
    final lesson = _lessons[lessonIndex];
    if (answerIndex == lesson.correctIndex) {
      setState(() => _completed.add(lessonIndex));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Betul! Kamu mendapat satu bintang ⭐')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum tepat. Yuk baca lagi lalu coba!')),
      );
    }
  }
}

class _AnimatedHealthMascot extends StatelessWidget {
  const _AnimatedHealthMascot({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final bounce = controller.value;
        return SizedBox(
          width: 94,
          height: 104,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 4 + 12 * bounce,
                left: 4,
                child: Transform.rotate(
                  angle: bounce * 0.8,
                  child: const Icon(Icons.star_rounded,
                      color: Color(0xffffd45e), size: 27),
                ),
              ),
              Positioned(
                top: 12 + 12 * (1 - bounce),
                right: 0,
                child: const Text('💧', style: TextStyle(fontSize: 21)),
              ),
              Positioned(
                bottom: 10 + 10 * bounce,
                left: 2,
                child: Transform.scale(
                  scale: .8 + .35 * bounce,
                  child: const Text('💚', style: TextStyle(fontSize: 20)),
                ),
              ),
              Positioned(
                bottom: 5,
                right: 1,
                child: Transform.rotate(
                  angle: -bounce * .55,
                  child: const Icon(Icons.auto_awesome_rounded,
                      color: Color(0xffffe27b), size: 22),
                ),
              ),
              Transform.translate(
                offset: Offset(0, -12 * bounce),
                child: Transform.rotate(
                  angle: -.12 + .24 * bounce,
                  child: Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: Color(0x44ffffff), shape: BoxShape.circle),
                    child: const Text('🦸', style: TextStyle(fontSize: 54)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Lesson {
  const _Lesson({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.iconColor,
    required this.steps,
    required this.question,
    required this.answers,
    required this.correctIndex,
  });

  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final Color iconColor;
  final List<String> steps;
  final String question;
  final List<String> answers;
  final int correctIndex;
}
