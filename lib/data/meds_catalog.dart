import '../domain/medication_def.dart';

const medsCatalog = <MedicationDef>[
  MedicationDef(
    id: 'dipirona',
    name: 'Dipirona',
    amountUnit: AmountUnit.mg,
    supportsMgUi: false,
    presentations: [
      Presentation(
        label: '500 mg/mL',
        concentration: 500,
        unit: ConcentrationUnit.mgMl,
      ),
      Presentation(
        label: '100 mg/mL',
        concentration: 100,
        unit: ConcentrationUnit.mgMl,
      ),
    ],
  ),
  MedicationDef(
    id: 'paracetamol',
    name: 'Paracetamol',
    amountUnit: AmountUnit.mg,
    supportsMgUi: false,
    presentations: [
      Presentation(
        label: '10 mg/mL',
        concentration: 10,
        unit: ConcentrationUnit.mgMl,
      ),
      Presentation(
        label: '32 mg/mL',
        concentration: 32,
        unit: ConcentrationUnit.mgMl,
      ),
    ],
  ),
  MedicationDef(
    id: 'insulina_regular',
    name: 'Insulina Regular',
    amountUnit: AmountUnit.ui,
    supportsMgUi: false,
    presentations: [
      Presentation(
        label: '100 UI/mL (U-100)',
        concentration: 100,
        unit: ConcentrationUnit.uiMl,
      ),
    ],
  ),
  MedicationDef(
    id: 'heparina',
    name: 'Heparina',
    amountUnit: AmountUnit.ui,
    supportsMgUi: false,
    presentations: [
      Presentation(
        label: '5.000 UI/mL',
        concentration: 5000,
        unit: ConcentrationUnit.uiMl,
      ),
    ],
  ),
];
