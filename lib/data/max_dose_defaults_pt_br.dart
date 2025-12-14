/// Sugestões simples (não substituem protocolos).
/// Use como "prefill" opcional, se o usuário não tiver salvo um valor antes.
///
/// Chaves em lowercase.
const Map<String, double> kMaxDoseDefaults = {
  // Analgésicos / antitérmicos (exemplos)
  'paracetamol': 1000, // mg por dose (adulto comum)
  'dipirona': 1000, // mg por dose (adulto comum)

  // Antiemético
  'ondansetrona': 8, // mg por dose (adulto comum)

  // Corticoide
  'dexametasona': 10, // mg (varia muito; exemplo conservador)

  // Insulinas (exemplo didático; depende do cenário)
  'insulina regular': 20, // UI (ex.: correção/padrão simples)
  'insulina nph': 40, // UI
};
