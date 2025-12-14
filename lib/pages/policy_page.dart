// lib/pages/policy_page.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/perfil_profissional.dart';
import 'perfil_profissional_storage.dart';
import '../utils/policy_pdf_generator.dart';
import '../utils/app_prefs_keys.dart';

class PolicyPage extends StatefulWidget {
  const PolicyPage({super.key});

  @override
  State<PolicyPage> createState() => _PolicyPageState();
}

class _PolicyPageState extends State<PolicyPage> {
  PerfilProfissional? _perfil;
  bool _carregando = true;

  bool _aceitouTermos = false;
  DateTime? _dataAceite;

  static const _prefsKeyAceiteLegacy = 'policy_uso_aceite';
  static const _prefsKeyDataAceiteLegacy = 'policy_uso_aceite_data';

  // ✅ controle de scroll para liberar o botão só no fim
  final ScrollController _scrollCtrl = ScrollController();
  bool _scrolledToBottom = false;

  @override
  void initState() {
    super.initState();
    _carregarDados();

    _scrollCtrl.addListener(_onScroll);

    // Se o conteúdo não tiver scroll (cabe tudo na tela), libera automaticamente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      if (_scrollCtrl.position.maxScrollExtent == 0) {
        if (mounted) setState(() => _scrolledToBottom = true);
      }
    });
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;

    const tolerance = 24.0; // evita ficar “faltando 1px”
    final pos = _scrollCtrl.position;

    final reachedBottom = pos.pixels >= (pos.maxScrollExtent - tolerance);

    if (reachedBottom != _scrolledToBottom) {
      setState(() => _scrolledToBottom = reachedBottom);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final perfilCarregado = await PerfilProfissionalStorage.carregarPerfil();

    bool aceitou = false;
    DateTime? data;

    // 1) Primeiro tenta pelo perfil (mais confiável)
    if (perfilCarregado != null &&
        (perfilCarregado.termosEmDia || perfilCarregado.termsAceitos)) {
      aceitou = true;
      data = perfilCarregado.dataCienciaTermos;
    } else {
      // 2) Chaves novas
      aceitou = prefs.getBool(AppPrefsKeys.policyAceita) ?? false;
      final dNova = prefs.getString(AppPrefsKeys.policyDataAceite);
      if (dNova != null) data = DateTime.tryParse(dNova);

      // 3) Chaves antigas (fallback)
      if (!aceitou || data == null) {
        final aceitouLegacy = prefs.getBool(_prefsKeyAceiteLegacy) ?? false;
        final dLegacy = prefs.getString(_prefsKeyDataAceiteLegacy);

        if (aceitouLegacy) aceitou = true;
        if (dLegacy != null) data ??= DateTime.tryParse(dLegacy);
      }
    }

    setState(() {
      _perfil = perfilCarregado;
      _aceitouTermos = aceitou;
      _dataAceite = data;
      _carregando = false;

      // ✅ se já aceitou, não precisamos controlar o scroll do botão
      if (_aceitouTermos) _scrolledToBottom = true;
    });
  }

  String _formatarDataHora(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} às ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _registrarAceite() async {
    final perfilAtual = await PerfilProfissionalStorage.carregarPerfil();
    if (perfilAtual == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastre seu perfil profissional antes do aceite.'),
        ),
      );
      return;
    }

    final confirmado = await showDialog<bool>(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: const Text('Confirmar ciência'),
              content: const Text(
                'Ao confirmar, você declara que leu e concorda com os Termos de Uso.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirmar'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmado) return;

    final agora = DateTime.now();
    final prefs = await SharedPreferences.getInstance();

    // NOVO formato (oficial)
    await prefs.setBool(AppPrefsKeys.policyAceita, true);
    await prefs.setString(
      AppPrefsKeys.policyDataAceite,
      agora.toIso8601String(),
    );

    // LEGADO
    await prefs.setBool(_prefsKeyAceiteLegacy, true);
    await prefs.setString(
      _prefsKeyDataAceiteLegacy,
      agora.toIso8601String(),
    );

    // Atualiza perfil
    final perfilAtualizado = perfilAtual.copyWith(
      termsAceitos: true,
      dataCienciaTermos: agora,
    );
    await PerfilProfissionalStorage.salvarPerfil(perfilAtualizado);

    setState(() {
      _perfil = perfilAtualizado;
      _aceitouTermos = true;
      _dataAceite = agora;
    });

    if (!mounted) return;

    // 👉 Após aceitar o termo, vai para a tela de assinatura
    Navigator.pushReplacementNamed(context, '/assinatura');
  }

  Future<void> _gerarPdfPolitica() async {
    await gerarPolicyPDF(context, _textoPoliticaCompleta);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final bool podeHabilitarBotao =
        !_carregando && !_aceitouTermos && _scrolledToBottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Política de Uso'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _gerarPdfPolitica,
          ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAviso(cs),
                  const SizedBox(height: 16),

                  // ✅ Card da política agora inclui (no fim) o bloco “assinado”
                  _buildCardPolitica(context, cs),

                  const SizedBox(height: 20),

                  if (!_aceitouTermos) ...[
                    Text(
                      'Leia atentamente a Política de Uso. '
                      'Ao concluir a leitura (role até o final), toque no botão abaixo para registrar sua ciência.',
                      style: TextStyle(
                        color: cs.onSurface.withOpacity(0.7),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!_scrolledToBottom)
                      Row(
                        children: [
                          Icon(Icons.swipe_up_rounded,
                              size: 18, color: cs.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Role até o final para habilitar a confirmação.',
                              style: TextStyle(
                                color: cs.onSurface.withOpacity(0.65),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],

                  if (_aceitouTermos) ...[
                    const SizedBox(height: 16),
                    _buildMensagemJaAceitou(cs),
                  ],

                  const SizedBox(height: 80),
                ],
              ),
            ),
      bottomNavigationBar: _carregando || _aceitouTermos
          ? null
          : SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Li e concordo com os Termos de Uso'),
                    onPressed: podeHabilitarBotao ? _registrarAceite : null,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildAviso(ColorScheme cs) {
    if (_perfil != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cs.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.verified_user, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Os termos abaixo se aplicam ao profissional cadastrado.',
                style: TextStyle(
                  color: cs.onSurface.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Cadastre seu perfil profissional para prosseguir.',
              style: TextStyle(
                color: Colors.orange.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPolitica(BuildContext ctx, ColorScheme cs) {
    final theme = Theme.of(ctx);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _textoPoliticaCompleta,
              style: theme.textTheme.bodyMedium,
            ),

            // ✅ “junto ao texto no fim”: bloco de assinatura no rodapé do mesmo card
            if (_aceitouTermos) ...[
              const SizedBox(height: 18),
              Divider(color: cs.outlineVariant),
              const SizedBox(height: 10),
              _buildBlocoAssinadoNoFim(cs),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBlocoAssinadoNoFim(ColorScheme cs) {
    final perfil = _perfil;
    final dt = _dataAceite != null ? _formatarDataHora(_dataAceite!) : '—';

    // Se não houver perfil, ainda assim mostramos o registro (sem detalhes)
    if (perfil == null) {
      return Row(
        children: [
          Icon(Icons.verified, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Documento com ciência registrada em $dt.',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.75),
                fontSize: 13,
              ),
            ),
          ),
        ],
      );
    }

    final path = perfil.assinaturaPath;
    final temAssinatura =
        path != null && path.trim().isNotEmpty && File(path).existsSync();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.verified, color: cs.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Assinatura e ciência do profissional',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withOpacity(0.35),
            border: Border.all(color: cs.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              if (temAssinatura)
                SizedBox(
                  height: 90,
                  child: Image.file(File(path), fit: BoxFit.contain),
                )
              else
                Container(
                  height: 90,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cs.surface.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Text(
                    'Assinatura não encontrada neste dispositivo.',
                    style: TextStyle(
                      color: cs.onSurface.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Container(
                width: 240,
                padding: const EdgeInsets.only(top: 6),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(width: 0.7),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      perfil.nome,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    if ((perfil.especialidade ?? '').isNotEmpty)
                      Text(
                        perfil.especialidade!,
                        textAlign: TextAlign.center,
                      ),
                    if ((perfil.tipoRegistro ?? '').isNotEmpty ||
                        (perfil.numeroRegistro ?? '').isNotEmpty)
                      Text(
                        '${perfil.tipoRegistro ?? ''} ${perfil.numeroRegistro ?? ''}',
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ciência registrada em\n$dt',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: cs.onSurface.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMensagemJaAceitou(ColorScheme cs) {
    final txt = _dataAceite != null
        ? _formatarDataHora(_dataAceite!)
        : 'data não disponível';

    return Row(
      children: [
        Icon(Icons.check_circle, color: cs.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Ciência registrada em $txt.',
            style: TextStyle(
              color: cs.onSurface.withOpacity(0.75),
            ),
          ),
        ),
      ],
    );
  }

  String get _textoPoliticaCompleta => '''
Política de Uso – Dose Certa PRO

1. Finalidade do aplicativo
O Dose Certa PRO é uma ferramenta de apoio ao cálculo de doses de medicamentos, destinada a profissionais da área da saúde humana e veterinária.
O objetivo do aplicativo é facilitar o dia a dia do profissional, automatizando cálculos e gerando documentos técnicos (como PDFs) com os parâmetros inseridos pelo próprio usuário.

O Dose Certa PRO não substitui o raciocínio clínico, o julgamento profissional, a leitura de bulas, protocolos, diretrizes ou normas institucionais.

2. Público-alvo
O uso do Dose Certa PRO é destinado exclusivamente a:
- Médicos e médicas, bem como demais prescritores habilitados;
- Profissionais de saúde sob supervisão, quando permitido pela legislação;
- Médicos(as) veterinários(as) e equipe técnica vinculada.

Ao utilizar o aplicativo, o usuário declara ser profissional da área da saúde ou atuar sob supervisão legalmente permitida pelo seu conselho de classe e pela legislação vigente.

3. Funcionamento geral
O aplicativo permite, entre outras funções:
- Inserir dados de peso, concentração, dose, volume e demais parâmetros necessários ao cálculo;
- Utilizar diferentes unidades de dose e concentração;
- Salvar protocolos como favoritos para uso recorrente;
- Gerar documentos técnicos em PDF com as informações inseridas pelo profissional;
- Registrar dados de identificação do profissional para exibição nos documentos gerados.

Todos os resultados apresentados são calculados a partir dos dados fornecidos pelo usuário, que permanece integralmente responsável pela veracidade e adequação das informações inseridas.

4. Limitações e responsabilidades

4.1. Não se trata de prescrição médica
O Dose Certa PRO não realiza diagnóstico, não sugere tratamentos e não prescreve medicamentos.
A escolha do medicamento, da dose, da via de administração, do intervalo de uso e dos demais detalhes terapêuticos é de responsabilidade exclusiva do profissional.

4.2. Responsabilidade do profissional
É responsabilidade do usuário:
- Verificar se a dose calculada é compatível com a bula, protocolos institucionais e diretrizes atualizadas;
- Confirmar contraindicações, interações medicamentosas e ajustes de dose em situações especiais (insuficiência renal, hepática, idade extrema etc.);
- Garantir a correção dos dados de entrada (peso, concentração, unidade, diluição, volume final etc.);
- Realizar conferência final antes de prescrever ou administrar qualquer medicamento.

O desenvolvedor do Dose Certa PRO não se responsabiliza por:
- Erros de digitação ou de interpretação cometidos pelo usuário;
- Uso inadequado do aplicativo para além das finalidades aqui descritas;
- Danos, prejuízos ou eventos adversos decorrentes de decisões clínicas ou terapêuticas baseadas, total ou parcialmente, nas informações fornecidas pelo app.

4.3. Caráter de apoio
Os resultados exibidos devem ser sempre confrontados com:
- Bula oficial do medicamento;
- Diretrizes e protocolos locais ou nacionais;
- Normas do serviço de saúde em que o profissional atua;
- Bom senso clínico e experiência do profissional.

5. Privacidade e armazenamento de dados

5.1. Dados do profissional
O aplicativo pode armazenar localmente, no dispositivo do usuário, dados como:
- Nome completo;
- Registro profissional (CRM, CRF, CRV etc.);
- Especialidade ou área de atuação;
- Dados de contato profissional;
- Assinatura digital gerada no próprio app;
- Protocolos e doses favoritos.

Esses dados são utilizados exclusivamente para:
- Preencher automaticamente campos dentro do aplicativo;
- Identificar o profissional nos documentos técnicos gerados (por exemplo, PDF).

5.2. Armazenamento local
As informações cadastradas e a assinatura digital são armazenadas localmente no dispositivo do usuário.
O aplicativo, em sua versão atual, não envia esses dados para servidores externos nem faz uso deles para fins de marketing ou compartilhamento com terceiros.

A segurança física do dispositivo (senha, bloqueio de tela, criptografia, backup em nuvem etc.) é de responsabilidade do usuário.

6. Assinatura digital
A assinatura digital registrada no Dose Certa PRO:
- É utilizada apenas para identificar documentos técnicos gerados pelo próprio usuário;
- Fica armazenada localmente no dispositivo;
- Não é transmitida a servidores externos nem utilizada para qualquer outra finalidade.
''';
}
