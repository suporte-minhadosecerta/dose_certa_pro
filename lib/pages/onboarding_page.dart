// lib/pages/onboarding_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _page = 0;

  Future<void> _finalizar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_exibido", true);

    if (!mounted) return;

    // Depois do onboarding, ir para o cadastro do profissional
    Navigator.of(context).pushReplacementNamed("/cadastro-profissional");
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Botão "Pular" no topo direito
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finalizar,
                  child: const Text("Pular"),
                ),
              ),
            ),

            // Páginas do onboarding
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _buildPage(
                    img: Icons.medical_services_outlined,
                    title: "Bem-vindo ao Dose Certa PRO",
                    text:
                        "Calcule rapidamente doses seguras, organize concentrações e aplique com precisão.",
                    theme: theme,
                  ),
                  _buildPage(
                    img: Icons.calculate_outlined,
                    title: "Cálculo de Dose Avançado",
                    text:
                        "mg/kg, mcg/kg, UI/kg, % m/v, UI/mL e muito mais. Converta automaticamente mg ↔ UI.",
                    theme: theme,
                  ),
                  _buildPage(
                    img: Icons.picture_as_pdf_outlined,
                    title: "PDF Profissional com Assinatura",
                    text:
                        "Seu nome, registro e assinatura digital nos PDFs. Compartilhe via WhatsApp ou prontuário.",
                    theme: theme,
                  ),
                ],
              ),
            ),

            // INDICADORES (bolinhas)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: active ? 24 : 10,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: active
                        ? theme.colorScheme.primary
                        : theme.colorScheme.primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),

            // Botão “Próximo” ou “Começar agora”
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_page < 2) {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    } else {
                      _finalizar();
                    }
                  },
                  child: Text(_page == 2 ? "Começar agora" : "Próximo"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage({
    required IconData img,
    required String title,
    required String text,
    required ThemeData theme,
  }) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(img, size: 120, color: theme.colorScheme.primary),
          const SizedBox(height: 40),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
