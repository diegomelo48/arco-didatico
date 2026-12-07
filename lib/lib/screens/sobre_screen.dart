import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Guia institucional em PDF. No app original ficava embutido como asset
/// (`1-GUIA-O-software-ADP-03-10-2022.pdf`) e também podia ser baixado do
/// Firebase Storage. Aqui replicamos o mesmo comportamento:
/// - o PDF precisa ser colocado em `assets/guia.pdf` (ver pubspec.yaml)
/// - o botão de download abre o link direto do Storage
class SobreScreen extends StatefulWidget {
  const SobreScreen({super.key});

  @override
  State<SobreScreen> createState() => _SobreScreenState();
}

class _SobreScreenState extends State<SobreScreen> {
  static const _urlDownload =
      'https://firebasestorage.googleapis.com/v0/b/arco-66bd8.appspot.com/o/guia.pdf?alt=media';

  String? _caminhoLocal;

  @override
  void initState() {
    super.initState();
    _prepararAsset();
  }

  Future<void> _prepararAsset() async {
    try {
      final bytes = await DefaultAssetBundle.of(context).load('assets/1-GUIA-O-software-ADP-03-10-2022.pdf');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/guia.pdf');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      if (mounted) setState(() => _caminhoLocal = file.path);
    } catch (_) {
      // Asset ainda não adicionado ao projeto — ver README.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => launchUrl(Uri.parse(_urlDownload), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: _caminhoLocal == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Guia institucional não encontrado localmente.\n'
                  'Adicione o arquivo em assets/guia.pdf ou use o botão de download.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : PDFView(filePath: _caminhoLocal!),
    );
  }
}
