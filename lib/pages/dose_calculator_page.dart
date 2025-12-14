// lib/pages/dose_calculator_page.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/max_dose_defaults_pt_br.dart';
import '../data/top_meds_pt_br.dart';
import '../models/dose_enums.dart';
import '../models/favorite_dose.dart';
import '../models/medication_item.dart';
import '../models/perfil_profissional.dart';
import '../storage/med_max_dose_storage.dart';
import '../storage/recent_meds_storage.dart';
import '../widgets/highlight_field_card.dart';
import '../widgets/medication_autocomplete.dart';

import 'perfil_profissional_storage.dart';
import 'pdf_resumo_calculo_dose.dart';

/// ✅ PRO: decisão do profissional quando excede a dose máxima
enum MaxDoseAction { limit, keep, cancel }

class DoseCalculatorPage extends StatefulWidget {
  final FavoriteDose? initialFavorite;

  const DoseCalculatorPage({
    super.key,
    this.initialFavorite,
  });

  @override
  State<DoseCalculatorPage> createState() => _DoseCalculatorPageState();
}

class _DoseCalculatorPageState extends State<DoseCalculatorPage> {
  final _formKey = GlobalKey<FormState>();

  // ✅ UX: garante que o usuário veja o resultado (scroll automático)
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _resultadoKey = GlobalKey();

  // =========================
  // Estado de seleção (med)
  // =========================
  MedicationItem? _selectedMedication;

  // =========================
  // Tipo de dose / concentração
  // =========================
  DoseType _selectedDoseType = DoseType.mgPorKg;
  ConcentrationUnit _selectedConcUnit = ConcentrationUnit.mgPorMl;

  void _resetAll({bool clearMedication = false}) {
    setState(() {
      // ===== Resultados =====
      _doseTotal = null;
      _volumeMl = null;
      _concEfetiva = null;
      _doseEmUi = false;

      _maxDoseInformada = null;
      _excedeuDoseMaxima = false;

      _doseTeorica = null;
      _doseAplicada = null;
      _doseFoiLimitada = false;

      _uiPorMg = null;
      _doseTotalUiConvertida = null;

      // ===== Campos (inputs) =====
      _pesoController.clear();
      _doseController.clear();
      _concController.clear();
      _concQtdController.clear();
      _concVolController.clear();
      _maxDoseController.clear();
      _potMgController.clear();
      _potUiController.clear();

      // ===== Seleções =====
      _selectedMedication = null;

      // Se quiser limpar também o nome do medicamento:
      if (clearMedication) {
        _medController.clear();
      }

      // ===== Reset de unidades/padrões =====
      _selectedDoseType = DoseType.mgPorKg;
      _selectedConcUnit = ConcentrationUnit.mgPorMl;

      // (opcional) fecha accordions
      _expandedMaxDose = false;
      _expandedPotencia = false;
      _expandedConcentracao = true;
    });

    FocusScope.of(context).unfocus();
  }

  void _recalcularEditar() {
    // não limpa nada, só volta para o topo para editar
    FocusScope.of(context).unfocus();
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
  }

  // =========================
  // Controllers
  // =========================
  final _medController = TextEditingController();

  final _pesoController = TextEditingController();
  final _doseController = TextEditingController();

  // UI/mL, % (m/v)
  final _concController = TextEditingController();

  // mg/mL ou mcg/mL (qtd + volume)
  final _concQtdController = TextEditingController();
  final _concVolController = TextEditingController();

  // Dose máxima (opcional)
  final _maxDoseController = TextEditingController();

  // Potência mg ↔ UI (opcional)
  final _potMgController = TextEditingController();
  final _potUiController = TextEditingController();

  // =========================
  // Resultados
  // =========================
  double? _doseTotal; // ✅ dose FINAL (aplicada)
  double? _volumeMl;
  double? _concEfetiva;
  bool _doseEmUi = false;

  double? _maxDoseInformada;
  bool _excedeuDoseMaxima = false;

  // ✅ PRO: dose teórica vs aplicada
  double? _doseTeorica;
  double? _doseAplicada;
  bool _doseFoiLimitada = false;

  // Conversão mg → UI (opcional)
  double? _uiPorMg;
  double? _doseTotalUiConvertida;

  // =========================
  // Favoritos
  // =========================
  List<FavoriteDose> _favorites = [];

  // =========================
  // Recentes (MedicationItem)
  // =========================
  List<MedicationItem> _recentMeds = [];

  // =========================
  // Accordions
  // =========================
  bool _expandedMaxDose = false;
  bool _expandedPotencia = false;
  bool _expandedConcentracao = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadRecentMeds();

    // Se veio um favorito pra carregar
    if (widget.initialFavorite != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _carregarFavorito(widget.initialFavorite!);
      });
    }

    // Se usuário digitar manualmente (sem selecionar), inferir unidade
    _medController.addListener(_syncUnitFromTyping);

    // Prefill max dose quando o nome muda (leve)
    _medController.addListener(() {
      if (_medController.text.trim().isNotEmpty) {
        _prefillMaxDoseForCurrentMed();
      }
    });
  }

  @override
  void dispose() {
    _medController.removeListener(_syncUnitFromTyping);

    _medController.dispose();
    _scrollController.dispose();
    _pesoController.dispose();
    _doseController.dispose();
    _concController.dispose();
    _concQtdController.dispose();
    _concVolController.dispose();
    _maxDoseController.dispose();
    _potMgController.dispose();
    _potUiController.dispose();
    super.dispose();
  }

  // =========================
  // Utils
  // =========================
  double? _tryDouble(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  double _parsePositiveFinite(String s, {required String field}) {
    final v = _tryDouble(s);
    if (v == null || !v.isFinite || v <= 0) {
      throw FormatException('Valor inválido para $field');
    }
    return v;
  }

  bool _isFinitePositive(double v) => v.isFinite && !v.isNaN && v > 0;

  /// ✅ PATCH: format seguro (não deixa 0,00048 virar "0")
  String _format(double v) {
    if (!v.isFinite || v.isNaN) return '-';

    // Segurança: nunca zerar valores positivos pequenos (ex.: 0,00048 mL)
    if (v > 0 && v < 0.01) {
      var s = v.toStringAsFixed(3);
      // fallback se arredondar para 0,000
      if (double.tryParse(s) == 0.0) return '<0,01';
      while (s.contains('.') && s.endsWith('0')) {
        s = s.substring(0, s.length - 1);
      }
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
      return s.replaceAll('.', ',');
    }

    if ((v % 1).abs() < 0.0001) {
      return v.toStringAsFixed(0).replaceAll('.', ',');
    }

    var s = v.toStringAsFixed(3);
    while (s.contains('.') && s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s.replaceAll('.', ',');
  }

  String _rotuloTipoDose(DoseType type) {
    switch (type) {
      case DoseType.mgPorKg:
        return 'mg/kg';
      case DoseType.mcgPorKg:
        return 'mcg/kg';
      case DoseType.uiPorKg:
        return 'UI/kg';
      case DoseType.doseFixa:
        return 'Dose fixa';
    }
  }

  String _rotuloConcUnit(ConcentrationUnit unit) {
    switch (unit) {
      case ConcentrationUnit.mgPorMl:
        return 'mg/mL';
      case ConcentrationUnit.mcgPorMl:
        return 'mcg/mL';
      case ConcentrationUnit.uiPorMl:
        return 'UI/mL';
      case ConcentrationUnit.porcentagem:
        return '% (m/v)';
    }
  }

  double _doseFixaParaDoseTotal(double doseDigitada) {
    return doseDigitada;
  }

  String _unidadeDoseFixaDigitada() {
    return (_selectedConcUnit == ConcentrationUnit.uiPorMl) ? 'UI' : 'mg';
  }

  /// Sanity check: retorna mensagem se algo estiver suspeito, senão null.
  String? _sanityCheck({
    required bool doseEmUi,
    required double doseTotal,
    required double concEfetiva,
    required double volume,
  }) {
    if (!_isFinitePositive(doseTotal) ||
        !_isFinitePositive(concEfetiva) ||
        !_isFinitePositive(volume)) {
      return 'Dados inválidos (NaN/∞/≤0). Verifique campos.';
    }

    // ✅ PATCH: volume muito pequeno
    if (volume > 0 && volume < 0.01) {
      return 'Atenção: volume muito pequeno (<0,01 mL). Considere diluição ou protocolo.';
    }

    // Volume absurdo (heurística)
    if (!doseEmUi && volume > 2000) {
      return 'Atenção: volume calculado muito alto (${_format(volume)} mL). Confira dose e concentração.';
    }
    if (doseEmUi && volume > 500) {
      return 'Atenção: volume calculado muito alto (${_format(volume)} mL) para UI/mL. Confira os dados.';
    }

    // Concentração absurda (mg/mL)
    if (!doseEmUi && concEfetiva > 2000) {
      return 'Atenção: concentração muito alta (${_format(concEfetiva)} mg/mL). Confira unidade e frasco.';
    }

    return null;
  }

  // =========================
  // Recentes (MedicationItem)
  // =========================
  Future<void> _loadRecentMeds() async {
    final items = await RecentMedsStorage.loadItems();
    if (!mounted) return;
    setState(() => _recentMeds = items);
  }

  Future<void> _addToRecents(MedicationItem item) async {
    await RecentMedsStorage.addItem(item);
    final items = await RecentMedsStorage.loadItems();
    if (!mounted) return;
    setState(() => _recentMeds = items);
  }

  // =========================
  // Favoritos
  // =========================
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('favorites_pro') ?? [];
    final favs = list.map((s) => FavoriteDose.fromJson(jsonDecode(s))).toList();
    if (!mounted) return;
    setState(() => _favorites = favs);
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _favorites.map((f) => jsonEncode(f.toJson())).toList();
    await prefs.setStringList('favorites_pro', list);
  }

  // =========================
  // Dose máxima por medicamento
  // =========================
  String _normMed(String s) => s.trim().toLowerCase();

  Future<void> _prefillMaxDoseForCurrentMed() async {
    final medName = _medController.text.trim();
    if (medName.isEmpty) return;

    // 1) se já existe salvo para esse medicamento → usa
    final saved = await MedMaxDoseStorage.load(medName);
    if (!mounted) return;

    if (saved != null && saved.trim().isNotEmpty) {
      if (_maxDoseController.text.trim() != saved.trim()) {
        setState(() => _maxDoseController.text = saved);
      }
      return;
    }
  }

  Future<void> _saveMaxDoseForCurrentMed() async {
    final medName = _medController.text.trim();
    if (medName.isEmpty) return;
    await MedMaxDoseStorage.save(medName, _maxDoseController.text);
  }

  // =========================
  // Regras mg ↔ UI
  // =========================
  DrugUnit _inferUnitFromCatalog(String text) {
    final q = text.trim().toLowerCase();
    if (q.isEmpty) return DrugUnit.mg;

    for (final m in topMedsPtBr) {
      final name = m.name.toLowerCase();
      if (name == q) return m.unit;
      if (name.contains(q) || q.contains(name)) return m.unit;

      for (final s in m.synonyms) {
        final syn = s.toLowerCase();
        if (syn == q) return m.unit;
        if (syn.contains(q) || q.contains(syn)) return m.unit;
      }
    }
    return DrugUnit.mg;
  }

  void _applyMedicationUnitRules(DrugUnit unit) {
    setState(() {
      if (unit == DrugUnit.ui) {
        if (_selectedDoseType != DoseType.uiPorKg &&
            _selectedDoseType != DoseType.doseFixa) {
          _selectedDoseType = DoseType.uiPorKg;
        }
        if (_selectedConcUnit != ConcentrationUnit.uiPorMl) {
          _selectedConcUnit = ConcentrationUnit.uiPorMl;
        }
        // limpa campos incompatíveis
        _concQtdController.clear();
        _concVolController.clear();
      } else {
        if (_selectedDoseType == DoseType.uiPorKg) {
          _selectedDoseType = DoseType.mgPorKg;
        }
        if (_selectedConcUnit == ConcentrationUnit.uiPorMl) {
          _selectedConcUnit = ConcentrationUnit.mgPorMl;
          _concController.clear();
        }
      }
    });
  }

  void _syncUnitFromTyping() {
    final txt = _medController.text.trim();
    if (txt.isEmpty) {
      setState(() => _selectedMedication = null);
      _applyMedicationUnitRules(DrugUnit.mg);
      return;
    }

    // se bate com selecionado, não briga
    if (_selectedMedication != null &&
        txt.toLowerCase() == _selectedMedication!.name.toLowerCase()) {
      return;
    }

    final inferred = _inferUnitFromCatalog(txt);
    _applyMedicationUnitRules(inferred);
  }

  List<DoseType> _doseTypesPermitidos() {
    final unit =
        _selectedMedication?.unit ?? _inferUnitFromCatalog(_medController.text);
    if (unit == DrugUnit.ui) return [DoseType.uiPorKg, DoseType.doseFixa];
    return [DoseType.mgPorKg, DoseType.mcgPorKg, DoseType.doseFixa];
  }

  List<ConcentrationUnit> _concUnitsPermitidas() {
    final unit =
        _selectedMedication?.unit ?? _inferUnitFromCatalog(_medController.text);
    if (unit == DrugUnit.ui) return [ConcentrationUnit.uiPorMl];
    return ConcentrationUnit.values.toList();
  }

  Widget _unitChip(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final unit =
        _selectedMedication?.unit ?? _inferUnitFromCatalog(_medController.text);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: cs.primary.withOpacity(0.10),
        border: Border.all(color: cs.primary.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_hospital_rounded, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            unit == DrugUnit.ui
                ? 'Unidade do medicamento: UI'
                : 'Unidade do medicamento: mg',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================
  // Dose máxima (colapsável • premium)
  // ===================================
  Widget _buildMaxDoseAccordion(ThemeData theme) {
    final cs = theme.colorScheme;

    final unit =
        _selectedMedication?.unit ?? _inferUnitFromCatalog(_medController.text);
    final unitLabel = (unit == DrugUnit.ui) ? 'UI' : 'mg';

    final hasValue = _maxDoseController.text.trim().isNotEmpty;

    return PremiumAccordion(
      icon: Icons.shield_outlined,
      title: 'Dose máxima por aplicação (opcional)',
      subtitle: hasValue
          ? 'Ativa: ${_maxDoseController.text.trim()} $unitLabel'
          : 'Alerta se ultrapassar o limite informado',
      expanded: _expandedMaxDose,
      isActive: hasValue,
      badge: hasValue
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: cs.primary.withOpacity(0.25)),
              ),
              child: Text(
                'ATIVA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
            )
          : null,
      onToggle: () => setState(() => _expandedMaxDose = !_expandedMaxDose),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Use a mesma unidade da dose total ($unitLabel).',
            style: theme.textTheme.bodySmall?.copyWith(color: cs.outline),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _maxDoseController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'Dose máxima ($unitLabel)',
              hintText: unit == DrugUnit.ui ? 'Ex.: 20' : 'Ex.: 15',
              prefixIcon: Icon(Icons.warning_amber_rounded, color: cs.primary),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              final v = _tryDouble(value);
              if (v == null || v <= 0) return 'Informe um valor válido.';
              return null;
            },
            onChanged: (_) async {
              setState(() {}); // atualiza badge/subtitle
              await _saveMaxDoseForCurrentMed();
            },
          ),
        ],
      ),
    );
  }

  // =========================
  // Dialog dose máxima PRO (3 botões)
  // =========================
  Future<MaxDoseAction> _showMaxDoseDialogPro({
    required String doseTotalStr,
    required String maxDoseStr,
    required bool isUi,
  }) async {
    final result = await showDialog<MaxDoseAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        final unit = isUi ? 'UI' : 'mg';

        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.warning_rounded,
                  color: Colors.amber.shade700, size: 28),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Dose máxima ultrapassada',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A dose calculada ultrapassa o limite informado.',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface.withOpacity(0.85),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dose calculada: $doseTotalStr $unit',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade900,
                      ),
                    ),
                    Text(
                      'Dose máxima: $maxDoseStr $unit',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'O que deseja fazer?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Recomendado: limitar ao máximo\n'
                '• Manter dose calculada: use somente se estiver de acordo com protocolo',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.75),
                  height: 1.3,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(MaxDoseAction.cancel),
              child: Text(
                'Cancelar',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(MaxDoseAction.keep),
              child: Text(
                'Manter dose',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.red.shade800,
                ),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(MaxDoseAction.limit),
              child: const Text('Limitar ao máximo'),
            ),
          ],
        );
      },
    );

    return result ?? MaxDoseAction.cancel;
  }

  // =========================
  // Cálculo (ÚNICO e blindado)
  // =========================
  Future<void> _calcular() async {
    if (!_formKey.currentState!.validate()) return;

    final unit =
        _selectedMedication?.unit ?? _inferUnitFromCatalog(_medController.text);

    // Segurança extra: se for UI, trava coerência
    if (unit == DrugUnit.ui) {
      if (_selectedConcUnit != ConcentrationUnit.uiPorMl) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicamento em UI: use concentração em UI/mL.'),
          ),
        );
        return;
      }
      if (_selectedDoseType != DoseType.uiPorKg &&
          _selectedDoseType != DoseType.doseFixa) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicamento em UI: use UI/kg ou dose fixa.'),
          ),
        );
        return;
      }
    }

    // ✅ PATCH: evita combinação perigosa (mcg/kg + mg/mL)
    if (_selectedDoseType == DoseType.mcgPorKg &&
        _selectedConcUnit == ConcentrationUnit.mgPorMl) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Para mcg/kg, selecione concentração em mcg/mL (frasco).'),
        ),
      );
      return;
    }

    try {
      final bool isDoseFixa = _selectedDoseType == DoseType.doseFixa;

      final double? peso = isDoseFixa
          ? null
          : _parsePositiveFinite(_pesoController.text, field: 'Peso (kg)');

      final double doseDigitada =
          _parsePositiveFinite(_doseController.text, field: 'Dose');

      // ======= concentração efetiva =======
      double concEfetiva;

      switch (_selectedConcUnit) {
        case ConcentrationUnit.mgPorMl:
        case ConcentrationUnit.mcgPorMl:
          final qtd = _parsePositiveFinite(
            _concQtdController.text,
            field: 'Quantidade do frasco',
          );
          final ml = _parsePositiveFinite(
            _concVolController.text,
            field: 'Volume do frasco (mL)',
          );
          final base = qtd / ml; // mg/mL ou mcg/mL
          concEfetiva = (_selectedConcUnit == ConcentrationUnit.mgPorMl)
              ? base
              : base / 1000.0; // mcg/mL -> mg/mL
          break;

        case ConcentrationUnit.uiPorMl:
          concEfetiva = _parsePositiveFinite(
            _concController.text,
            field: 'Concentração (UI/mL)',
          );
          break;

        case ConcentrationUnit.porcentagem:
          final c = _parsePositiveFinite(
            _concController.text,
            field: 'Concentração (%)',
          );
          concEfetiva = c * 10; // 1% = 10 mg/mL
          break;
      }

      // ======= dose total (teórica) =======
      double doseTotal;
      bool doseEmUi = false;

      if (_selectedDoseType == DoseType.mgPorKg) {
        doseTotal = (peso!) * doseDigitada; // mg
      } else if (_selectedDoseType == DoseType.mcgPorKg) {
        doseTotal = (peso!) * doseDigitada / 1000.0; // mcg -> mg
      } else if (_selectedDoseType == DoseType.uiPorKg) {
        doseTotal = (peso!) * doseDigitada; // UI
        doseEmUi = true;
      } else {
        // dose fixa
        doseTotal = _doseFixaParaDoseTotal(doseDigitada);
        doseEmUi = (_selectedConcUnit == ConcentrationUnit.uiPorMl);
      }

      if (!_isFinitePositive(doseTotal) || !_isFinitePositive(concEfetiva)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados inválidos para cálculo.')),
        );
        return;
      }

      // ======= potência mg <-> UI (opcional) =======
      double? uiPorMg;
      double? doseUiConvertida;
      final potMgText = _potMgController.text.trim();
      final potUiText = _potUiController.text.trim();

      if (potMgText.isNotEmpty && potUiText.isNotEmpty) {
        final potMg = _tryDouble(potMgText);
        final potUi = _tryDouble(potUiText);
        if (potMg != null && potMg > 0 && potUi != null && potUi > 0) {
          uiPorMg = potUi / potMg; // UI por 1 mg
          if (!doseEmUi) doseUiConvertida = doseTotal * uiPorMg;
        }
      }

      // ======= dose máxima (PRO: 3 botões) =======
      double? maxDose;
      final maxText = _maxDoseController.text.trim();
      if (maxText.isNotEmpty) {
        maxDose = _tryDouble(maxText);
        if (maxDose != null && (!maxDose.isFinite || maxDose <= 0)) {
          maxDose = null;
        }
      }

      final double doseTeorica = doseTotal;
      double doseAplicada = doseTeorica;

      bool excedeuMax = false;
      bool foiLimitada = false;

      const double tol = 1e-9;
      if (maxDose != null && (doseTeorica - maxDose) > tol) {
        excedeuMax = true;

        final action = await _showMaxDoseDialogPro(
          doseTotalStr: _format(doseTeorica),
          maxDoseStr: _format(maxDose),
          isUi: doseEmUi,
        );

        if (action == MaxDoseAction.cancel) return;

        if (action == MaxDoseAction.limit) {
          doseAplicada = maxDose;
          foiLimitada = true;
        } else {
          // keep
          doseAplicada = doseTeorica;
          foiLimitada = false;
        }
      }

      // ======= volume (sempre baseado na dose APLICADA) =======
      final volume = doseAplicada / concEfetiva;
      if (!_isFinitePositive(volume)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Volume calculado inválido. Verifique os dados.'),
          ),
        );
        return;
      }

      final sanity = _sanityCheck(
        doseEmUi: doseEmUi,
        doseTotal: doseAplicada, // sanity no que será aplicado
        concEfetiva: concEfetiva,
        volume: volume,
      );
      if (sanity != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(sanity)),
        );
      }

      // ======= recents =======
      if (_selectedMedication != null) {
        await _addToRecents(_selectedMedication!);
      } else if (_medController.text.trim().isNotEmpty) {
        await _addToRecents(
          MedicationItem(name: _medController.text.trim(), unit: unit),
        );
      }

      setState(() {
        _doseTotal = doseAplicada; // ✅ dose FINAL
        _volumeMl = volume;
        _concEfetiva = concEfetiva;
        _doseEmUi = doseEmUi;

        _doseTeorica = doseTeorica;
        _doseAplicada = doseAplicada;
        _doseFoiLimitada = foiLimitada;

        _maxDoseInformada = maxDose;
        _excedeuDoseMaxima = excedeuMax;

        _uiPorMg = uiPorMg;
        _doseTotalUiConvertida = doseUiConvertida;
      });

      FocusScope.of(context).unfocus();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _resultadoKey.currentContext;
        if (ctx == null) return;
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
          alignment: 0.10,
        );
      });
    } on FormatException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro no cálculo: $e')),
      );
    }
  }

  // =========================
  // Favoritar / carregar
  // =========================
  void _salvarFavorito() {
    if (_doseTotal == null || _volumeMl == null || _concEfetiva == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Calcule antes de salvar.')),
      );
      return;
    }

    final nome = _medController.text.trim();
    if (nome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do medicamento.')),
      );
      return;
    }

    final peso = _selectedDoseType == DoseType.doseFixa
        ? null
        : _tryDouble(_pesoController.text);
    final dosePrescrita = _tryDouble(_doseController.text) ?? 0;

    double? concQtd;
    double? concVol;
    double? concValor;

    if (_selectedConcUnit == ConcentrationUnit.mgPorMl ||
        _selectedConcUnit == ConcentrationUnit.mcgPorMl) {
      concQtd = _tryDouble(_concQtdController.text);
      concVol = _tryDouble(_concVolController.text);
    } else {
      concValor = _tryDouble(_concController.text);
    }

    final maxDose = _tryDouble(_maxDoseController.text.trim());
    final potMg = _tryDouble(_potMgController.text.trim());
    final potUi = _tryDouble(_potUiController.text.trim());

    final fav = FavoriteDose(
      medicamento: nome,
      doseType: _selectedDoseType,
      concUnit: _selectedConcUnit,
      peso: peso,
      dosePrescrita: dosePrescrita,
      concMg: concQtd,
      concMl: concVol,
      concValor: concValor,
      doseTotal: _doseTotal!, // ✅ salva dose final
      volumeMl: _volumeMl!,
      concEfetiva: _concEfetiva!,
      doseEmUi: _doseEmUi,
      maxDose: maxDose,
      potMg: potMg,
      potUi: potUi,
    );

    setState(() => _favorites.add(fav));
    _saveFavorites();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Favorito salvo.')),
    );
  }

  void _carregarFavorito(FavoriteDose fav) {
    setState(() {
      _medController.text = fav.medicamento;
      _selectedMedication = null; // pode não existir no catálogo

      _selectedDoseType = fav.doseType;
      _selectedConcUnit = fav.concUnit;

      _pesoController.text = fav.peso != null ? _format(fav.peso!) : '';
      _doseController.text = _format(fav.dosePrescrita);

      if (fav.concUnit == ConcentrationUnit.mgPorMl ||
          fav.concUnit == ConcentrationUnit.mcgPorMl) {
        _concQtdController.text =
            fav.concMg != null ? _format(fav.concMg!) : '';
        _concVolController.text =
            fav.concMl != null ? _format(fav.concMl!) : '';
        _concController.clear();
      } else {
        _concController.text =
            fav.concValor != null ? _format(fav.concValor!) : '';
        _concQtdController.clear();
        _concVolController.clear();
      }

      _maxDoseController.text =
          fav.maxDose != null ? _format(fav.maxDose!) : '';
      _potMgController.text = fav.potMg != null ? _format(fav.potMg!) : '';
      _potUiController.text = fav.potUi != null ? _format(fav.potUi!) : '';

      _doseTotal = fav.doseTotal;
      _volumeMl = fav.volumeMl;
      _concEfetiva = fav.concEfetiva;
      _doseEmUi = fav.doseEmUi;

      _maxDoseInformada = fav.maxDose;
      _excedeuDoseMaxima =
          (fav.maxDose != null && fav.doseTotal > fav.maxDose!);

      // PRO: favorito guarda a final; aqui trata como teórica=aplicada
      _doseTeorica = fav.doseTotal;
      _doseAplicada = fav.doseTotal;
      _doseFoiLimitada = false;

      if (fav.potMg != null &&
          fav.potMg! > 0 &&
          fav.potUi != null &&
          fav.potUi! > 0 &&
          !fav.doseEmUi) {
        _uiPorMg = fav.potUi! / fav.potMg!;
        _doseTotalUiConvertida = fav.doseTotal * _uiPorMg!;
      } else {
        _uiPorMg = null;
        _doseTotalUiConvertida = null;
      }
    });

    final unit = _inferUnitFromCatalog(_medController.text);
    _applyMedicationUnitRules(unit);
    _prefillMaxDoseForCurrentMed();
  }

  void _mostrarFavoritos() {
    if (_favorites.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhum favorito salvo.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final fav = _favorites[index];
              final linhas = <String>[];
              if (fav.resumoPeso.isNotEmpty) linhas.add(fav.resumoPeso);
              linhas.add(fav.resumoDose);
              linhas.add(fav.resumoVolume);

              return Dismissible(
                key: ValueKey('fav_$index'),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  return await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Excluir favorito'),
                          content: Text(
                            'Deseja realmente excluir:\n"${fav.medicamento}"?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text(
                                'Excluir',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ) ??
                      false;
                },
                onDismissed: (_) {
                  setState(() => _favorites.removeAt(index));
                  _saveFavorites();
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  leading: const Icon(Icons.star),
                  title: Text(fav.medicamento),
                  subtitle: Text(linhas.join('\n')),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    _carregarFavorito(fav);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  // =========================
  // PDF
  // =========================
  Future<Uint8List> _gerarPdf() async {
    if (_doseTotal == null || _volumeMl == null || _concEfetiva == null) {
      throw Exception('Nenhum cálculo disponível.');
    }

    // Bloqueia PDF se sanity levantar alerta
    final sanity = _sanityCheck(
      doseEmUi: _doseEmUi,
      doseTotal: _doseTotal!,
      concEfetiva: _concEfetiva!,
      volume: _volumeMl!,
    );
    if (sanity != null) {
      throw Exception('Não foi possível gerar PDF: $sanity');
    }

    final PerfilProfissional? perfil =
        await PerfilProfissionalStorage.carregarPerfil();
    if (perfil == null) {
      throw Exception(
          'Antes de gerar o PDF, cadastre seus dados profissionais.');
    }

    final bool isDoseFixa = _selectedDoseType == DoseType.doseFixa;

    final String unidadeDose = _doseEmUi ? 'UI' : 'mg';
    final String unidadeConc =
        (_selectedConcUnit == ConcentrationUnit.uiPorMl) ? 'UI/mL' : 'mg/mL';

    final dados = DadosResumoDose(
      medicamento: _medController.text.trim().isEmpty
          ? 'Dose calculada'
          : _medController.text.trim(),
      pesoKg: isDoseFixa ? null : (_tryDouble(_pesoController.text) ?? 0.0),
      tipoDose: isDoseFixa
          ? 'Dose fixa (${_unidadeDoseFixaDigitada()})'
          : _rotuloTipoDose(_selectedDoseType),
      dosePrescrita: _tryDouble(_doseController.text) ?? 0.0,
      doseTotal: _doseTotal!, // dose aplicada
      volumeMl: _volumeMl!,
      concentracao: _concEfetiva!,
      unidadeDose: unidadeDose,
      unidadeConcentracao: unidadeConc,
      doseConvertidaUi: _doseTotalUiConvertida,
      uiPorMg: _uiPorMg,
    );

    return gerarPdfResumoCalculoDose(perfil: perfil, dados: dados);
  }

  Future<void> _compartilharPdf() async {
    try {
      final bytes = await _gerarPdf();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/dose_certa_pro_resumo.pdf');
      await file.writeAsBytes(bytes, flush: true);

      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'Resumo de dose gerado automaticamente pelo aplicativo Dose Certa PRO.',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao gerar/compartilhar PDF: $e')),
      );
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final mostrarResultado =
        _doseTotal != null && _volumeMl != null && _concEfetiva != null;

    final unidadeDose = _doseEmUi ? 'UI' : 'mg';
    final unidadeConc =
        _selectedConcUnit == ConcentrationUnit.uiPorMl ? 'UI/mL' : 'mg/mL';

    final concLabel = _rotuloConcUnit(_selectedConcUnit);

    final tipoDoseLabel = _selectedDoseType == DoseType.doseFixa
        ? 'Dose fixa (${_unidadeDoseFixaDigitada()})'
        : _rotuloTipoDose(_selectedDoseType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de dose'),
        actions: [
          IconButton(
            onPressed: _mostrarFavoritos,
            tooltip: 'Ver / carregar favoritos',
            icon: const Icon(Icons.star_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HighlightFieldCard(
                  title: 'Nome do medicamento',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MedicationAutocomplete(
                        controller: _medController,
                        items: topMedsPtBr,
                        recentItems: _recentMeds,
                        onSelected: (med) async {
                          setState(() => _selectedMedication = med);
                          _medController.text = med.name;

                          _applyMedicationUnitRules(med.unit);
                          await _prefillMaxDoseForCurrentMed();

                          await RecentMedsStorage.addItem(med);
                          final loaded = await RecentMedsStorage.loadItems();
                          if (!mounted) return;
                          setState(() => _recentMeds = loaded);
                        },
                      ),
                      const SizedBox(height: 10),
                      _unitChip(context),
                    ],
                  ),
                ),
                _buildMaxDoseAccordion(theme),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tipo de dose',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<DoseType>(
                            value: _selectedDoseType,
                            items: _doseTypesPermitidos()
                                .map((type) => DropdownMenuItem(
                                      value: type,
                                      child: Text(_rotuloTipoDose(type)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;

                              setState(() => _selectedDoseType = value);

                              // UI/kg -> força regras UI
                              if (value == DoseType.uiPorKg) {
                                _applyMedicationUnitRules(DrugUnit.ui);
                              }

                              // ✅ PATCH mcg/kg: força frasco em mcg/mL por padrão
                              if (value == DoseType.mcgPorKg) {
                                setState(() {
                                  _selectedConcUnit =
                                      ConcentrationUnit.mcgPorMl;
                                  _concController.clear();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Ajuda',
                      onPressed: _mostrarAjudaTipoDose,
                      icon: const Icon(Icons.help_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_selectedDoseType != DoseType.doseFixa) ...[
                  Text('Peso do paciente (kg)',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _pesoController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Ex.: 4,5',
                    ),
                    validator: (value) {
                      if (_selectedDoseType == DoseType.doseFixa) return null;
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o peso.';
                      }
                      final v = _tryDouble(value);
                      if (v == null || v <= 0) return 'Peso inválido.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                Text('Dose prescrita ($tipoDoseLabel)',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _doseController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Ex.: 2',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe a dose.';
                    }
                    final v = _tryDouble(value);
                    if (v == null || v <= 0) return 'Dose inválida.';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                PremiumAccordion(
                  icon: Icons.swap_horiz_rounded,
                  title: 'Potência (mg ↔ UI) – opcional',
                  subtitle: 'Ex.: 1 mg = 10 UI (preencha ambos)',
                  expanded: _expandedPotencia,
                  onToggle: () =>
                      setState(() => _expandedPotencia = !_expandedPotencia),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _potMgController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'mg',
                                hintText: 'Ex.: 1',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 44,
                            child: VerticalDivider(
                              thickness: 1,
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _potUiController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'UI',
                                hintText: 'Ex.: 10',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildConcentracaoTudoJunto(theme),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _calcular,
                    child: const Text('CALCULAR'),
                  ),
                ),
                const SizedBox(height: 24),
                if (mostrarResultado)
                  Container(
                    key: _resultadoKey,
                    child: _buildResultadoCard(
                      theme,
                      unidadeDose,
                      unidadeConc,
                      concLabel,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConcentracaoTudoJunto(ThemeData theme) {
    final isConcFrascoMgOuMcg =
        _selectedConcUnit == ConcentrationUnit.mgPorMl ||
            _selectedConcUnit == ConcentrationUnit.mcgPorMl;
    final isPercent = _selectedConcUnit == ConcentrationUnit.porcentagem;

    final unidadeAtual = _rotuloConcUnit(_selectedConcUnit);
    final concUnitsPermitidas = _concUnitsPermitidas();

    return PremiumAccordion(
      icon: Icons.science_outlined,
      title: 'Concentração',
      subtitle: 'Unidade atual: $unidadeAtual',
      expanded: _expandedConcentracao,
      onToggle: () =>
          setState(() => _expandedConcentracao = !_expandedConcentracao),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<ConcentrationUnit>(
            value: _selectedConcUnit,
            items: concUnitsPermitidas
                .map((unit) => DropdownMenuItem(
                      value: unit,
                      child: Text(_rotuloConcUnit(unit)),
                    ))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedConcUnit = value;

                // limpa campos incompatíveis
                if (_selectedConcUnit == ConcentrationUnit.uiPorMl ||
                    _selectedConcUnit == ConcentrationUnit.porcentagem) {
                  _concQtdController.clear();
                  _concVolController.clear();
                } else {
                  _concController.clear();
                }
              });

              // se usuário tentar UI/mL, aplica regras
              if (value == ConcentrationUnit.uiPorMl) {
                _applyMedicationUnitRules(DrugUnit.ui);
              }
            },
          ),
          const SizedBox(height: 10),
          if (isPercent)
            Text(
              'Convenção: 1% m/v ≈ 10 mg/mL (Ex.: 3% → 30 mg/mL).',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          const SizedBox(height: 10),
          if (isConcFrascoMgOuMcg)
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _concQtdController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: _selectedConcUnit == ConcentrationUnit.mgPorMl
                          ? 'Quantidade (mg)'
                          : 'Quantidade (mcg)',
                      hintText: _selectedConcUnit == ConcentrationUnit.mgPorMl
                          ? 'Ex.: 300'
                          : 'Ex.: 50',
                    ),
                    validator: (value) {
                      if (!isConcFrascoMgOuMcg) return null;
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe a quantidade.';
                      }
                      final v = _tryDouble(value);
                      if (v == null || v <= 0) return 'Valor inválido.';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _concVolController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Volume (mL)',
                      hintText: 'Ex.: 1',
                    ),
                    validator: (value) {
                      if (!isConcFrascoMgOuMcg) return null;
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o volume.';
                      }
                      final v = _tryDouble(value);
                      if (v == null || v <= 0) return 'Valor inválido.';
                      return null;
                    },
                  ),
                ),
              ],
            )
          else
            TextFormField(
              controller: _concController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Concentração ($unidadeAtual)',
                hintText: isPercent
                    ? 'Ex.: 3 (para 3%)'
                    : (_selectedConcUnit == ConcentrationUnit.uiPorMl
                        ? 'Ex.: 100'
                        : 'Ex.: 10'),
              ),
              validator: (value) {
                if (isConcFrascoMgOuMcg) return null;
                if (value == null || value.trim().isEmpty) {
                  return 'Informe a concentração.';
                }
                final v = _tryDouble(value);
                if (v == null || v <= 0) return 'Concentração inválida.';
                return null;
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResultadoCard(
    ThemeData theme,
    String unidadeDose,
    String unidadeConc,
    String concLabel,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resultado',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_medController.text.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  _medController.text.trim(),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            if (_selectedDoseType != DoseType.doseFixa &&
                _pesoController.text.trim().isNotEmpty)
              Text('Peso: ${_pesoController.text.trim()} kg'),
            const SizedBox(height: 4),
            if (_doseTeorica != null &&
                _doseAplicada != null &&
                _excedeuDoseMaxima &&
                _maxDoseInformada != null) ...[
              Text('Dose calculada: ${_format(_doseTeorica!)} $unidadeDose'),
              Text(
                'Dose aplicada: ${_format(_doseAplicada!)} $unidadeDose',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ] else ...[
              Text('Dose total: ${_format(_doseTotal!)} $unidadeDose'),
            ],
            if (_doseTotalUiConvertida != null && !_doseEmUi)
              Text(
                  'Equivalente em UI (conversão): ${_format(_doseTotalUiConvertida!)} UI'),
            const SizedBox(height: 4),
            Text('Volume a aplicar: ${_format(_volumeMl!)} mL'),
            const SizedBox(height: 4),
            Text(
                'Concentração usada: ${_format(_concEfetiva!)} $unidadeConc ($concLabel)'),
            if (_maxDoseInformada != null)
              Text(
                  'Dose máxima informada: ${_format(_maxDoseInformada!)} $unidadeDose'),
            if (_excedeuDoseMaxima && _maxDoseInformada != null)
              Text(
                _doseFoiLimitada
                    ? 'Atenção: dose excedeu a máxima e foi limitada.'
                    : 'Atenção: dose excede a máxima (mantida por escolha do profissional).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 16),
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _salvarFavorito,
                    icon: const Icon(Icons.star_outline),
                    label: const Text('Salvar favorito'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _recalcularEditar,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('RECALCULAR / EDITAR'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Limpar tudo?'),
                                  content: const Text(
                                    'Isso apagará todos os campos do formulário.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancelar'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text('Limpar'),
                                    ),
                                  ],
                                ),
                              ) ??
                              false;

                          if (ok) _resetAll(clearMedication: true);
                        },
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('LIMPAR TUDO'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _compartilharPdf,
                icon: const Icon(Icons.share),
                label: const Text('Compartilhar resumo (PDF)'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ferramenta de apoio. Confirme sempre com protocolos oficiais e seu julgamento clínico.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarAjudaTipoDose() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tipos de dose'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• mg/kg – miligramas por quilograma de peso.'),
            SizedBox(height: 4),
            Text('• mcg/kg – microgramas por quilograma de peso.'),
            SizedBox(height: 4),
            Text('• UI/kg – unidades internacionais por kg de peso.'),
            SizedBox(height: 4),
            Text('• Dose fixa – dose total independente do peso.'),
          ],
        ),
        actions: [
          TextButton(onPressed: null, child: SizedBox.shrink()),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// ===================================
/// PremiumAccordion (com badge/ativo)
/// ===================================
class PremiumAccordion extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool expanded;
  final Widget child;
  final VoidCallback onToggle;

  final bool isActive;
  final Widget? badge;

  const PremiumAccordion({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.expanded,
    required this.child,
    required this.onToggle,
    this.isActive = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final accent = cs.primary;
    final iconColor = cs.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isActive ? cs.primary.withOpacity(0.35) : cs.outlineVariant,
                width: isActive ? 1.2 : 1,
              ),
              color: cs.surface,
            ),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            badge!,
                          ],
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: cs.outline),
                        ),
                      ],
                    ],
                  ),
                ),
                AnimatedRotation(
                  duration: const Duration(milliseconds: 200),
                  turns: expanded ? 0.5 : 0.0,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 26,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 230),
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    key: ValueKey('${title}_expanded'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: child,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
