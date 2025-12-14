import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../widgets/app_logo.dart';

class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  Future<void> _openUri(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final siteUri = Uri.parse('https://www.minhadosecerta.com.br');
    final emailUri = Uri.parse(
      'mailto:suporte@minhadosecerta.com.br'
      '?subject=Dose%20Certa%20PRO%20-%20Suporte',
    );
    final instagramUri = Uri.parse('https://www.instagram.com/minhadosecerta');
    final whatsappUri = Uri.parse(
      'https://wa.me/5515981077777'
      '?text=Ol%C3%A1%2C%20estou%20usando%20o%20Dose%20Certa%20PRO%20e%20gostaria%20de%20tirar%20uma%20d%C3%BAvida.',
    );
    final politicaPrivacidadeUri = Uri.parse(
      'https://www.minhadosecerta.com.br/politica-de-privacidade',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o Dose Certa PRO')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 140, child: AppLogo.small()),
              const SizedBox(height: 24),
              Text(
                'Sobre o aplicativo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'O Dose Certa PRO é uma ferramenta desenvolvida especialmente para '
                'profissionais da saúde humana e veterinária, oferecendo precisão, '
                'agilidade e segurança no cálculo de doses de medicamentos. '
                'Com PDF profissional, favoritos, identificação completa e recursos exclusivos, '
                'o app apoia decisões clínicas com responsabilidade e confiabilidade.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Text(
                'Parceria e desenvolvimento',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'O aplicativo Dose Certa foi desenvolvido em parceria entre:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '• V G FURIAN INFORMÁTICA LTDA – CNPJ 07.064.045/0001-79\n'
                '• CM Vet Mariana Furian Sandei & Cia LTDA – CNPJ 26.420.945/0001-56',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.9),
                    ),
              ),
              const SizedBox(height: 24),
              Text(
                'Responsável técnica',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Médica-veterinária Mariana Furian Sandei\n'
                '  CRMV-SP 29471',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Text(
                'Contato e suporte',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: cs.outlineVariant.withOpacity(0.6)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.public),
                      title: const Text('Site oficial'),
                      subtitle: const Text('www.minhadosecerta.com.br'),
                      onTap: () => _openUri(context, siteUri),
                    ),
                    const Divider(height: 0),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('E-mail de suporte'),
                      subtitle: const Text('suporte@minhadosecerta.com.br'),
                      onTap: () => _openUri(context, emailUri),
                    ),
                    const Divider(height: 0),
                    ListTile(
                      leading: const Icon(Icons.alternate_email),
                      title: const Text('Instagram'),
                      subtitle: const Text('@minhadosecerta'),
                      onTap: () => _openUri(context, instagramUri),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Acesse pelo QR Code',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: cs.outlineVariant.withOpacity(0.6)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 4),
                        QrImageView(
                          data: 'https://www.minhadosecerta.com.br',
                          version: QrVersions.auto,
                          size: 140,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aponte a câmera para instalar ou saber mais',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurface.withOpacity(0.7),
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openUri(context, whatsappUri),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Suporte via WhatsApp'),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Política de Privacidade',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openUri(context, politicaPrivacidadeUri),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.description_outlined,
                          size: 20, color: cs.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Consulte a Política de Privacidade completa em nosso site.',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: cs.primary,
                                    decoration: TextDecoration.underline,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Aviso importante',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'O Dose Certa PRO não substitui o julgamento clínico, o conhecimento técnico '
                'nem as diretrizes oficiais de cada área da saúde. Ele é uma ferramenta de apoio '
                'ao profissional devidamente habilitado, que deve sempre validar e conferir cada cálculo, '
                'parâmetro e registro inserido no aplicativo.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.8),
                    ),
              ),
              const SizedBox(height: 24),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  String versaoTexto = 'Versão do app: —';
                  if (snapshot.hasData) {
                    final info = snapshot.data!;
                    versaoTexto =
                        'Versão do app: ${info.version} (${info.buildNumber})';
                  }

                  return Column(
                    children: [
                      Text(
                        versaoTexto,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withOpacity(0.7),
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dose Certa PRO • Precisão profissional em cada dose',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withOpacity(0.6),
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
