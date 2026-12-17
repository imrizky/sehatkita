import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'services/api_service.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

void main() => runApp(ChangeNotifierProvider(
    create: (_) => AppProvider(ApiService()), child: const SehatKitaApp()));

class SehatKitaApp extends StatelessWidget {
  const SehatKitaApp({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final light = ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff0098b9), brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xfff1f5f8));
    final dark = ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff7edbb8), brightness: Brightness.dark),
        useMaterial3: true);
    final button = FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size(48, 52),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600)));
    final outlinedButton = OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18))));
    final textButton = TextButtonThemeData(
        style: TextButton.styleFrom(
            minimumSize: const Size(48, 52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))));
    final cards = CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      color: Colors.white,
      shadowColor: const Color(0x180e2940),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    );
    final input = InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xff08785a), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xffb3261e), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xffb3261e), width: 2),
      ),
    );
    const navigation = NavigationBarThemeData(
      height: 76,
      elevation: 0,
      indicatorShape: StadiumBorder(),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    );
    final lightTheme = light.copyWith(
        cardTheme: cards,
        inputDecorationTheme: input,
        navigationBarTheme: navigation,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          scrolledUnderElevation: 0,
          toolbarHeight: 68,
        ),
        filledButtonTheme: button,
        outlinedButtonTheme: outlinedButton,
        textButtonTheme: textButton,
        iconButtonTheme: const IconButtonThemeData(
            style: ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(48, 48)))));
    final darkTheme = dark.copyWith(
        cardTheme: cards.copyWith(
          color: dark.colorScheme.surfaceContainerHigh,
          shadowColor: Colors.transparent,
        ),
        inputDecorationTheme: input.copyWith(
          fillColor: dark.colorScheme.surfaceContainerHighest,
        ),
        navigationBarTheme: navigation,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          scrolledUnderElevation: 0,
          toolbarHeight: 68,
        ),
        filledButtonTheme: button,
        outlinedButtonTheme: outlinedButton,
        textButtonTheme: textButton,
        iconButtonTheme: const IconButtonThemeData(
            style: ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(48, 48)))));
    return MaterialApp(
        title: 'SehatKita',
        debugShowCheckedModeBanner: false,
        themeMode: p.themeChosen
            ? (p.darkMode ? ThemeMode.dark : ThemeMode.light)
            : ThemeMode.light,
        theme: lightTheme,
        darkTheme: darkTheme,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final systemScale = media.textScaler.scale(1.0);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(systemScale * p.textScale),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const SplashScreen());
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await context.read<AppProvider>().restore();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => ok ? const HomeScreen() : const AuthScreen()));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset('assets/images/sehatkita_logo.png',
                  width: 112, height: 112, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            Text('SehatKita',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const CircularProgressIndicator()
          ]),
        ),
      );
}
