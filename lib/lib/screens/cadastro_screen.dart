import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/session.dart';
import '../utils/app_assets.dart';
import '../utils/foto_utils.dart';
import '../widgets/app_icon.dart';
import 'login_screen.dart';
import 'menu_principal_screen.dart';

enum _Perfil { discente, docente }

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _nomeController = TextEditingController();
  final _instFormController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _authService = AuthService();

  _Perfil _perfil = _Perfil.discente;
  File? _foto;
  bool _carregando = false;

  Future<void> _selecionarImagem() async {
    final picker = ImagePicker();
    final imagem = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: fotoMaxLado.toDouble(),
      maxHeight: fotoMaxLado.toDouble(),
      imageQuality: fotoQualidade,
    );
    if (imagem != null) {
      setState(() => _foto = File(imagem.path));
    }
  }

  Future<void> _cadastrar() async {
    if (_nomeController.text.isEmpty ||
        _instFormController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _senhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos!')),
      );
      return;
    }

    setState(() => _carregando = true);
    final session = context.read<Session>();

    try {
      if (_perfil == _Perfil.docente) {
        await _authService.cadastrarDocente(
          session: session,
          nome: _nomeController.text,
          formacao: _instFormController.text,
          email: _emailController.text.trim(),
          senha: _senhaController.text,
          foto: _foto,
        );
      } else {
        await _authService.cadastrarDiscente(
          session: session,
          nome: _nomeController.text,
          instituicao: _instFormController.text,
          email: _emailController.text.trim(),
          senha: _senhaController.text,
          foto: _foto,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MenuPrincipalScreen()),
        (route) => false,
      );
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.mensagem)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastro'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
            child: const Text('Já tenho conta', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _selecionarImagem,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: _foto != null
                            ? FileImage(_foto!) as ImageProvider
                            : const AssetImage(AppAssets.defAvatar),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(Icons.add_a_photo, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Foto (opcional)',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              SegmentedButton<_Perfil>(
                segments: const [
                  ButtonSegment(value: _Perfil.discente, label: Text('Discente')),
                  ButtonSegment(value: _Perfil.docente, label: Text('Docente')),
                ],
                selected: {_perfil},
                onSelectionChanged: (novo) => setState(() => _perfil = novo.first),
              ),
              const SizedBox(height: 16),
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
                  labelText: _perfil == _Perfil.discente ? 'Instituição' : 'Formação',
                  border: const OutlineInputBorder(),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: const AppIcon(AppAssets.icFaculdade, fallback: Icons.account_balance, size: 24),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(12),
                    child: AppIcon(AppAssets.icEmail, fallback: Icons.email, size: 24),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _senhaController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Senha',
                  border: OutlineInputBorder(),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(12),
                    child: AppIcon(AppAssets.icSenha, fallback: Icons.key, size: 24),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _carregando ? null : _cadastrar,
                child: _carregando
                    ? const SizedBox(
                        height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Cadastrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
