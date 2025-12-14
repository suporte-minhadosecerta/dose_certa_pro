// lib/pages/cadastro_profissional_page.dart

import 'package:flutter/material.dart';

// Está na mesma pasta (pages)
import 'area_atuacao.dart';

// Modelo do perfil
import '../models/perfil_profissional.dart';

// Está na mesma pasta (pages)
import 'perfil_profissional_storage.dart';

class CadastroProfissionalPage extends StatefulWidget {
  const CadastroProfissionalPage({super.key});

  @override
  State<CadastroProfissionalPage> createState() =>
      _CadastroProfissionalPageState();
}

class _CadastroProfissionalPageState extends State<CadastroProfissionalPage> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _numeroRegistroController = TextEditingController();

  AreaAtuacao? _areaSelecionada;
  String? _especialidadeSelecionada;
  String? _tipoRegistroSelecionado;

  List<String> _especialidadesDisponiveis = [];
  List<String> _tiposRegistroDisponiveis = [];

  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarPerfilSalvo();
  }

  Future<void> _carregarPerfilSalvo() async {
    final perfil = await PerfilProfissionalStorage.carregarPerfil();

    if (!mounted) return;

    if (perfil != null) {
      _nomeController.text = perfil.nome;
      _numeroRegistroController.text = perfil.numeroRegistro ?? '';

      if (perfil.areaId != null) {
        try {
          _areaSelecionada = kAreasAtuacao.firstWhere(
            (a) => a.id == perfil.areaId,
          );
          _especialidadesDisponiveis = _areaSelecionada!.especialidades;
          _tiposRegistroDisponiveis = _areaSelecionada!.tiposRegistroPossiveis;
        } catch (_) {}
      }

      _especialidadeSelecionada = perfil.especialidade;
      _tipoRegistroSelecionado = perfil.tipoRegistro;
    }

    setState(() => _carregando = false);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final perfil = PerfilProfissional(
      nome: _nomeController.text.trim(),
      areaId: _areaSelecionada?.id,
      especialidade: _especialidadeSelecionada,
      tipoRegistro: _tipoRegistroSelecionado,
      numeroRegistro: _numeroRegistroController.text.trim().isEmpty
          ? null
          : _numeroRegistroController.text.trim(),

      // ainda não assinou
      assinaturaPath: null,
    );

    await PerfilProfissionalStorage.salvarPerfil(perfil);

    if (!mounted) return;

    // 👉 Depois do cadastro → vai para o Termo de Uso
    Navigator.of(context).pushReplacementNamed('/termo-uso');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _numeroRegistroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Identificação Profissional'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        'Esses dados serão usados no cabeçalho e na assinatura dos PDFs gerados pelo Dose Certa.',
                        style: TextStyle(
                          color: cs.onSurface.withOpacity(0.7),
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nomeController,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo do profissional',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Informe o nome do profissional';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<AreaAtuacao>(
                        decoration: const InputDecoration(
                          labelText: 'Área de atuação',
                          prefixIcon: Icon(Icons.work_outline),
                        ),
                        initialValue: _areaSelecionada,
                        items: kAreasAtuacao.map((area) {
                          return DropdownMenuItem(
                            value: area,
                            child: Text(area.nome),
                          );
                        }).toList(),
                        onChanged: (area) {
                          setState(() {
                            _areaSelecionada = area;

                            if (area != null) {
                              _especialidadesDisponiveis = area.especialidades;
                              _tiposRegistroDisponiveis =
                                  area.tiposRegistroPossiveis;
                              _especialidadeSelecionada = null;
                              _tipoRegistroSelecionado = area.registroPadrao;
                            } else {
                              _especialidadesDisponiveis = [];
                              _tiposRegistroDisponiveis = [];
                              _especialidadeSelecionada = null;
                              _tipoRegistroSelecionado = null;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Especialidade',
                          prefixIcon: Icon(Icons.star_outline),
                        ),
                        initialValue: _especialidadeSelecionada,
                        items: _especialidadesDisponiveis.map((esp) {
                          return DropdownMenuItem(
                            value: esp,
                            child: Text(esp),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _especialidadeSelecionada = value),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Tipo de registro (CRM, CRO, etc.)',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        initialValue: _tipoRegistroSelecionado,
                        items: _tiposRegistroDisponiveis.map((tipo) {
                          return DropdownMenuItem(
                            value: tipo,
                            child: Text(tipo),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _tipoRegistroSelecionado = value),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _numeroRegistroController,
                        decoration: const InputDecoration(
                          labelText: 'Número do registro (ex.: CRM-SP 123456)',
                          prefixIcon: Icon(
                            Icons.confirmation_number_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _salvar,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Salvar e continuar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
