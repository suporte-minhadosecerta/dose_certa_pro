import 'package:shared_preferences/shared_preferences.dart';

class MedMaxDoseStorage {
  static const _kPrefix =
      'max_dose_med__'; // chave por medicamento (normalizado)

  static String _key(String medName) =>
      '$_kPrefix${medName.trim().toLowerCase()}';

  static Future<String?> load(String medName) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key(medName));
  }

  static Future<void> save(String medName, String value) async {
    final name = medName.trim();
    if (name.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final v = value.trim();

    if (v.isEmpty) {
      await prefs.remove(_key(name));
    } else {
      await prefs.setString(_key(name), v);
    }
  }
}
