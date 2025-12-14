// lib/models/perfil_profissional.dart

import 'dart:convert';

class PerfilProfissional {
  final String nome;
  final String? areaId;
  final String? especialidade;
  final String? tipoRegistro;
  final String? numeroRegistro;
  final String? cronograma;
  final String? assinaturaPath;

  /// Se o profissional já deu ciência nos Termos de Uso
  final bool termsAceitos;

  /// Data/hora em que deu ciência
  final DateTime? dataCienciaTermos;

  const PerfilProfissional({
    required this.nome,
    this.areaId,
    this.especialidade,
    this.tipoRegistro,
    this.numeroRegistro,
    this.cronograma,
    this.assinaturaPath,
    this.termsAceitos = false,
    this.dataCienciaTermos,
  });

  /// Cadastro considerado completo para fins de bloqueio do app
  bool get cadastroCompleto {
    return nome.trim().isNotEmpty &&
        areaId != null &&
        areaId!.trim().isNotEmpty &&
        especialidade != null &&
        especialidade!.trim().isNotEmpty &&
        tipoRegistro != null &&
        tipoRegistro!.trim().isNotEmpty &&
        numeroRegistro != null &&
        numeroRegistro!.trim().isNotEmpty;
  }

  /// Termos em dia (usado em várias telas)
  bool get termosEmDia {
    return termsAceitos && dataCienciaTermos != null;
  }

  /// Assinatura digital válida (arquivo informado)
  bool get assinaturaValida {
    return assinaturaPath != null && assinaturaPath!.trim().isNotEmpty;
  }

  /// Pode calcular dose somente se cadastro completo + assinatura + termos ok
  bool get podeCalcular {
    return cadastroCompleto && assinaturaValida && termosEmDia;
  }

  /// ✅ Tipo de profissional (derivado do conselho/registro)
  /// Ex.: CRMV -> Médico Veterinário, CRM -> Médico, CRO -> Cirurgião-Dentista...
  String? get tipoProfissional {
    final t = (tipoRegistro ?? '').trim().toUpperCase();
    if (t.isEmpty) return null;

    switch (t) {
      case 'CRMV':
        return 'Médico Veterinário';
      case 'CRM':
        return 'Médico';
      case 'CRO':
        return 'Cirurgião-Dentista';
      case 'CRF':
        return 'Farmacêutico';
      case 'COREN':
        return 'Enfermeiro(a)';
      case 'CRN':
        return 'Nutricionista';
      case 'CREFITO':
        return 'Fisioterapeuta / Terapeuta Ocupacional';
      case 'CRP':
        return 'Psicólogo(a)';
      default:
        // fallback: mostra o próprio conselho se não reconhecido
        return t;
    }
  }

  PerfilProfissional copyWith({
    String? nome,
    String? areaId,
    String? especialidade,
    String? tipoRegistro,
    String? numeroRegistro,
    String? cronograma,
    String? assinaturaPath,
    bool? termsAceitos,
    DateTime? dataCienciaTermos,
  }) {
    return PerfilProfissional(
      nome: nome ?? this.nome,
      areaId: areaId ?? this.areaId,
      especialidade: especialidade ?? this.especialidade,
      tipoRegistro: tipoRegistro ?? this.tipoRegistro,
      numeroRegistro: numeroRegistro ?? this.numeroRegistro,
      cronograma: cronograma ?? this.cronograma,
      assinaturaPath: assinaturaPath ?? this.assinaturaPath,
      termsAceitos: termsAceitos ?? this.termsAceitos,
      dataCienciaTermos: dataCienciaTermos ?? this.dataCienciaTermos,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'areaId': areaId,
      'especialidade': especialidade,
      'tipoRegistro': tipoRegistro,
      'numeroRegistro': numeroRegistro,
      'cronograma': cronograma,
      'assinaturaPath': assinaturaPath,
      'termsAceitos': termsAceitos,
      'dataCienciaTermos': dataCienciaTermos?.toIso8601String(),
    };
  }

  factory PerfilProfissional.fromMap(Map<String, dynamic> map) {
    return PerfilProfissional(
      nome: (map['nome'] ?? '') as String,
      areaId: map['areaId'] as String?,
      especialidade: map['especialidade'] as String?,
      tipoRegistro: map['tipoRegistro'] as String?,
      numeroRegistro: map['numeroRegistro'] as String?,
      cronograma: map['cronograma'] as String?,
      assinaturaPath: map['assinaturaPath'] as String?,
      termsAceitos: (map['termsAceitos'] ?? false) as bool,
      dataCienciaTermos: map['dataCienciaTermos'] != null
          ? DateTime.tryParse(map['dataCienciaTermos'] as String)
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory PerfilProfissional.fromJson(String source) =>
      PerfilProfissional.fromMap(json.decode(source) as Map<String, dynamic>);
}
