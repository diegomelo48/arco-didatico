import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/session.dart';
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
    final imagem = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (imagem != null) {
      setState(() => _foto = File(imagem.path));
    }
  }

  Future<void> _cadastrar() async {
    if (_nomeController.text.isEmpty ||
        _instFormController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _senhaController.text.isEmpty ||
        _foto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos e selecione uma foto!')),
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
          foto: _foto!,
        );
      } else {
        await _authService.cadastrarDiscente(
          session: session,
          nome: _nomeController.text,
          instituicao: _instFormController.text,
          email: _emailController.text.trim(),
          senha: _senhaController.text,
          foto: _foto!,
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
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: _foto != null ? FileImage(_foto!) : null,
                    child: _foto == null ? const Icon(Icons.add_a_photo, size: 32) : null,
                  ),
                ),
              ),
              const SizedBox(height: 24),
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
                decoration: const InputDecoration(labelText: 'Nome completo', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _instFormController,
                decoration: InputDecoration(
                  labelText: _perfil == _Perfil.discente ? 'Instituição' : 'Formação',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _senhaController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Senha', border: OutlineInputBorder()),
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
