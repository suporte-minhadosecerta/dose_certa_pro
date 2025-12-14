import 'package:flutter/material.dart';

class PoliticaUsoPage extends StatelessWidget {
  const PoliticaUsoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Política de Uso'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Política de Uso e Termo de Responsabilidade',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'O Dose Certa PRO é uma ferramenta de apoio à decisão clínica. '
              'Seu objetivo é auxiliar profissionais da saúde no cálculo de doses, '
              'concentrações e volumes, oferecendo praticidade e precisão.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Limitações',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '• Este aplicativo NÃO substitui avaliação, conduta ou julgamento clínico.\n'
              '• O usuário é integralmente responsável pela conferência dos valores inseridos.\n'
              '• O Dose Certa PRO não realiza diagnósticos, não indica tratamentos e não substitui protocolos oficiais.\n'
              '• As informações devem sempre ser confirmadas com bula, literatura técnica e diretrizes da instituição.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Responsabilidade do Usuário',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ao utilizar este aplicativo, o profissional declara que possui competência legal '
              'e técnica para interpretar as informações calculadas e aplicá-las corretamente '
              'no contexto clínico correspondente.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Isenção de Responsabilidade',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Os desenvolvedores não se responsabilizam por eventuais erros de entrada de dados, '
              'cálculos realizados de forma inadequada ou uso indevido das informações geradas. '
              'O profissional é responsável pela conferência final das doses.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'Recomendação',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sempre revise os valores antes da administração, consulte a bula e siga os '
              'protocolos da sua instituição.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 30),
            Text(
              'Dose Certa PRO – Ferramenta de apoio para profissionais da saúde.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: cs.primary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
