import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/session.dart';
import 'arco_screen_lista.dart';
import 'login_screen.dart';
import 'novo_arco_screen.dart';
import 'sobre_screen.dart';
import 'solicitacoes_screen.dart';

class MenuPrincipalScreen extends StatelessWidget {
  const MenuPrincipalScreen({super.key});

  Future<void> _sair(BuildContext context) async {
    final session = context.read<Session>();
    await AuthService().logout(session);
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final docente = session.isDocente;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ARCO'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SobreScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _sair(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage:
                          (session.foto ?? '').isNotEmpty ? CachedNetworkImageProvider(session.foto!) : null,
                      child: (session.foto ?? '').isEmpty ? const Icon(Icons.person, size: 32) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(session.nome ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(session.formacaoOuInstituicao ?? ''),
                          Text(session.email ?? '', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _MenuCard(
              icon: docente ? Icons.mail : Icons.add_box,
              titulo: docente ? 'Solicitações' : 'Novo Arco',
              onTap: () {
                if (docente) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SolicitacoesScreen()),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NovoArcoScreen()),
                  );
                }
              },
            ),
            _MenuCard(
              icon: Icons.folder_special,
              titulo: 'Meus Arcos',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArcoListaScreen(modo: ArcoListaModo.meusArcos),
                ),
              ),
            ),
            _MenuCard(
              icon: Icons.share,
              titulo: 'Arcos Compartilhados',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArcoListaScreen(modo: ArcoListaModo.compartilhados),
                ),
              ),
            ),
            _MenuCard(
              icon: Icons.rate_review,
              titulo: 'Avaliação do App',
              onTap: () => launchUrl(Uri.parse('https://forms.gle/bx9SP2im4zkb5rVq9')),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final VoidCallback onTap;

  const _MenuCard({required this.icon, required this.titulo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(titulo, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
