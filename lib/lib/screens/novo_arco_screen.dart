import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/discente.dart';
import '../models/docente.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../utils/app_assets.dart';
import '../widgets/app_icon.dart';
import '../widgets/discente_list_item.dart';
import '../widgets/discente_list_item_simples.dart';
import '../widgets/docente_list_item.dart';

class NovoArcoScreen extends StatefulWidget {
  const NovoArcoScreen({super.key});

  @override
  State<NovoArcoScreen> createState() => _NovoArcoScreenState();
}

class _NovoArcoScreenState extends State<NovoArcoScreen> {
  final _tituloController = TextEditingController();
  final _firestore = FirestoreService();

  Docente? _orientador;
  final List<Discente> _discentes = [];
  bool _carregando = false;

  Future<void> _selecionarOrientador() async {
    final selecionado = await showModalBottomSheet<Docente>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SelecionarDocenteSheet(firestore: _firestore),
    );
    if (selecionado != null) {
      setState(() => _orientador = selecionado);
    }
  }

  Future<void> _selecionarDiscentes() async {
    final selecionados = await showModalBottomSheet<List<Discente>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SelecionarDiscentesSheet(
        firestore: _firestore,
        jaSelecionados: _discentes,
      ),
    );
    if (selecionados != null) {
      setState(() {
        _discentes
          ..clear()
          ..addAll(selecionados);
      });
    }
  }

  Future<void> _criar() async {
    if (_tituloController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o título do Arco!')),
      );
      return;
    }
    if (_orientador == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um orientador!')),
      );
      return;
    }

    setState(() => _carregando = true);
    final session = context.read<Session>();
    try {
      await _firestore.criarArco(
        nome: _tituloController.text,
        idCriador: session.uid!,
        orientador: _orientador!,
        discentes: _discentes,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Arco')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título do Arco',
                border: OutlineInputBorder(),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12),
                  child: AppIcon(AppAssets.icTitulo, fallback: Icons.edit, size: 24),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              tileColor: Theme.of(context).colorScheme.surfaceVariant,
              leading: const AppIcon(AppAssets.icOrientador, fallback: Icons.person_pin, size: 32),
              title: Text(_orientador?.nome ?? 'Selecionar orientador'),
              subtitle: _orientador != null ? Text(_orientador!.email) : null,
              onTap: _selecionarOrientador,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    AppIcon(AppAssets.icDiscentes, fallback: Icons.groups, size: 28),
                    SizedBox(width: 8),
                    Text('Discentes', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                FloatingActionButton.small(
                  onPressed: _selecionarDiscentes,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            if (_discentes.isEmpty) const Text('Nenhum discente adicionado.'),
            ..._discentes.map(
              (d) => DiscenteListItemSimples(
                discente: d,
                onRemover: () => setState(() => _discentes.remove(d)),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _carregando ? null : _criar,
                    child: _carregando
                        ? const SizedBox(
                            height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Criar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelecionarDocenteSheet extends StatelessWidget {
  final FirestoreService firestore;

  const _SelecionarDocenteSheet({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.7,
        child: StreamBuilder<List<Docente>>(
          stream: firestore.listarDocentes(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final docentes = snapshot.data!;
            return ListView.builder(
              itemCount: docentes.length,
              itemBuilder: (context, i) => DocenteListItem(
                docente: docentes[i],
                onTap: () => Navigator.of(context).pop(docentes[i]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SelecionarDiscentesSheet extends StatefulWidget {
  final FirestoreService firestore;
  final List<Discente> jaSelecionados;

  const _SelecionarDiscentesSheet({required this.firestore, required this.jaSelecionados});

  @override
  State<_SelecionarDiscentesSheet> createState() => _SelecionarDiscentesSheetState();
}

class _SelecionarDiscentesSheetState extends State<_SelecionarDiscentesSheet> {
  final Set<String> _selecionadosIds = {};

  @override
  void initState() {
    super.initState();
    _selecionadosIds.addAll(widget.jaSelecionados.map((d) => d.id));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.8,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Selecionar discentes (máx. 10)', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Discente>>(
                stream: widget.firestore.listarDiscentes(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final discentes = snapshot.data!;
                  return ListView.builder(
                    itemCount: discentes.length,
                    itemBuilder: (context, i) {
                      final d = discentes[i];
                      d.checked = _selecionadosIds.contains(d.id);
                      return DiscenteListItem(
                        discente: d,
                        onChanged: (marcado) {
                          if (marcado && _selecionadosIds.length >= 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Máximo de 10 discentes por Arco.')),
                            );
                            return;
                          }
                          setState(() {
                            if (marcado) {
                              _selecionadosIds.add(d.id);
                            } else {
                              _selecionadosIds.remove(d.id);
                            }
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                onPressed: () async {
                  final todos = await widget.firestore.listarDiscentes().first;
                  final selecionados = todos.where((d) => _selecionadosIds.contains(d.id)).toList();
                  if (context.mounted) Navigator.of(context).pop(selecionados);
                },
                child: const Text('Concluir'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
