import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

class ViewPdfScreen extends StatefulWidget {
  final String url;
  final String titulo;

  const ViewPdfScreen({super.key, required this.url, required this.titulo});

  @override
  State<ViewPdfScreen> createState() => _ViewPdfScreenState();
}

class _ViewPdfScreenState extends State<ViewPdfScreen> {
  String? _caminhoLocal;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _baixarEAbrir();
  }

  Future<void> _baixarEAbrir() async {
    try {
      final httpClient = HttpClient();
      final request = await httpClient.getUrl(Uri.parse(widget.url));
      final response = await request.close();
      final bytes = await consolidateBytes(response);

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${widget.titulo}');
      await file.writeAsBytes(bytes);

      if (mounted) setState(() => _caminhoLocal = file.path);
    } catch (e) {
      if (mounted) setState(() => _erro = 'Não foi possível carregar o arquivo.');
    }
  }

  Future<List<int>> consolidateBytes(HttpClientResponse response) async {
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: _erro != null
          ? Center(child: Text(_erro!))
          : _caminhoLocal == null
              ? const Center(child: CircularProgressIndicator())
              : PDFView(
                  filePath: _caminhoLocal!,
                  enableSwipe: true,
                  swipeHorizontal: false,
                  autoSpacing: true,
                  pageFling: true,
                ),
    );
  }
}
