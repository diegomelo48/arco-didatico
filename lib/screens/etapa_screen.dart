import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/arco.dart';
import '../models/etapa.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import 'arquivo_screen.dart';

class EtapaScreen extends StatefulWidget {
  final Arco arco;
  final Etapa etapa;
  final bool acessoRestrito;

  const EtapaScreen({
    super.key,
    required this.arco,
    required this.etapa,
    required this.acessoRestrito,
  });

  @override
  State<EtapaScreen> createState() => _EtapaScreenState();
}

class _EtapaScreenState extends State<EtapaScreen> {
  final _firestore = FirestoreService();
  late final _resumoController = TextEditingController(text: widget.etapa.resumo);
  bool _carregando = false;

  Future<void> _acaoPrincipal(bool docente) async {
    setState(() => _carregando = true);
    try {
      if (docente) {
        await _firestore.aprovarEtapa(widget.arco.id, widget.etapa.ordem);
        _mostrar('Aprovado!');
      } else {
        final session = context.read<Session>();
        if (widget.arco.verificarPermissao(session.uid ?? '', widget.acessoRestrito)) {
          await _firestore.submeterEtapa(widget.arco.id, widget.etapa.ordem, _resumoController.text);
        }
        _mostrar('Enviado com sucesso!');
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _acaoSecundaria(bool docente) async {
    setState(() => _carregando = true);
    try {
      if (docente) {
        await _firestore.reprovarEtapa(widget.arco.id, widget.etapa.ordem);
        _mostrar('Ajustar!');
      } else {
        await _firestore.salvarEtapa(widget.arco.id, widget.etapa.ordem, _resumoController.text);
        _mostrar('Salvo com sucesso!');
      }
      if (docente && mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mostrar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final docente = session.isDocente;
    final mostrarBotoes = !widget.acessoRestrito;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.etapa.nome),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ArquivoScreen(
                  arco: widget.arco,
                  etapaOrdem: widget.etapa.ordem,
                  acessoRestrito: widget.acessoRestrito,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: TextField(
                  controller: _resumoController,
                  enabled: !widget.acessoRestrito,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Escreva o resumo desta etapa...',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (mostrarBotoes)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _carregando ? null : () => _acaoSecundaria(docente),
                        child: Text(docente ? 'Ajustar' : 'Salvar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton(
                        onPressed: _carregando ? null : () => _acaoPrincipal(docente),
                        child: Text(docente ? 'Aprovar' : 'Enviar'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
