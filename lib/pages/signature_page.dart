import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_prefs_keys.dart';
import 'perfil_profissional_storage.dart';

/// ======================================================
/// SIGNATURE PAGE (ENTRY POINT)
/// ======================================================
class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});

  @override
  State<SignaturePage> createState() => _SignaturePageState();
}

class _SignaturePageState extends State<SignaturePage> {
  final List<Offset?> _points = [];
  final GlobalKey _repaintKey = GlobalKey();

  bool _assinaturaJaSalva = false;
  String? _assinaturaPath;

  @override
  void initState() {
    super.initState();
    _forcarPortrait();
    _carregarAssinaturaExistente();
  }

  @override
  void dispose() {
    _restaurarOrientacoes();
    super.dispose();
  }

  void _forcarPortrait() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  void _restaurarOrientacoes() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  Future<void> _carregarAssinaturaExistente() async {
    final perfil = await PerfilProfissionalStorage.carregarPerfil();
    if (!mounted || perfil == null) return;

    final path = perfil.assinaturaPath;
    if (path != null && File(path).existsSync()) {
      setState(() {
        _assinaturaJaSalva = true;
        _assinaturaPath = path;
      });
    }
  }

  void _limpar() {
    setState(() => _points.clear());
  }

  Future<void> _salvarAssinatura() async {
    if (_assinaturaJaSalva) return;

    if (!_points.any((p) => p != null)) {
      _snack('Faça a assinatura antes de salvar.');
      return;
    }

    final perfil = await PerfilProfissionalStorage.carregarPerfil();
    if (perfil == null) {
      _snack('Cadastre seus dados profissionais antes de assinar.');
      return;
    }

    final confirmar = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Confirmar assinatura'),
            content: const Text(
              'Após confirmar, a assinatura não poderá ser alterada.',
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
          ),
        ) ??
        false;

    if (!confirmar) return;

    try {
      final boundary = _repaintKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;

      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = data!.buffer.asUint8List();

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/assinatura_profissional.png');
      await file.writeAsBytes(bytes, flush: true);

      await PerfilProfissionalStorage.salvarPerfil(
        perfil.copyWith(assinaturaPath: file.path),
      );

      final prefs = await SharedPreferences.getInstance();

// ✅ ESTA é a flag que o RoteadorInicial usa
      await prefs.setBool(AppPrefsKeys.aceitouTermo, true);

// 📄 Metadados (mantidos para PDF / auditoria)
      await prefs.setBool(AppPrefsKeys.policyAceita, true);
      await prefs.setString(
        AppPrefsKeys.policyDataAceite,
        DateTime.now().toIso8601String(),
      );

      if (!mounted) return;

      _snack('Assinatura salva com sucesso!');
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);

      await prefs.setString(
        AppPrefsKeys.policyDataAceite,
        DateTime.now().toIso8601String(),
      );

      if (!mounted) return;

      _snack('Assinatura salva com sucesso!');

// ✅ pode continuar indo para "/" (RoteadorInicial), agora ele vai cair na Home
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);

      if (!mounted) return;

      _snack('Assinatura salva com sucesso!');
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    } catch (_) {
      _snack('Erro ao salvar assinatura.');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Assinatura Digital')),

      /// BOTÕES FIXOS (estilo Dribbble)
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Limpar'),
                  onPressed: _assinaturaJaSalva ? null : _limpar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: Text(_assinaturaJaSalva ? 'Concluir' : 'Salvar'),
                  onPressed: _assinaturaJaSalva
                      ? () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool(AppPrefsKeys.aceitouTermo, true);

                          if (!context.mounted) return;
                          Navigator.of(context)
                              .pushNamedAndRemoveUntil('/', (_) => false);
                        }
                      : _salvarAssinatura,
                ),
              ),
            ],
          ),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Assine no quadro abaixo.\nSua assinatura é usada apenas em PDFs técnicos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _SignatureCanvasCard(
                  cs: cs,
                  repaintKey: _repaintKey,
                  points: _points,
                  assinaturaJaSalva: _assinaturaJaSalva,
                  assinaturaPath: _assinaturaPath,
                  onPanUpdate: (o) => setState(() => _points.add(o)),
                  onPanEnd: () => setState(() => _points.add(null)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ======================================================
/// CANVAS
/// ======================================================
class _SignatureCanvasCard extends StatelessWidget {
  final ColorScheme cs;
  final GlobalKey repaintKey;
  final List<Offset?> points;
  final bool assinaturaJaSalva;
  final String? assinaturaPath;
  final void Function(Offset) onPanUpdate;
  final VoidCallback onPanEnd;

  const _SignatureCanvasCard({
    required this.cs,
    required this.repaintKey,
    required this.points,
    required this.assinaturaJaSalva,
    required this.assinaturaPath,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  @override
  Widget build(BuildContext context) {
    final hasStroke = points.any((p) => p != null);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: cs.outlineVariant),
        ),
        child: RepaintBoundary(
          key: repaintKey,
          child: assinaturaJaSalva && assinaturaPath != null
              ? Image.file(File(assinaturaPath!), fit: BoxFit.contain)
              : Stack(
                  children: [
                    GestureDetector(
                      onPanUpdate: (d) => onPanUpdate(d.localPosition),
                      onPanEnd: (_) => onPanEnd(),
                      child: CustomPaint(
                        painter: _SignaturePainter(points),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    if (!hasStroke)
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.gesture, size: 32, color: Colors.grey),
                            SizedBox(height: 6),
                            Text(
                              'Toque e arraste para assinar',
                              style: TextStyle(color: Colors.grey),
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

/// ======================================================
/// PAINTER
/// ======================================================
class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black87
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      if (p1 != null && p2 != null) {
        final width = (2 + (p2 - p1).distance / 12).clamp(2.0, 4.5);
        paint.strokeWidth = width;
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => true;
}
