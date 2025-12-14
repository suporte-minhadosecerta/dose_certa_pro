// lib/pages/roteador_inicial.dart
//
// Roteia o usuário para a tela correta ao abrir o app, de acordo com:
//
// 1) Onboarding já exibido?
// 2) Cadastro profissional completo?
// 3) Termos aceitos? (perfil OU SharedPreferences)
// 4) Assinatura digital válida?
//
// Fluxo desejado:
//
// OnboardingPage
//   ⬇
// CadastroProfissionalPage
//   ⬇
// PolicyPage (termo)
//   ⬇
// SignaturePage (captura a assinatura)
//   ⬇
// Salva flag aceitouTermo = true no SharedPreferences
//   ⬇
// HomeProScreen

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_prefs_keys.dart';
import '../models/perfil_profissional.dart';

import 'onboarding_page.dart';
import 'cadastro_profissional_page.dart';
import 'signature_page.dart';
import 'policy_page.dart';
import 'home_pro_screen.dart';
import 'perfil_profissional_storage.dart';

class RoteadorInicial extends StatelessWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const RoteadorInicial({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  Future<Widget> _resolverFluxo() async {
    final prefs = await SharedPreferences.getInstance();

    // 1) Se o onboarding já foi exibido pelo menos uma vez
    final bool onboardingJaVisto =
        prefs.getBool(AppPrefsKeys.onboardingExibido) ?? false;

    // 2) Carrega o perfil profissional (se já salvo)
    final PerfilProfissional? perfil =
        await PerfilProfissionalStorage.carregarPerfil();

    // 3) Flag de aceite do termo salva no SharedPreferences
    //
    // Esta chave é marcada como true ao final da SignaturePage,
    // quando o usuário confirma a assinatura digital.
    final bool aceitouTermoPrefs =
        prefs.getBool(AppPrefsKeys.aceitouTermo) ?? false;

    // ===================== REGRAS DE ROTEAMENTO =====================

    // 1) Nunca viu onboarding → vai para Onboarding
    if (!onboardingJaVisto) {
      return const OnboardingPage();
    }

    // 2) Sem perfil ou cadastro incompleto → força cadastro profissional
    if (perfil == null || !perfil.cadastroCompleto) {
      return const CadastroProfissionalPage();
    }

    // 3) Termos ainda não aceitos (nem no perfil nem nas prefs) → PolicyPage
    //
    // - termosEmDia / termsAceitos: flags armazenadas no próprio perfil
    // - aceitouTermoPrefs: flag global salva ao concluir a assinatura
    final bool termosOk =
        (perfil.termosEmDia || perfil.termsAceitos) || aceitouTermoPrefs;

    if (!termosOk) {
      // Aqui entra o fluxo:
      // CadastroProfissionalPage -> PolicyPage -> SignaturePage
      return const PolicyPage();
    }

    // 4) Termos ok, mas sem assinatura digital válida → SignaturePage
    //
    // Isso cobre cenários de migração ou estados antigos, em que
    // o termo já conste como aceito, mas não exista assinatura válida.
    if (!perfil.assinaturaValida) {
      return const SignaturePage();
    }

    // 5) Tudo certo → Home PRO (calculadora liberada)
    return HomeProScreen(
      onToggleTheme: onToggleTheme,
      themeMode: themeMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _resolverFluxo(),
      builder: (context, snapshot) {
        // Enquanto resolve o fluxo, mostra um loading
        if (snapshot.connectionState != ConnectionState.done ||
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Quando o futuro termina, mostra a tela correta
        return snapshot.data!;
      },
    );
  }
}
