// lib/main.dart
import 'package:flutter/material.dart';

import 'pages/animated_splash_page.dart';
import 'pages/home_pro_screen.dart';
import 'pages/onboarding_page.dart';
import 'pages/cadastro_profissional_page.dart';
import 'pages/signature_page.dart';
import 'pages/policy_page.dart';
import 'pages/termo_assinado_page.dart';
import 'pages/roteador_inicial.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DoseCertaProApp());
}

class DoseCertaProApp extends StatefulWidget {
  const DoseCertaProApp({super.key});

  @override
  State<DoseCertaProApp> createState() => _DoseCertaProAppState();
}

class _DoseCertaProAppState extends State<DoseCertaProApp> {
  ThemeMode _themeMode = ThemeMode.system;
  bool _showSplash = true;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget home = _showSplash
        ? AnimatedSplashPage(
            onFinished: () {
              setState(() => _showSplash = false);
            },
          )
        : RoteadorInicial(
            themeMode: _themeMode,
            onToggleTheme: _toggleTheme,
          );

    return MaterialApp(
      title: 'Dose Certa PRO',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,

      // ✅ agora o tema vem do AppTheme (sem duplicar)
      theme: AppTheme.light(),
      // se você tiver AppTheme.dark(), use aqui. Se não tiver, pode manter light() por enquanto.
      // darkTheme: AppTheme.dark(),
      darkTheme: AppTheme.light(),

      home: home,
      routes: {
        '/onboarding': (_) => const OnboardingPage(),
        '/cadastro-profissional': (_) => const CadastroProfissionalPage(),
        '/assinatura': (_) => const SignaturePage(),
        '/termo-uso': (_) => const PolicyPage(),
        '/termo-assinado': (_) => const TermoAssinadoPage(),
        '/main': (_) => HomeProScreen(
              onToggleTheme: _toggleTheme,
              themeMode: _themeMode,
            ),
      },
    );
  }
}
