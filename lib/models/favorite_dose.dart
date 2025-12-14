// lib/models/favorite_dose.dart
import 'dart:convert';
import 'dose_enums.dart';

/// Chave usada no SharedPreferences para salvar a lista
const String kFavoriteDosesKey = 'favorite_doses';

// Helpers para mapear enums vindos do JSON (compatível com versões antigas)
DoseType _doseTypeFromJson(String? value) {
  switch (value) {
    case 'DoseType.mgPorKg':
    case 'mgPorKg':
      return DoseType.mgPorKg;
    case 'DoseType.mcgPorKg':
    case 'mcgPorKg':
      return DoseType.mcgPorKg;
    case 'DoseType.uiPorKg':
    case 'uiPorKg':
      return DoseType.uiPorKg;
    case 'DoseType.doseFixa':
    case 'doseFixa':
      return DoseType.doseFixa;
    default:
      return DoseType.mgPorKg;
  }
}

ConcentrationUnit _concUnitFromJson(String? value) {
  switch (value) {
    case 'ConcentrationUnit.mgPorMl':
    case 'mgPorMl':
      return ConcentrationUnit.mgPorMl;
    case 'ConcentrationUnit.mcgPorMl':
    case 'mcgPorMl':
      return ConcentrationUnit.mcgPorMl;
    case 'ConcentrationUnit.uiPorMl':
    case 'uiPorMl':
      return ConcentrationUnit.uiPorMl;
    case 'ConcentrationUnit.porcentagem':
    case 'porcentagem':
      return ConcentrationUnit.porcentagem;
    default:
      return ConcentrationUnit.mgPorMl;
  }
}

// Formatinho simples, compatível com o visual do app
String _formatDouble(double v) {
  if ((v % 1).abs() < 0.0001) {
    return v.toStringAsFixed(0).replaceAll('.', ',');
  }
  return v.toStringAsFixed(2).replaceAll('.', ',');
}

class FavoriteDose {
  final String medicamento;
  final DoseType doseType;
  final ConcentrationUnit concUnit;

  final double? peso; // kg (opcional quando dose fixa)
  final double dosePrescrita; // valor da dose configurada na tela

  // Concentração em forma de frasco (mg/mL ou mcg/mL)
  final double? concMg; // quantidade (mg ou mcg)
  final double? concMl; // volume do frasco em mL

  // Concentração simples (UI/mL ou %)
  final double? concValor; // ex.: 2000 UI/mL ou 2 (%)

  // Resultado já calculado no momento do salvamento
  final double doseTotal; // mg (ou UI, se doseEmUi = true)
  final double volumeMl; // volume a aplicar (mL)
  final double concEfetiva; // concentração efetiva usada no cálculo
  final bool doseEmUi; // true = doseTotal em UI, false = mg

  // Novos campos
  final double? maxDose; // dose máxima por aplicação
  final double? potMg; // parte mg da potência (ex.: 1 no "1 mg = 10 UI")
  final double? potUi; // parte UI da potência (ex.: 10 no "1 mg = 10 UI")

  FavoriteDose({
    required this.medicamento,
    required this.doseType,
    required this.concUnit,
    required this.peso,
    required this.dosePrescrita,
    required this.concMg,
    required this.concMl,
    required this.concValor,
    required this.doseTotal,
    required this.volumeMl,
    required this.concEfetiva,
    required this.doseEmUi,
    this.maxDose,
    this.potMg,
    this.potUi,
  });

  // ====== JSON ======

  Map<String, dynamic> toJson() => {
        'medicamento': medicamento,
        'doseType': doseType.toString(), // mantém compatível
        'concUnit': concUnit.toString(), // mantém compatível
        'peso': peso,
        'dosePrescrita': dosePrescrita,
        'concMg': concMg,
        'concMl': concMl,
        'concValor': concValor,
        'doseTotal': doseTotal,
        'volumeMl': volumeMl,
        'concEfetiva': concEfetiva,
        'doseEmUi': doseEmUi,
        'maxDose': maxDose,
        'potMg': potMg,
        'potUi': potUi,
      };

  factory FavoriteDose.fromJson(Map<String, dynamic> json) {
    return FavoriteDose(
      medicamento: (json['medicamento'] ?? '') as String,
      doseType: _doseTypeFromJson(json['doseType'] as String?),
      concUnit: _concUnitFromJson(json['concUnit'] as String?),
      peso: (json['peso'] as num?)?.toDouble(),
      dosePrescrita: (json['dosePrescrita'] as num).toDouble(),
      concMg: (json['concMg'] as num?)?.toDouble(),
      concMl: (json['concMl'] as num?)?.toDouble(),
      concValor: (json['concValor'] as num?)?.toDouble(),
      doseTotal: (json['doseTotal'] as num).toDouble(),
      volumeMl: (json['volumeMl'] as num).toDouble(),
      concEfetiva: (json['concEfetiva'] as num).toDouble(),
      doseEmUi: (json['doseEmUi'] as bool?) ?? false,
      maxDose: (json['maxDose'] as num?)?.toDouble(),
      potMg: (json['potMg'] as num?)?.toDouble(),
      potUi: (json['potUi'] as num?)?.toDouble(),
    );
  }

  /// ====== Helpers usados na tela de favoritos ======

  // Compatibilidade com código antigo:
  DoseType get tipoDose => doseType;
  double? get concentracaoValor => concValor;
  ConcentrationUnit get concentracaoUnidade => concUnit;
  double? get doseMaxima => maxDose;

  // Encode/Decode da lista para SharedPreferences
  static String encodeList(List<FavoriteDose> list) {
    final jsonList = list.map((f) => f.toJson()).toList();
    return jsonEncode(jsonList);
  }

  static List<FavoriteDose> decodeList(String? source) {
    if (source == null || source.isEmpty) return [];
    try {
      final decoded = jsonDecode(source) as List<dynamic>;
      return decoded
          .map((e) => FavoriteDose.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Usado na lista de favoritos (bottom sheet)
  String get resumoPeso {
    if (peso == null) return '';
    return 'Peso: ${_formatDouble(peso!)} kg';
  }

  String get resumoDose {
    final unidade = doseEmUi ? 'UI' : 'mg';
    return 'Dose total: ${_formatDouble(doseTotal)} $unidade';
  }

  String get resumoVolume {
    return 'Volume: ${_formatDouble(volumeMl)} mL';
  }
}
