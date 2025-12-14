import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/favorite_dose.dart';
import '../widgets/premium_page_transition.dart';
import '../widgets/app_logo.dart';

import '../models/perfil_profissional.dart';
import 'perfil_profissional_storage.dart';
import 'cadastro_profissional_page.dart';
import 'policy_page.dart';
import 'dose_calculator_page.dart';
import 'favorite_list_page.dart';
import 'sobre_page.dart';
import 'signature_page.dart';
import '../utils/app_prefs_keys.dart';

class HomeProScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const HomeProScreen({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  Future<bool> _garantirFluxoCompleto(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    PerfilProfissional? perfil =
        await PerfilProfissionalStorage.carregarPerfil();

    if (!context.mounted) return false;

    // ---------------------------
    // 1) Cadastro profissional completo
    // ---------------------------
    if (perfil == null || !perfil.cadastroCompleto) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Antes de usar a calculadora, cadastre seus dados profissionais.',
          ),
        ),
      );

      await Navigator.of(context).push(
        PremiumPageRoute(page: const CadastroProfissionalPage()),
      );

      perfil = await PerfilProfissionalStorage.carregarPerfil();
      if (!context.mounted) return false;

      if (perfil == null || !perfil.cadastroCompleto) return false;
    }

    // ---------------------------
    // 2) Termos de uso em dia (perfil OU prefs)
    // ---------------------------
    bool termosOk = (perfil.termosEmDia) ||
        (prefs.getBool(AppPrefsKeys.aceitouTermo) ?? false) ||
        (prefs.getBool(AppPrefsKeys.policyAceita) ?? false);

    if (!termosOk) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Para usar a calculadora, registre a ciência nos Termos de Uso.',
          ),
        ),
      );

      await Navigator.of(context).push(
        PremiumPageRoute(page: const PolicyPage()),
      );

      perfil = await PerfilProfissionalStorage.carregarPerfil();
      if (!context.mounted) return false;

      termosOk = (perfil?.termosEmDia ?? false) ||
          (prefs.getBool(AppPrefsKeys.aceitouTermo) ?? false) ||
          (prefs.getBool(AppPrefsKeys.policyAceita) ?? false);

      if (!termosOk) return false;
    }

    // ---------------------------
    // 3) Assinatura digital válida
    // ---------------------------
    if (!(perfil?.assinaturaValida ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Registre sua assinatura digital antes de gerar PDFs técnicos.',
          ),
        ),
      );

      await Navigator.of(context).push(
        PremiumPageRoute(page: const SignaturePage()),
      );

      perfil = await PerfilProfissionalStorage.carregarPerfil();
      if (!context.mounted) return false;

      if (!(perfil?.assinaturaValida ?? false)) return false;
    }

    // ---------------------------
    // 4) Sanity check final (corrigido)
    //    NÃO usa perfil.podeCalcular (pode divergir).
    // ---------------------------
    final cadastroOk = perfil?.cadastroCompleto ?? false;

    final termosOkFinal = (perfil?.termosEmDia ?? false) ||
        (prefs.getBool(AppPrefsKeys.aceitouTermo) ?? false) ||
        (prefs.getBool(AppPrefsKeys.policyAceita) ?? false);

    final assinaturaOk = perfil?.assinaturaValida ?? false;

    // Debug opcional (pode remover depois)
    debugPrint('--- GATE HOME ---');
    debugPrint('cadastroCompleto: $cadastroOk');
    debugPrint('termosEmDia(perfil): ${perfil?.termosEmDia}');
    debugPrint(
        'aceitouTermo(prefs): ${prefs.getBool(AppPrefsKeys.aceitouTermo)}');
    debugPrint(
        'policyAceita(prefs): ${prefs.getBool(AppPrefsKeys.policyAceita)}');
    debugPrint('assinaturaValida: $assinaturaOk');
    debugPrint('podeCalcular(perfil): ${perfil?.podeCalcular}');
    debugPrint('-----------------');

    if (!(cadastroOk && termosOkFinal && assinaturaOk)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível validar todas as etapas de segurança. '
            'Revise seus dados profissionais, termos e assinatura.',
          ),
        ),
      );
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dose Certa PRO"),
        actions: [
          IconButton(
            onPressed: onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Modo claro' : 'Modo escuro',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'prof') {
                Navigator.of(context).push(
                  PremiumPageRoute(page: const CadastroProfissionalPage()),
                );
              } else if (value == 'policy') {
                Navigator.of(context).push(
                  PremiumPageRoute(page: const PolicyPage()),
                );
              } else if (value == 'about') {
                Navigator.of(context).push(
                  PremiumPageRoute(page: const SobrePage()),
                );
              } else if (value == 'sign') {
                Navigator.of(context).push(
                  PremiumPageRoute(page: const SignaturePage()),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                  value: 'prof', child: Text("Profissional de Saúde")),
              PopupMenuItem(value: 'sign', child: Text("Assinatura Digital")),
              PopupMenuItem(value: 'policy', child: Text("Política de Uso")),
              PopupMenuItem(value: 'about', child: Text("Sobre o App")),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [cs.surface, cs.surface]
                  : [cs.primary.withOpacity(0.06), cs.surface],
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      const Center(child: AppLogo.hero()),
                      const SizedBox(height: 22),
                      Text(
                        'Precisão profissional\nem cada dose',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Cálculo avançado de dose para profissionais da saúde humana e veterinária. '
                        'Salve protocolos como favoritos e gere um PDF técnico para o prontuário.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: cs.onSurface.withOpacity(0.7),
                            ),
                      ),
                      const SizedBox(height: 28),
                      _HomeActionCard(
                        title: 'Calcular dose',
                        subtitle:
                            'Opções avançadas de dose, concentração e PDF profissional',
                        icon: Icons.calculate_outlined,
                        onTap: () async {
                          if (!await _garantirFluxoCompleto(context)) return;

                          Navigator.of(context).push(
                            PremiumPageRoute(page: const DoseCalculatorPage()),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _HomeActionCard(
                        title: 'Favoritos',
                        subtitle:
                            'Acesse rapidamente seus protocolos salvos na calculadora',
                        icon: Icons.star_outline,
                        onTap: () async {
                          if (!await _garantirFluxoCompleto(context)) return;

                          final fav =
                              await Navigator.of(context).push<FavoriteDose?>(
                            PremiumPageRoute(page: const FavoriteListPage()),
                          );

                          if (!context.mounted) return;

                          if (fav != null) {
                            Navigator.of(context).push(
                              PremiumPageRoute(
                                page: DoseCalculatorPage(initialFavorite: fav),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dose Certa • PRO',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                    Text(
                      'Sem travas, sem anúncios',
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _HomeActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    cs.surface.withOpacity(0.85),
                    cs.surfaceContainerHighest.withOpacity(0.70),
                  ]
                : [
                    cs.surface.withOpacity(0.95),
                    cs.surfaceContainerHighest.withOpacity(0.85),
                  ],
          ),
          border: Border.all(
            color: cs.primary.withOpacity(0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    cs.primary.withOpacity(0.95),
                    cs.primary.withOpacity(0.75),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withOpacity(0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, size: 22, color: cs.onPrimary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.3,
                      color: cs.onSurface.withOpacity(0.70),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 22),
          ],
        ),
      ),
    );
  }
}
