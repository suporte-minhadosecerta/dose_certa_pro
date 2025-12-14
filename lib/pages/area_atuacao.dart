// lib/models/area_atuacao.dart

class AreaAtuacao {
  final String id;
  final String nome;
  final String registroPadrao;
  final List<String> tiposRegistroPossiveis;
  final List<String> especialidades;

  const AreaAtuacao({
    required this.id,
    required this.nome,
    required this.registroPadrao,
    required this.tiposRegistroPossiveis,
    required this.especialidades,
  });
}

const List<AreaAtuacao> kAreasAtuacao = [
  // ======================
  // MEDICINA
  // ======================
  AreaAtuacao(
    id: 'med',
    nome: 'Medicina',
    registroPadrao: 'CRM',
    tiposRegistroPossiveis: ['CRM'],
    especialidades: [
      'Clínica Geral',
      'Dermatologia',
      'Medicina Estética',
      'Anestesiologia',
      'Pediatria',
      'Ginecologia e Obstetrícia',
      'Endocrinologia',
      'Cardiologia',
      'Cirurgia Geral',
      'Cirurgia Plástica',
      'Medicina do Trabalho',
      'Medicina Intensiva',
      'Radiologia',
      'Psiquiatria',
      'Neurologia',
    ],
  ),

  // ======================
  // ODONTOLOGIA
  // ======================
  AreaAtuacao(
    id: 'odonto',
    nome: 'Odontologia',
    registroPadrao: 'CRO',
    tiposRegistroPossiveis: ['CRO'],
    especialidades: [
      'Clínico Geral',
      'Ortodontia',
      'Implantodontia',
      'Endodontia',
      'Periodontia',
      'Prótese Dentária',
      'Harmonização Orofacial',
      'Cirurgia Bucomaxilofacial',
      'Odontopediatria',
      'Radiologia Odontológica',
    ],
  ),

  // ======================
  // ENFERMAGEM
  // ======================
  AreaAtuacao(
    id: 'enf',
    nome: 'Enfermagem',
    registroPadrao: 'COREN',
    tiposRegistroPossiveis: ['COREN'],
    especialidades: [
      'Enfermagem Geral',
      'Enfermagem em UTI',
      'Enfermagem Estética',
      'Enfermagem Pediátrica',
      'Enfermagem Obstétrica',
      'Enfermagem Oncológica',
    ],
  ),

  // ======================
  // FARMÁCIA
  // ======================
  AreaAtuacao(
    id: 'farm',
    nome: 'Farmácia',
    registroPadrao: 'CRF',
    tiposRegistroPossiveis: ['CRF'],
    especialidades: [
      'Farmácia Clínica',
      'Farmácia Estética',
      'Farmácia Hospitalar',
      'Análises Clínicas',
      'Terapia Injetável',
    ],
  ),

  // ======================
  // BIOMEDICINA
  // ======================
  AreaAtuacao(
    id: 'biomed',
    nome: 'Biomedicina',
    registroPadrao: 'CRBM',
    tiposRegistroPossiveis: ['CRBM'],
    especialidades: [
      'Biomedicina Estética',
      'Análises Clínicas',
      'Imagem',
      'Terapias Injetáveis',
      'Microbiologia',
    ],
  ),

  // ======================
  // ESTÉTICA / MULTIDISCIPLINAR
  // ======================
  AreaAtuacao(
    id: 'estetica',
    nome: 'Estética / Multidisciplinar',
    registroPadrao: 'CRM',
    tiposRegistroPossiveis: ['CRM', 'CRO', 'CRBM', 'CRF', 'COREN'],
    especialidades: [
      'Harmonização Orofacial',
      'Estética Avançada',
      'Procedimentos Injetáveis',
      'Laser',
      'Cosmetologia',
    ],
  ),

  // ======================
  // MEDICINA VETERINÁRIA
  // ======================
  AreaAtuacao(
    id: 'vet',
    nome: 'Medicina Veterinária',
    registroPadrao: 'CRMV',
    tiposRegistroPossiveis: ['CRMV'],
    especialidades: [
      'Pequenos Animais',
      'Grandes Animais',
      'Anestesia Veterinária',
      'Cirurgia Veterinária',
      'Dermatologia Veterinária',
    ],
  ),

  // ======================
  // NUTRIÇÃO
  // ======================
  AreaAtuacao(
    id: 'nutri',
    nome: 'Nutrição',
    registroPadrao: 'CRN',
    tiposRegistroPossiveis: ['CRN'],
    especialidades: [
      'Nutrição Clínica',
      'Nutrição Esportiva',
      'Nutrição Estética',
    ],
  ),

  // ======================
  // FISIOTERAPIA
  // ======================
  AreaAtuacao(
    id: 'fisio',
    nome: 'Fisioterapia',
    registroPadrao: 'CREFITO',
    tiposRegistroPossiveis: ['CREFITO'],
    especialidades: [
      'Fisioterapia Geral',
      'Fisioterapia Dermatofuncional',
      'Fisioterapia Ortopédica',
      'Fisioterapia Respiratória',
      'Fisioterapia Neurológica',
    ],
  ),

  // ======================
  // TERAPIA OCUPACIONAL
  // ======================
  AreaAtuacao(
    id: 'to',
    nome: 'Terapia Ocupacional',
    registroPadrao: 'CREFITO',
    tiposRegistroPossiveis: ['CREFITO'],
    especialidades: [
      'TO Geral',
      'Reabilitação Física',
      'Saúde Mental',
      'Pediatria',
    ],
  ),

  // ======================
  // PSICOLOGIA
  // ======================
  AreaAtuacao(
    id: 'psi',
    nome: 'Psicologia',
    registroPadrao: 'CRP',
    tiposRegistroPossiveis: ['CRP'],
    especialidades: [
      'Psicologia Clínica',
      'Psicologia Hospitalar',
      'Psicologia Estética (pré e pós-procedimentos)',
      'Psicologia do Esporte',
    ],
  ),

  // ======================
  // EDUCAÇÃO FÍSICA
  // ======================
  AreaAtuacao(
    id: 'edf',
    nome: 'Educação Física',
    registroPadrao: 'CREF',
    tiposRegistroPossiveis: ['CREF'],
    especialidades: [
      'Condicionamento Físico',
      'Musculação',
      'Personal Trainer',
      'Reabilitação Funcional',
    ],
  ),
];
