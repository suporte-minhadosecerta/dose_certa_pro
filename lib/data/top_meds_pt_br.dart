import '../models/medication_item.dart';
import '../data/top_meds_pt_br.dart';

/// Lista de medicamentos “top” (multiáreas) para autocomplete.
/// Unidade aqui é do “medicamento” (para regras mg vs UI).
/// A dose pode ser mg/kg, mcg/kg, UI/kg ou dose fixa conforme a tela.
const List<MedicationItem> topMedsPtBr = [
  // =========================
  // Emergência / UTI / Clínica
  // =========================
  MedicationItem(name: 'Dipirona', unit: DrugUnit.mg),
  MedicationItem(name: 'Paracetamol', unit: DrugUnit.mg),
  MedicationItem(name: 'Ibuprofeno', unit: DrugUnit.mg),
  MedicationItem(name: 'Cetoprofeno', unit: DrugUnit.mg),
  MedicationItem(name: 'Diclofenaco', unit: DrugUnit.mg),
  MedicationItem(name: 'Tramadol', unit: DrugUnit.mg),
  MedicationItem(name: 'Morfina', unit: DrugUnit.mg),
  MedicationItem(name: 'Fentanil', unit: DrugUnit.mg),
  MedicationItem(name: 'Metadona', unit: DrugUnit.mg),
  MedicationItem(name: 'Naloxona', unit: DrugUnit.mg),

  MedicationItem(name: 'Ondansetrona', unit: DrugUnit.mg),
  MedicationItem(name: 'Metoclopramida', unit: DrugUnit.mg),
  MedicationItem(name: 'Dimenidrinato', unit: DrugUnit.mg),
  MedicationItem(name: 'Bromoprida', unit: DrugUnit.mg),
  MedicationItem(name: 'Omeprazol', unit: DrugUnit.mg),
  MedicationItem(name: 'Pantoprazol', unit: DrugUnit.mg),
  MedicationItem(name: 'Ranitidina', unit: DrugUnit.mg),
  MedicationItem(name: 'Hidroxido de aluminio + magnesio', unit: DrugUnit.mg),
  MedicationItem(name: 'Simeticona', unit: DrugUnit.mg),

  MedicationItem(name: 'Dexametasona', unit: DrugUnit.mg),
  MedicationItem(name: 'Prednisona', unit: DrugUnit.mg),
  MedicationItem(name: 'Prednisolona', unit: DrugUnit.mg),
  MedicationItem(name: 'Hidrocortisona', unit: DrugUnit.mg),
  MedicationItem(name: 'Metilprednisolona', unit: DrugUnit.mg),

  MedicationItem(name: 'Salbutamol', unit: DrugUnit.mg),
  MedicationItem(name: 'Ipratrópio', unit: DrugUnit.mg),
  MedicationItem(name: 'Budesonida', unit: DrugUnit.mg),
  MedicationItem(name: 'Beclometasona', unit: DrugUnit.mg),

  MedicationItem(name: 'Adrenalina', unit: DrugUnit.mg),
  MedicationItem(name: 'Noradrenalina', unit: DrugUnit.mg),
  MedicationItem(name: 'Dobutamina', unit: DrugUnit.mg),
  MedicationItem(name: 'Dopamina', unit: DrugUnit.mg),
  MedicationItem(name: 'Vasopressina', unit: DrugUnit.mg),
  MedicationItem(name: 'Nitroglicerina', unit: DrugUnit.mg),
  MedicationItem(name: 'Nitroprussiato de sódio', unit: DrugUnit.mg),
  MedicationItem(name: 'Amiodarona', unit: DrugUnit.mg),
  MedicationItem(name: 'Adenosina', unit: DrugUnit.mg),
  MedicationItem(name: 'Atropina', unit: DrugUnit.mg),
  MedicationItem(name: 'Lidocaína', unit: DrugUnit.mg),

  MedicationItem(name: 'Furosemida', unit: DrugUnit.mg),
  MedicationItem(name: 'Hidroclorotiazida', unit: DrugUnit.mg),
  MedicationItem(name: 'Espironolactona', unit: DrugUnit.mg),
  MedicationItem(name: 'Manitol', unit: DrugUnit.mg),

  MedicationItem(name: 'Captopril', unit: DrugUnit.mg),
  MedicationItem(name: 'Enalapril', unit: DrugUnit.mg),
  MedicationItem(name: 'Losartana', unit: DrugUnit.mg),
  MedicationItem(name: 'Amlodipino', unit: DrugUnit.mg),
  MedicationItem(name: 'Nifedipino', unit: DrugUnit.mg),
  MedicationItem(name: 'Propranolol', unit: DrugUnit.mg),
  MedicationItem(name: 'Atenolol', unit: DrugUnit.mg),
  MedicationItem(name: 'Metoprolol', unit: DrugUnit.mg),
  MedicationItem(name: 'Carvedilol', unit: DrugUnit.mg),
  MedicationItem(name: 'Clonidina', unit: DrugUnit.mg),
  MedicationItem(name: 'Hidralazina', unit: DrugUnit.mg),

  MedicationItem(name: 'AAS (Ácido acetilsalicílico)', unit: DrugUnit.mg),
  MedicationItem(name: 'Clopidogrel', unit: DrugUnit.mg),
  MedicationItem(name: 'Ticagrelor', unit: DrugUnit.mg),
  MedicationItem(name: 'Varfarina', unit: DrugUnit.mg),
  MedicationItem(name: 'Rivaroxabana', unit: DrugUnit.mg),
  MedicationItem(name: 'Apixabana', unit: DrugUnit.mg),
  MedicationItem(
      name: 'Enoxaparina', unit: DrugUnit.mg), // geralmente mg (anti-Xa)
  MedicationItem(name: 'Ácido tranexâmico', unit: DrugUnit.mg),

  // =========================
  // Sedação / Anestesia
  // =========================
  MedicationItem(name: 'Midazolam', unit: DrugUnit.mg),
  MedicationItem(name: 'Diazepam', unit: DrugUnit.mg),
  MedicationItem(name: 'Lorazepam', unit: DrugUnit.mg),
  MedicationItem(name: 'Propofol', unit: DrugUnit.mg),
  MedicationItem(name: 'Cetamina', unit: DrugUnit.mg),
  MedicationItem(name: 'Etomidato', unit: DrugUnit.mg),
  MedicationItem(name: 'Dexmedetomidina', unit: DrugUnit.mg),
  MedicationItem(name: 'Rocurônio', unit: DrugUnit.mg),
  MedicationItem(name: 'Succinilcolina', unit: DrugUnit.mg),
  MedicationItem(name: 'Vecurônio', unit: DrugUnit.mg),
  MedicationItem(name: 'Cisatracúrio', unit: DrugUnit.mg),

  // =========================
  // Antibióticos / Infectologia
  // =========================
  MedicationItem(name: 'Amoxicilina', unit: DrugUnit.mg),
  MedicationItem(name: 'Amoxicilina + Clavulanato', unit: DrugUnit.mg),
  MedicationItem(name: 'Cefalexina', unit: DrugUnit.mg),
  MedicationItem(name: 'Cefazolina', unit: DrugUnit.mg),
  MedicationItem(name: 'Ceftriaxona', unit: DrugUnit.mg),
  MedicationItem(name: 'Cefepime', unit: DrugUnit.mg),
  MedicationItem(name: 'Ceftazidima', unit: DrugUnit.mg),
  MedicationItem(name: 'Piperacilina + Tazobactam', unit: DrugUnit.mg),
  MedicationItem(name: 'Azitromicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Claritromicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Clindamicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Metronidazol', unit: DrugUnit.mg),
  MedicationItem(name: 'Doxiciclina', unit: DrugUnit.mg),
  MedicationItem(name: 'Sulfametoxazol + Trimetoprima', unit: DrugUnit.mg),
  MedicationItem(name: 'Ciprofloxacino', unit: DrugUnit.mg),
  MedicationItem(name: 'Levofloxacino', unit: DrugUnit.mg),
  MedicationItem(name: 'Gentamicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Amicacina', unit: DrugUnit.mg),
  MedicationItem(name: 'Vancomicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Linezolida', unit: DrugUnit.mg),
  MedicationItem(name: 'Meropenem', unit: DrugUnit.mg),
  MedicationItem(name: 'Imipenem + Cilastatina', unit: DrugUnit.mg),
  MedicationItem(name: 'Fluconazol', unit: DrugUnit.mg),
  MedicationItem(name: 'Anfotericina B', unit: DrugUnit.mg),
  MedicationItem(name: 'Aciclovir', unit: DrugUnit.mg),
  MedicationItem(name: 'Oseltamivir', unit: DrugUnit.mg),

  // =========================
  // Pediatria (muito usado)
  // =========================
  MedicationItem(name: 'Amoxicilina (pediátrico)', unit: DrugUnit.mg),
  MedicationItem(name: 'Azitromicina (pediátrico)', unit: DrugUnit.mg),
  MedicationItem(name: 'Prednisolona (pediátrico)', unit: DrugUnit.mg),
  MedicationItem(name: 'Salbutamol (pediátrico)', unit: DrugUnit.mg),
  MedicationItem(name: 'Budesonida (pediátrico)', unit: DrugUnit.mg),

  // =========================
  // Endócrino / Metabólico
  // =========================
  MedicationItem(name: 'Metformina', unit: DrugUnit.mg),
  MedicationItem(name: 'Glibenclamida', unit: DrugUnit.mg),
  MedicationItem(name: 'Gliclazida', unit: DrugUnit.mg),
  MedicationItem(name: 'Sitagliptina', unit: DrugUnit.mg),
  MedicationItem(name: 'Empagliflozina', unit: DrugUnit.mg),
  MedicationItem(name: 'Dapagliflozina', unit: DrugUnit.mg),
  MedicationItem(name: 'Semaglutida', unit: DrugUnit.mg),
  MedicationItem(name: 'Liraglutida', unit: DrugUnit.mg),
  MedicationItem(name: 'Levotiroxina', unit: DrugUnit.mg),

  // =========================
  // Neurologia / Psiquiatria
  // =========================
  MedicationItem(name: 'Haloperidol', unit: DrugUnit.mg),
  MedicationItem(name: 'Risperidona', unit: DrugUnit.mg),
  MedicationItem(name: 'Quetiapina', unit: DrugUnit.mg),
  MedicationItem(name: 'Olanzapina', unit: DrugUnit.mg),
  MedicationItem(name: 'Sertralina', unit: DrugUnit.mg),
  MedicationItem(name: 'Fluoxetina', unit: DrugUnit.mg),
  MedicationItem(name: 'Escitalopram', unit: DrugUnit.mg),
  MedicationItem(name: 'Amitriptilina', unit: DrugUnit.mg),
  MedicationItem(name: 'Pregabalina', unit: DrugUnit.mg),
  MedicationItem(name: 'Gabapentina', unit: DrugUnit.mg),
  MedicationItem(name: 'Carbamazepina', unit: DrugUnit.mg),
  MedicationItem(name: 'Valproato', unit: DrugUnit.mg),
  MedicationItem(name: 'Fenitoína', unit: DrugUnit.mg),
  MedicationItem(name: 'Levetiracetam', unit: DrugUnit.mg),

  // =========================
  // Gastro / Hepato
  // =========================
  MedicationItem(name: 'Lactulose', unit: DrugUnit.mg),
  MedicationItem(name: 'Polietilenoglicol (PEG)', unit: DrugUnit.mg),
  MedicationItem(name: 'Butilbrometo de escopolamina', unit: DrugUnit.mg),
  MedicationItem(name: 'Domperidona', unit: DrugUnit.mg),
  MedicationItem(name: 'Mesalazina', unit: DrugUnit.mg),

  // =========================
  // Reumato / Ortopedia
  // =========================
  MedicationItem(name: 'Naproxeno', unit: DrugUnit.mg),
  MedicationItem(name: 'Meloxicam', unit: DrugUnit.mg),
  MedicationItem(name: 'Colchicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Alopurinol', unit: DrugUnit.mg),
  MedicationItem(name: 'Metotrexato', unit: DrugUnit.mg),

  // =========================
  // Hemato / Onco (básicos)
  // =========================
  MedicationItem(name: 'Sulfato ferroso', unit: DrugUnit.mg),
  MedicationItem(name: 'Ácido fólico', unit: DrugUnit.mg),
  MedicationItem(name: 'Vitamina B12 (Cianocobalamina)', unit: DrugUnit.mg),

  // =========================
  // Gineco / Obstetrícia
  // =========================
  MedicationItem(name: 'Ocitocina', unit: DrugUnit.mg),
  MedicationItem(name: 'Misoprostol', unit: DrugUnit.mg),
  MedicationItem(name: 'Sulfato de magnésio', unit: DrugUnit.mg),
  MedicationItem(name: 'Metildopa', unit: DrugUnit.mg),
  MedicationItem(name: 'Nifedipino (tocolítico)', unit: DrugUnit.mg),

  // =========================
  // Dermatologia / Alergia
  // =========================
  MedicationItem(name: 'Loratadina', unit: DrugUnit.mg),
  MedicationItem(name: 'Cetirizina', unit: DrugUnit.mg),
  MedicationItem(name: 'Desloratadina', unit: DrugUnit.mg),
  MedicationItem(name: 'Fexofenadina', unit: DrugUnit.mg),
  MedicationItem(name: 'Hidroxizina', unit: DrugUnit.mg),
  MedicationItem(name: 'Prometazina', unit: DrugUnit.mg),

  // =========================
  // Oftalmo / Otorrino (comuns)
  // =========================
  MedicationItem(name: 'Dexametasona (colírio)', unit: DrugUnit.mg),
  MedicationItem(name: 'Tobramicina', unit: DrugUnit.mg),
  MedicationItem(name: 'Ciprofloxacino (oftálmico)', unit: DrugUnit.mg),

  // =========================
  // ======= ITENS EM UI =======
  // (para habilitar UI/kg + UI/mL automaticamente)
  // =========================
  MedicationItem(name: 'Insulina Regular', unit: DrugUnit.ui),
  MedicationItem(name: 'Insulina NPH', unit: DrugUnit.ui),
  MedicationItem(name: 'Insulina Lispro', unit: DrugUnit.ui),
  MedicationItem(name: 'Insulina Aspart', unit: DrugUnit.ui),
  MedicationItem(name: 'Insulina Glargina', unit: DrugUnit.ui),
  MedicationItem(name: 'Insulina Detemir', unit: DrugUnit.ui),
  MedicationItem(name: 'Insulina Degludeca', unit: DrugUnit.ui),

  MedicationItem(name: 'Heparina', unit: DrugUnit.ui),

  // Alguns aparecem frequentemente em UI/IU em protocolos/rotinas:
  MedicationItem(name: 'Vitamina D (Colecalciferol)', unit: DrugUnit.ui),
  MedicationItem(name: 'Vitamina A (Retinol)', unit: DrugUnit.ui),
  MedicationItem(name: 'Penicilina G Benzatina', unit: DrugUnit.ui),
  MedicationItem(name: 'Penicilina G Cristalina', unit: DrugUnit.ui),

  // Hormônios que muitas vezes são IU:
  MedicationItem(name: 'hCG (Gonadotrofina coriônica)', unit: DrugUnit.ui),
  MedicationItem(name: 'FSH', unit: DrugUnit.ui),
  MedicationItem(name: 'LH', unit: DrugUnit.ui),
];
