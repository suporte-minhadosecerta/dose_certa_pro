// lib/utils/app_prefs_keys.dart
class AppPrefsKeys {
  // Onboarding
  static const onboardingExibido = 'onboarding_exibido';

  // Política / Termos
  static const policyAceita = 'policy_aceita';
  static const policyDataAceite = 'policy_data_aceite';

  // Flag final do fluxo (usada no HomeProScreen)
  static const aceitouTermo = 'aceitou_termo';

  // PDF (trava assinatura após emitir documento)
  static const pdfGerado = 'pdf_gerado';

  // Perfil Profissional (storage em JSON nos prefs, se você usa isso)
  static const perfilProfissionalJson = 'perfil_profissional_json';
}
