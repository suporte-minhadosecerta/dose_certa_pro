import 'package:flutter/material.dart';
import '../models/medication_item.dart';

class MedicationAutocomplete extends StatefulWidget {
  final TextEditingController controller;

  /// Catálogo principal (ex.: topMedsPtBr)
  final List<MedicationItem> items;

  /// Recentes (opcional)
  final List<MedicationItem> recentItems;

  /// Selecionou uma opção (tap/enter)
  final ValueChanged<MedicationItem> onSelected;

  /// Digitou no campo (opcional) — útil pra atualizar unidade mg/UI ao digitar
  final ValueChanged<String>? onChanged;

  /// Placeholder
  final String hintText;

  /// Máximo de sugestões
  final int maxOptions;

  /// FocusNode externo (opcional). Se não passar, o widget gerencia internamente.
  final FocusNode? focusNode;

  const MedicationAutocomplete({
    super.key,
    required this.controller,
    required this.items,
    required this.onSelected,
    this.recentItems = const [],
    this.onChanged,
    this.hintText = 'Ex.: Dexametasona',
    this.maxOptions = 12,
    this.focusNode,
  });

  @override
  State<MedicationAutocomplete> createState() => _MedicationAutocompleteState();
}

class _MedicationAutocompleteState extends State<MedicationAutocomplete> {
  late final FocusNode _internalFocusNode;
  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  @override
  void initState() {
    super.initState();
    _internalFocusNode = FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _internalFocusNode.dispose();
    }
    super.dispose();
  }

  // ----------------------------
  // 🔎 Busca com sinônimos + ranking
  // ----------------------------
  Iterable<MedicationItem> _filterOptions(String query) {
    final q = query.trim().toLowerCase();

    // Sem texto → recentes + catálogo (dedup por name)
    if (q.isEmpty) {
      final merged = <MedicationItem>[
        ...widget.recentItems,
        ...widget.items,
      ];

      final seen = <String>{};
      final out = <MedicationItem>[];

      for (final m in merged) {
        final key = m.name.trim().toLowerCase();
        if (key.isEmpty) continue;
        if (seen.add(key)) out.add(m);
        if (out.length >= widget.maxOptions) break;
      }
      return out;
    }

    bool nameStarts(MedicationItem m) => m.name.toLowerCase().startsWith(q);
    bool nameContains(MedicationItem m) => m.name.toLowerCase().contains(q);
    bool synStarts(MedicationItem m) =>
        m.synonyms.any((s) => s.toLowerCase().startsWith(q));
    bool synContains(MedicationItem m) =>
        m.synonyms.any((s) => s.toLowerCase().contains(q));

    final matched = widget.items
        .where((m) => nameContains(m) || synContains(m))
        .toList(growable: false);

    // Ranking:
    // 1) começa no nome
    // 2) começa no sinônimo
    // 3) contém no nome
    // 4) contém no sinônimo
    // desempate: alfabético
    int score(MedicationItem m) {
      if (nameStarts(m)) return 0;
      if (synStarts(m)) return 1;
      if (nameContains(m)) return 2;
      return 3;
    }

    matched.sort((a, b) {
      final sa = score(a);
      final sb = score(b);
      if (sa != sb) return sa.compareTo(sb);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    // Dedup por name (só por segurança)
    final seen = <String>{};
    final out = <MedicationItem>[];
    for (final m in matched) {
      final key = m.name.toLowerCase();
      if (seen.add(key)) out.add(m);
      if (out.length >= widget.maxOptions) break;
    }
    return out;
  }

  // ----------------------------
  // 🎨 UI
  // ----------------------------
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return RawAutocomplete<MedicationItem>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (m) => m.name,
      optionsBuilder: (value) => _filterOptions(value.text),
      onSelected: (item) {
        widget.controller.text = item.name;
        widget.onSelected(item);
      },
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: textController,
          focusNode: focusNode,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: const Icon(Icons.medication_outlined),
            filled: true,
            border: const OutlineInputBorder(),
          ),
          onChanged: widget.onChanged,
          onFieldSubmitted: (_) => onFieldSubmitted(),
        );
      },
      optionsViewBuilder: (context, onSelectedCb, options) {
        final opts = options.toList(growable: false);
        if (opts.isEmpty) return const SizedBox.shrink();

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320, maxWidth: 560),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: opts.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: cs.outlineVariant),
                itemBuilder: (context, index) {
                  final item = opts[index];

                  return ListTile(
                    dense: true,
                    leading: Icon(
                      item.unit == DrugUnit.ui
                          ? Icons.bubble_chart_outlined
                          : Icons.local_hospital_outlined,
                      color: cs.primary,
                    ),
                    title: Text(item.name),
                    subtitle: item.synonyms.isNotEmpty
                        ? Text(
                            item.synonyms.take(2).join(', '),
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          )
                        : null,
                    trailing: Chip(
                      label: Text(
                        item.unit == DrugUnit.ui ? 'UI' : 'mg',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: cs.primaryContainer,
                    ),
                    onTap: () => onSelectedCb(item),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
