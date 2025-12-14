// lib/models/medication_item.dart

/// Unidade “nativa” do medicamento.
/// Usada para regras automáticas (mg ↔ UI) na calculadora.
enum DrugUnit {
  mg,
  ui,
}

/// Modelo de medicamento para autocomplete e regras clínicas.
///
/// - [name]: nome canônico (exibido e salvo)
/// - [unit]: unidade principal do medicamento (mg ou UI)
/// - [synonyms]: nomes comerciais, abreviações, grafias alternativas,
///   DCB/DCI, nomes populares etc.
///
/// Exemplos:
/// - Dipirona → synonyms: ['Metamizol', 'Novalgina']
/// - Insulina Regular → synonyms: ['Insulina R', 'Humulin R']
class MedicationItem {
  final String name;
  final DrugUnit unit;
  final List<String> synonyms;

  const MedicationItem({
    required this.name,
    required this.unit,
    this.synonyms = const [],
  });

  /// Para debug / logs
  @override
  String toString() =>
      'MedicationItem(name: $name, unit: $unit, synonyms: ${synonyms.length})';

  /// Igualdade baseada apenas no nome canônico (case-insensitive)
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MedicationItem &&
        other.name.toLowerCase() == name.toLowerCase();
  }

  @override
  int get hashCode => name.toLowerCase().hashCode;
}
