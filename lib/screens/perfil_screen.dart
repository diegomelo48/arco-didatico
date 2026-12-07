import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/session.dart';
import '../utils/app_assets.dart';
import '../utils/foto_utils.dart';
import '../widgets/app_icon.dart';
import 'editar_perfil_screen.dart';
import 'login_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  Future<void> _excluirConta(BuildContext context) async {
    final senha = await showDialog<String>(
      context: context,
      builder: (_) => const _ConfirmarExclusaoDialog(),
    );
    if (senha == null || !context.mounted) return;

    final session = context.read<Session>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await AuthService().excluirConta(session, senha);
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
      messenger.showSnackBar(const SnackBar(content: Text('Conta excluída com sucesso.')));
    } on AuthException catch (e) {
      navigator.pop(); // fecha o loading
      messenger.showSnackBar(SnackBar(content: Text(e.mensagem)));
    } catch (e) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();

    return Scaffold(
      appBar: AppBar(title: const Text('Meu perfil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: CircleAvatar(
                radius: 56,
                backgroundImage: fotoProvider(session.foto),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Chip(label: Text(session.isDocente ? 'Docente' : 'Discente')),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const AppIcon(AppAssets.icUsuario, fallback: Icons.person, size: 32),
                    title: const Text('Nome'),
                    subtitle: Text(session.nome ?? ''),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const AppIcon(AppAssets.icFaculdade, fallback: Icons.account_balance, size: 32),
                    title: Text(session.isDocente ? 'Formação' : 'Instituição'),
                    subtitle: Text(session.formacaoOuInstituicao ?? ''),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const AppIcon(AppAssets.icEmail, fallback: Icons.email, size: 32),
                    title: const Text('Email'),
                    subtitle: Text(session.email ?? ''),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Editar perfil'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditarPerfilScreen()),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(color: Theme.of(context).colorScheme.error),
              ),
              icon: const Icon(Icons.delete_forever),
              label: const Text('Excluir conta'),
              onPressed: () => _excluirConta(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmarExclusaoDialog extends StatefulWidget {
  const _ConfirmarExclusaoDialog();

  @override
  State<_ConfirmarExclusaoDialog> createState() => _ConfirmarExclusaoDialogState();
}

class _ConfirmarExclusaoDialogState extends State<_ConfirmarExclusaoDialog> {
  final _senhaController = TextEditingController();

  @override
  void dispose() {
    _senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Excluir conta'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Esta ação é permanente: seu perfil e seu acesso serão apagados e '
            'não poderão ser recuperados.\n\nPara confirmar, digite sua senha.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _senhaController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Senha', border: OutlineInputBorder()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.of(context).pop(_senhaController.text),
          child: const Text('Excluir'),
        ),
      ],
    );
  }
}
