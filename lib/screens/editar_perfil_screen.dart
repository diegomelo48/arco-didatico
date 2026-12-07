import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/session.dart';
import '../utils/app_assets.dart';
import '../utils/foto_utils.dart';
import '../widgets/app_icon.dart';

class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({super.key});

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  late final TextEditingController _nomeController;
  late final TextEditingController _instFormController;
  final _authService = AuthService();

  File? _novaFoto;
  bool _removerFoto = false;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    final session = context.read<Session>();
    _nomeController = TextEditingController(text: session.nome ?? '');
    _instFormController = TextEditingController(text: session.formacaoOuInstituicao ?? '');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _instFormController.dispose();
    super.dispose();
  }

  Future<void> _escolherFoto() async {
    final temFoto = _novaFoto != null || (!_removerFoto && (context.read<Session>().foto ?? '').isNotEmpty);

    final acao = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(temFoto ? 'Trocar foto' : 'Adicionar foto'),
              onTap: () => Navigator.of(context).pop('galeria'),
            ),
            if (temFoto)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remover foto'),
                onTap: () => Navigator.of(context).pop('remover'),
              ),
          ],
        ),
      ),
    );

    if (acao == 'remover') {
      setState(() {
        _novaFoto = null;
        _removerFoto = true;
      });
    } else if (acao == 'galeria') {
      final imagem = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: fotoMaxLado.toDouble(),
        maxHeight: fotoMaxLado.toDouble(),
        imageQuality: fotoQualidade,
      );
      if (imagem != null) {
        setState(() {
          _novaFoto = File(imagem.path);
          _removerFoto = false;
        });
      }
    }
  }

  Future<void> _salvar() async {
    setState(() => _carregando = true);
    final session = context.read<Session>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await _authService.atualizarPerfil(
        session: session,
        nome: _nomeController.text,
        formacaoOuInstituicao: _instFormController.text,
        novaFoto: _novaFoto,
        removerFoto: _removerFoto,
      );
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Perfil atualizado!')));
    } on AuthException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.mensagem)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final ImageProvider avatar = _novaFoto != null
        ? FileImage(_novaFoto!)
        : _removerFoto
            ? const AssetImage(AppAssets.defAvatar)
            : fotoProvider(session.foto);

    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: GestureDetector(
                onTap: _escolherFoto,
                child: Stack(
                  children: [
                    CircleAvatar(radius: 56, backgroundImage: avatar),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: const Icon(Icons.add_a_photo, size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Toque na foto para adicionar, trocar ou remover',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                border: OutlineInputBorder(),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12),
                  child: AppIcon(AppAssets.icUsuario, fallback: Icons.person, size: 24),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _instFormController,
              decoration: InputDecoration(
                labelText: session.isDocente ? 'Formação' : 'Instituição',
                border: const OutlineInputBorder(),
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(12),
                  child: AppIcon(AppAssets.icFaculdade, fallback: Icons.account_balance, size: 24),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: TextEditingController(text: session.email ?? ''),
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Email (não editável)',
                border: OutlineInputBorder(),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12),
                  child: AppIcon(AppAssets.icEmail, fallback: Icons.email, size: 24),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _carregando ? null : _salvar,
              child: _carregando
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Salvar alterações'),
            ),
          ],
        ),
      ),
    );
  }
}
