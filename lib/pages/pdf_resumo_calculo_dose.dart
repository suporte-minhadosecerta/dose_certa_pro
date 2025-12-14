import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/perfil_profissional.dart';
import 'pdf_profissional_helpers.dart';

/// =======================================================
/// PDF – RESUMO DE CÁLCULO DE DOSE (VERSÃO PRO)
/// Retorna Uint8List para o caller salvar/compartilhar.
/// =======================================================

class DadosResumoDose {
  final String medicamento;

  final double? pesoKg; // null quando dose fixa
  final String tipoDose; // ex: "mg/kg", "Dose fixa (mg)", etc
  final double dosePrescrita;

  final double doseTotal;
  final double volumeMl;
  final double concentracao; // já no padrão exibido (mg/mL ou UI/mL)
  final String unidadeDose; // "mg" ou "UI"
  final String unidadeConcentracao; // "mg/mL" ou "UI/mL"

  // opcionais (conversão)
  final double? doseConvertidaUi;
  final double? uiPorMg;

  const DadosResumoDose({
    required this.medicamento,
    required this.pesoKg,
    required this.tipoDose,
    required this.dosePrescrita,
    required this.doseTotal,
    required this.volumeMl,
    required this.concentracao,
    required this.unidadeDose,
    required this.unidadeConcentracao,
    this.doseConvertidaUi,
    this.uiPorMg,
  });
}

Future<Uint8List> gerarPdfResumoCalculoDose({
  required PerfilProfissional perfil,
  required DadosResumoDose dados,
}) async {
  final pdf = pw.Document();

  // ✅ Logo (asset) - use rootBundle, não File(...)
  final logoBytes = (await rootBundle.load('assets/branding/logo_app.png'))
      .buffer
      .asUint8List();
  final logoImage = pw.MemoryImage(logoBytes);

  // ✅ Assinatura (corrigida)
  final assinaturaBytes = carregarAssinaturaCorrigida(perfil);
  final assinaturaImage =
      assinaturaBytes != null ? pw.MemoryImage(assinaturaBytes) : null;

  final dataAgora = DateTime.now();
  String fmt(double v, {int dec = 2}) =>
      v.toStringAsFixed(dec).replaceAll('.', ',');

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (_) {
        return [
          pw.Stack(
            children: [
              // WATERMARK
              pw.Positioned(
                right: 40,
                top: 60,
                child: pw.Opacity(
                  opacity: 0.05,
                  child: pw.SizedBox(
                    width: 220,
                    height: 220,
                    child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                  ),
                ),
              ),

              // CONTEÚDO
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // ===============================
                  // CABEÇALHO
                  // ===============================
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.SizedBox(
                            width: 28,
                            height: 28,
                            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                          ),
                          pw.SizedBox(width: 8),
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'Dose Certa PRO',
                                style: pw.TextStyle(
                                  fontSize: 18,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.blue800,
                                ),
                              ),
                              pw.Text(
                                'Resumo de cálculo de dose',
                                style: const pw.TextStyle(
                                  fontSize: 11,
                                  color: PdfColors.grey700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            'Data: ${dataAgora.day.toString().padLeft(2, '0')}/'
                            '${dataAgora.month.toString().padLeft(2, '0')}/'
                            '${dataAgora.year}',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            dados.medicamento,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 20),

                  // ===============================
                  // IDENTIFICAÇÃO PROFISSIONAL
                  // ===============================
                  buildIdentificacaoTopo(perfil),

                  pw.SizedBox(height: 16),

                  // ===============================
                  // RESULTADO DO CÁLCULO
                  // ===============================
                  pw.Container(
                    padding: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.blue50,
                      borderRadius: pw.BorderRadius.circular(12),
                      border: pw.Border.all(
                        color: PdfColors.blue200,
                        width: 0.6,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Resultado do cálculo',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue800,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'Dose total: ${fmt(dados.doseTotal, dec: 3)} ${dados.unidadeDose}',
                        ),
                        if (dados.doseConvertidaUi != null &&
                            dados.unidadeDose != 'UI')
                          pw.Text(
                            'Equivalente (UI): ${fmt(dados.doseConvertidaUi!, dec: 3)} UI'
                            '${(dados.uiPorMg != null) ? '  (1 mg = ${fmt(dados.uiPorMg!, dec: 3)} UI)' : ''}',
                          ),
                        pw.Text(
                          'Volume a aplicar: ${fmt(dados.volumeMl, dec: 3)} mL',
                        ),
                        pw.Text(
                          'Concentração utilizada: ${fmt(dados.concentracao, dec: 3)} ${dados.unidadeConcentracao}',
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 16),

                  // ===============================
                  // RESUMO TÉCNICO
                  // ===============================
                  pw.Container(
                    padding: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      borderRadius: pw.BorderRadius.circular(12),
                      border: pw.Border.all(
                        color: PdfColors.grey400,
                        width: 0.6,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Resumo técnico',
                          style: pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        _linha('Medicamento:', dados.medicamento),
                        _linha('Tipo de dose:', dados.tipoDose),
                        _linha(
                          'Dose prescrita:',
                          '${fmt(dados.dosePrescrita, dec: 3)} ${_unidadePrescritaDoTexto(dados.tipoDose, dados.unidadeDose)}',
                        ),
                        if (dados.pesoKg != null)
                          _linha('Peso considerado:',
                              '${fmt(dados.pesoKg!, dec: 3)} kg'),
                        _linha(
                          'Concentração:',
                          '${fmt(dados.concentracao, dec: 3)} ${dados.unidadeConcentracao}',
                        ),
                        _linha(
                          'Dose total:',
                          '${fmt(dados.doseTotal, dec: 3)} ${dados.unidadeDose}',
                        ),
                        _linha(
                          'Volume final:',
                          '${fmt(dados.volumeMl, dec: 3)} mL',
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 20),

                  // ===============================
                  // OBSERVAÇÕES LEGAIS
                  // ===============================
                  pw.Text(
                    'Observações',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Bullet(
                    text:
                        'Este documento é uma ferramenta de apoio e não substitui protocolos oficiais, bulas ou julgamento clínico.',
                  ),
                  pw.Bullet(
                    text:
                        'Os cálculos consideram exclusivamente os valores informados no aplicativo no momento da geração.',
                  ),

                  pw.SizedBox(height: 30),

                  // ===============================
                  // ASSINATURA
                  // ===============================
                  pw.Align(
                    alignment: pw.Alignment.center,
                    child: pw.Column(
                      children: [
                        pw.Container(
                          width: 220,
                          height: 70,
                          alignment: pw.Alignment.center,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.grey400,
                              width: 0.6,
                            ),
                          ),
                          child: assinaturaImage != null
                              ? pw.Image(assinaturaImage,
                                  fit: pw.BoxFit.contain)
                              : pw.Text(
                                  'Assinatura não disponível',
                                  style: const pw.TextStyle(fontSize: 9),
                                ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          (perfil.nome).toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if ((perfil.tipoProfissional ?? '').trim().isNotEmpty)
                          pw.Text(
                            perfil.tipoProfissional!.trim(),
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        if (((perfil.tipoRegistro ?? '').trim().isNotEmpty) ||
                            ((perfil.numeroRegistro ?? '').trim().isNotEmpty))
                          pw.Text(
                            '${(perfil.tipoRegistro ?? '').trim()} ${(perfil.numeroRegistro ?? '').trim()}'
                                .trim(),
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ];
      },
    ),
  );

  return pdf.save();
}

String _unidadePrescritaDoTexto(String tipoDose, String fallbackUnidadeDose) {
  final t = tipoDose.toLowerCase();
  if (t.contains('mg/kg')) return 'mg/kg';
  if (t.contains('mcg/kg')) return 'mcg/kg';
  if (t.contains('ui/kg')) return 'UI/kg';
  // dose fixa
  return fallbackUnidadeDose;
}

pw.Widget _linha(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(
          flex: 3,
          child: pw.Text(value),
        ),
      ],
    ),
  );
}
