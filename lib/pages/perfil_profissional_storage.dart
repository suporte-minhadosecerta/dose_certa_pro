// lib/pages/perfil_profissional_storage.dart

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/perfil_profissional.dart';

class PerfilProfissionalStorage {
  static const _prefsKey = 'perfil_profissional_json';

  /// Carrega o perfil salvo localmente
  static Future<PerfilProfissional?> carregarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefsKey);

    if (jsonStr == null) return null;

    try {
      final map = json.decode(jsonStr);

      // Compatibilidade com versões antigas (cronograma será ignorado)
      return PerfilProfissional(
        nome: map['nome'] ?? '',
        areaId: map['areaId'],
        especialidade: map['especialidade'],
        tipoRegistro: map['tipoRegistro'],
        numeroRegistro: map['numeroRegistro'],

        // Removido: map['cronograma'] (não utilizamos mais)

        assinaturaPath: map['assinaturaPath'],

        // Termos
        termsAceitos: map['termsAceitos'] ?? false,
        dataCienciaTermos: map['dataCienciaTermos'] != null
            ? DateTime.tryParse(map['dataCienciaTermos'])
            : null,
      );
    } catch (e) {
      print('Erro ao carregar perfil: $e');
      return null;
    }
  }

  /// Salva o perfil localmente
  static Future<void> salvarPerfil(PerfilProfissional perfil) async {
    final prefs = await SharedPreferences.getInstance();

    final map = {
      'nome': perfil.nome,
      'areaId': perfil.areaId,
      'especialidade': perfil.especialidade,
      'tipoRegistro': perfil.tipoRegistro,
      'numeroRegistro': perfil.numeroRegistro,

      // Removido: 'cronograma'

      'assinaturaPath': perfil.assinaturaPath,

      'termsAceitos': perfil.termsAceitos,
      'dataCienciaTermos': perfil.dataCienciaTermos?.toIso8601String(),
    };

    await prefs.setString(_prefsKey, json.encode(map));
  }

  /// Remove o perfil do dispositivo (útil para debug/reset)
  static Future<void> limparPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }
}
