// lib/storage/recent_meds_storage.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medication_item.dart';

class RecentMedsStorage {
  static const _key = 'recent_meds_items';
  static const _max = 20;

  static Map<String, dynamic> _toMap(MedicationItem m) => {
        'name': m.name,
        'unit': m.unit.name, // 'mg' | 'ui'
      };

  static MedicationItem _fromMap(Map<String, dynamic> map) {
    final unitStr = (map['unit'] ?? 'mg') as String;
    final unit = DrugUnit.values.firstWhere(
      (e) => e.name == unitStr,
      orElse: () => DrugUnit.mg,
    );
    return MedicationItem(name: map['name'] as String, unit: unit);
  }

  static Future<List<MedicationItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((s) => _fromMap(jsonDecode(s) as Map<String, dynamic>))
        .toList(growable: false);
  }

  static Future<void> addItem(MedicationItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    final nameLower = item.name.toLowerCase();
    list.removeWhere((s) {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return (m['name'] as String).toLowerCase() == nameLower;
    });

    list.insert(0, jsonEncode(_toMap(item)));
    if (list.length > _max) list.removeRange(_max, list.length);

    await prefs.setStringList(_key, list);
  }
}
