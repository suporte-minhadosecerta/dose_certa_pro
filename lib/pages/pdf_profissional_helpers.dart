// lib/pages/pdf_profissional_helpers.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/perfil_profissional.dart';

/// =======================================================
/// Helpers de PDF (Identificação + Assinatura)
/// =======================================================

String _safeStr(String? s) => (s ?? '').trim();

/// Tenta carregar bytes da assinatura via path salvo (assinaturaPath).
Uint8List? _getAssinaturaBytesFromPath(PerfilProfissional perfil) {
  try {
    final path = _safeStr(perfil.assinaturaPath);
    if (path.isEmpty) return null;

    final f = File(path);
    if (!f.existsSync()) return null;

    final bytes = f.readAsBytesSync();
    if (bytes.isEmpty) return null;

    return bytes;
  } catch (_) {
    return null;
  }
}

/// Tenta extrair bytes da assinatura do perfil de forma segura.
///
/// Estratégia:
/// 0) tenta ler arquivo em perfil.assinaturaPath (padrão do seu app)
/// 1) tenta perfil.toJson() (se existir) e procura chaves comuns
/// 2) tenta ler campos diretamente via dynamic (sem quebrar build)
Uint8List? _getAssinaturaBytesFromPerfil(PerfilProfissional perfil) {
  // 0) arquivo local (assinaturaPath) — MAIS comum no seu fluxo atual
  final byPath = _getAssinaturaBytesFromPath(perfil);
  if (byPath != null) return byPath;

  // 1) via toJson()
  try {
    final dynamic any = perfil;

    final dynamic rawJson = any.toJson();
    if (rawJson is Map) {
      final Map<String, dynamic> json = rawJson.cast<String, dynamic>();

      // chaves comuns
      final candidates = <String>[
        'assinaturaPath',
        'assinatura_path',
        'assinaturaBytes',
        'assinatura_bytes',
        'assinatura',
        'assinaturaBase64',
        'assinatura_base64',
        'signatureBase64',
        'signature_base64',
      ];

      for (final k in candidates) {
        if (!json.containsKey(k)) continue;
        final v = json[k];

        // path
        if (v is String &&
            v.trim().isNotEmpty &&
            k.toLowerCase().contains('path')) {
          try {
            final f = File(v.trim());
            if (f.existsSync()) {
              final b = f.readAsBytesSync();
              if (b.isNotEmpty) return b;
            }
          } catch (_) {}
        }

        // bytes direto
        if (v is Uint8List) return v;
        if (v is List<int>) return Uint8List.fromList(v);

        // base64 string
        if (v is String && v.trim().isNotEmpty) {
          final s = v.trim();
          final cleaned = s.contains('base64,') ? s.split('base64,').last : s;

          try {
            final decoded = base64Decode(cleaned);
            if (decoded.isNotEmpty) return decoded;
          } catch (_) {
            // ignora e tenta próximos
          }
        }
      }
    }
  } catch (_) {
    // segue para o plano 2
  }

  // 2) tentando acessar campos diretamente (sem depender do seu model)
  try {
    final dynamic any = perfil;

    // path
    try {
      final String? p = any.assinaturaPath;
      if (p != null && p.trim().isNotEmpty) {
        final f = File(p.trim());
        if (f.existsSync()) {
          final b = f.readAsBytesSync();
          if (b.isNotEmpty) return b;
        }
      }
    } catch (_) {}

    // bytes
    try {
      final v = any.assinaturaBytes;
      if (v is Uint8List) return v;
      if (v is List<int>) return Uint8List.fromList(v);
    } catch (_) {}

    // base64
    try {
      final String? b64 = any.assinaturaBase64;
      if (b64 != null && b64.trim().isNotEmpty) {
        final cleaned =
            b64.contains('base64,') ? b64.split('base64,').last : b64;
        final decoded = base64Decode(cleaned.trim());
        if (decoded.isNotEmpty) return decoded;
      }
    } catch (_) {}

    // base64 em outro nome
    try {
      final String? b64 = any.assinatura;
      if (b64 != null && b64.trim().isNotEmpty) {
        final cleaned =
            b64.contains('base64,') ? b64.split('base64,').last : b64;
        final decoded = base64Decode(cleaned.trim());
        if (decoded.isNotEmpty) return decoded;
      }
    } catch (_) {}
  } catch (_) {}

  return null;
}

/// ✅ (Stub) Mantido por compatibilidade.
/// Sem a lib `image`, não rotacionamos bitmap aqui.
Uint8List corrigirOrientacaoAssinatura(Uint8List bytes) => bytes;

/// ✅ Função exigida pelo seu PDF:
/// retorna a assinatura "corrigida".
Uint8List? carregarAssinaturaCorrigida(PerfilProfissional perfil) {
  final raw = _getAssinaturaBytesFromPerfil(perfil);
  if (raw == null) return null;
  return corrigirOrientacaoAssinatura(raw);
}

/// ✅ Cabeçalho de identificação do profissional (exigido pelo seu PDF antigo)
pw.Widget buildIdentificacaoTopo(PerfilProfissional perfil) {
  final nome = _safeStr(perfil.nome);
  final tipoProf = _safeStr(perfil.tipoProfissional);
  final esp = _safeStr(perfil.especialidade);
  final tipoReg = _safeStr(perfil.tipoRegistro);
  final numReg = _safeStr(perfil.numeroRegistro);

  final linhas = <String>[
    if (tipoProf.isNotEmpty) tipoProf,
    if (esp.isNotEmpty) esp,
    if ((tipoReg + numReg).trim().isNotEmpty) ('$tipoReg $numReg').trim(),
  ];

  return pw.Container(
    padding: const pw.EdgeInsets.all(14),
    decoration: pw.BoxDecoration(
      borderRadius: pw.BorderRadius.circular(12),
      border: pw.Border.all(color: PdfColors.grey300, width: 0.8),
      color: PdfColors.white,
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          nome.isEmpty ? 'Profissional' : nome,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blueGrey900,
          ),
        ),
        if (linhas.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            linhas.join(' • '),
            style: pw.TextStyle(fontSize: 10, color: PdfColors.blueGrey700),
          ),
        ],
      ],
    ),
  );
}

/// ✅ Bloco de assinatura (exigido pelo policy_pdf_generator.dart)
pw.Widget buildBlocoAssinaturaPdf(PerfilProfissional? perfil) {
  if (perfil == null) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Text(
        'Assinatura indisponível (perfil não encontrado).',
        style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
      ),
    );
  }

  final bytes = carregarAssinaturaCorrigida(perfil);
  final assinaturaImage =
      (bytes != null && bytes.isNotEmpty) ? pw.MemoryImage(bytes) : null;

  final nome = _safeStr(perfil.nome).toUpperCase();
  final tipoProf = _safeStr(perfil.tipoProfissional);
  final tipoReg = _safeStr(perfil.tipoRegistro);
  final numReg = _safeStr(perfil.numeroRegistro);

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Container(
        width: 240,
        height: 80,
        alignment: pw.Alignment.center,
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(10),
          border: pw.Border.all(color: PdfColors.grey400, width: 0.8),
          color: PdfColors.white,
        ),
        child: assinaturaImage != null
            ? pw.Image(assinaturaImage, fit: pw.BoxFit.contain)
            : pw.Text(
                'Assinatura não disponível',
                style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
              ),
      ),
      pw.SizedBox(height: 6),
      if (nome.isNotEmpty)
        pw.Text(
          nome,
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
      if (tipoProf.isNotEmpty)
        pw.Text(tipoProf, style: const pw.TextStyle(fontSize: 9)),
      if ((tipoReg + numReg).trim().isNotEmpty)
        pw.Text(
          ('$tipoReg $numReg').trim(),
          style: const pw.TextStyle(fontSize: 9),
        ),
    ],
  );
}
