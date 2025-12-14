// lib/pages/about_page.dart

import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Sobre o App")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Dose Certa PRO",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold, color: cs.primary),
            ),
            const SizedBox(height: 8),
            Text(
              "Aplicativo premium para cálculo profissional de doses, "
              "com suporte a mg/kg, mcg/kg, UI/kg, concentração avançada, potência mg↔UI e PDF profissional.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: cs.onSurface.withOpacity(0.8),
                  ),
            ),
            const SizedBox(height: 32),
            Text(
              "Criado por:",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text("Vitor Gustavo Furian",
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 6),
            Text(
              "Aplicativo desenvolvido com foco em segurança, precisão e agilidade clínica.",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Spacer(),
            Center(
              child: Text(
                "Versão PRO 1.0.0",
                style: TextStyle(color: cs.primary, fontSize: 12),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
