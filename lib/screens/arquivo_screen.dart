import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/arco.dart';
import '../models/arquivo.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../services/storage_service.dart';
import '../widgets/arquivo_list_item.dart';
import 'view_pdf_screen.dart';

class ArquivoScreen extends StatefulWidget {
  final Arco arco;
  final int etapaOrdem;
  final bool acessoRestrito;

  const ArquivoScreen({
    super.key,
    required this.arco,
    required this.etapaOrdem,
    required this.acessoRestrito,
  });

  @override
  State<ArquivoScreen> createState() => _ArquivoScreenState();
}

class _ArquivoScreenState extends State<ArquivoScreen> {
  final _firestore = FirestoreService();
  final _storage = StorageService();
  bool _enviando = false;

  Future<void> _selecionarEEnviar() async {
    final arquivo = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (arquivo == null || arquivo.path == null) return;

    setState(() => _enviando = true);
    try {
      final path = arquivo.path!;
      final nome = arquivo.name;
      final url = await _storage.uploadArquivoEtapa(
        arcoId: widget.arco.id,
        etapaOrdem: widget.etapaOrdem.toString(),
        arquivo: File(path),
        nomeArquivo: nome,
      );
      await _firestore.novoArquivoEtapa(
        arcoId: widget.arco.id,
        ordem: widget.etapaOrdem,
        nome: nome,
        url: url,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload feito com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _apagar(Arquivo arquivo) async {
    final session = context.read<Session>();
    final podeApagar = widget.arco.verificarPermissao(session.uid ?? '', widget.acessoRestrito);
    if (!podeApagar) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagando Arquivo'),
        content: const Text('Tem certeza?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Não')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sim')),
        ],
      ),
    );
    if (confirmar == true) {
      await _storage.apagarArquivo(arquivo.url);
      await _firestore.apagarArquivo(
        arcoId: widget.arco.id,
        ordem: widget.etapaOrdem,
        arquivoId: arquivo.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final esconderUpload = session.isDocente || widget.acessoRestrito;

    return Scaffold(
      appBar: AppBar(title: const Text('Arquivos')),
      body: StreamBuilder<List<Arquivo>>(
        stream: _firestore.arquivosEtapa(widget.arco.id, widget.etapaOrdem),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final arquivos = snapshot.data!;
          if (arquivos.isEmpty) {
            return const Center(child: Text('Nenhum arquivo enviado.'));
          }
          return ListView.builder(
            itemCount: arquivos.length,
            itemBuilder: (context, i) {
              final arquivo = arquivos[i];
              return ArquivoListItem(
                arquivo: arquivo,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ViewPdfScreen(url: arquivo.url, titulo: arquivo.nome)),
                ),
                onLongPress: () => _apagar(arquivo),
              );
            },
          );
        },
      ),
      floatingActionButton: esconderUpload
          ? null
          : FloatingActionButton(
              onPressed: _enviando ? null : _selecionarEEnviar,
              child: _enviando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload_file),
            ),
    );
  }
}
