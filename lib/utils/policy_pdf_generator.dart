import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/perfil_profissional.dart';
import '../pages/perfil_profissional_storage.dart';
import '../pages/pdf_profissional_helpers.dart';

Future<void> gerarPolicyPDF(
  BuildContext context,
  String politicaTexto,
) async {
  final PerfilProfissional? perfil =
      await PerfilProfissionalStorage.carregarPerfil();

  // ✅ Logo transparente (use um PNG com alpha)
  final Uint8List logoBytes =
      (await rootBundle.load('assets/branding/logo_app_transp.png'))
          .buffer
          .asUint8List();
  final logo = pw.MemoryImage(logoBytes);

  final pdf = pw.Document();

  final dataAgora = DateTime.now();
  final dataFmt =
      '${dataAgora.day.toString().padLeft(2, '0')}/${dataAgora.month.toString().padLeft(2, '0')}/${dataAgora.year}';

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 32),
      header: (ctx) => _header(logo, dataFmt),
      footer: (ctx) => _footer(ctx),
      build: (ctx) => [
        // Identificação do profissional (se existir)
        if (perfil != null) ...[
          buildIdentificacaoTopo(perfil),
          pw.SizedBox(height: 12),
        ],

        pw.Text(
          'Política de Uso – Dose Certa PRO',
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blueGrey900,
          ),
        ),
        pw.SizedBox(height: 10),

        ..._buildPolicyBody(politicaTexto),

        pw.SizedBox(height: 18),
        pw.Divider(color: PdfColors.grey400),
        pw.SizedBox(height: 10),

        // Assinatura (se existir)
        if (perfil != null) ...[
          buildBlocoAssinaturaPdf(perfil),
          pw.SizedBox(height: 10),
        ],

        // Rodapé institucional
        pw.Text(
          'Desenvolvido em parceria entre:',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'V G FURIAN INFORMÁTICA LTDA – CNPJ 07.064.045/0001-79',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.Text(
          'CM Vet Mariana Furian Sandei & Cia LTDA – CNPJ 26.420.945/0001-56',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Responsável Técnica: Mariana Furian Sandei – CRMV-SP 29471',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );

  final bytes = await pdf.save();
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/politica_uso_dose_certa_pro.pdf');
  await file.writeAsBytes(bytes, flush: true);

  await Share.shareXFiles(
    [XFile(file.path)],
    text: 'Política de Uso – Dose Certa PRO.',
  );
}

pw.Widget _header(pw.MemoryImage logo, String dataFmt) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 10),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 26,
              height: 26,
              child: pw.Image(logo, fit: pw.BoxFit.contain),
            ),
            pw.SizedBox(width: 10),
            pw.Text(
              'Dose Certa PRO',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey900,
              ),
            ),
          ],
        ),
        pw.Text(
          'Data: $dataFmt',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );
}

pw.Widget _footer(pw.Context ctx) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(top: 10),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text(
          'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
        ),
      ],
    ),
  );
}

List<pw.Widget> _buildPolicyBody(String text) {
  // quebra por parágrafos (dupla quebra de linha)
  final parts = text
      .replaceAll('\r\n', '\n')
      .split('\n\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  return parts
      .map(
        (p) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Text(
            p,
            style: const pw.TextStyle(fontSize: 11, height: 1.45),
          ),
        ),
      )
      .toList();
}
