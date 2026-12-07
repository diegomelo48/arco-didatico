import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/session.dart';
import '../utils/app_assets.dart';
import '../utils/foto_utils.dart';
import '../widgets/app_icon.dart';
import 'arco_screen_lista.dart';
import 'login_screen.dart';
import 'novo_arco_screen.dart';
import 'perfil_screen.dart';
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
        title: const Text('Arco Didático'),
        actions: [
          IconButton(
            tooltip: 'Meu perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PerfilScreen()),
            ),
          ),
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
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PerfilScreen()),
                ),
                child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: fotoProvider(session.foto),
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
            ),
            const SizedBox(height: 16),
            _MenuCard(
              icon: docente
                  ? const AppIcon(AppAssets.icEmail, fallback: Icons.mail, size: 36)
                  : const AppIcon(AppAssets.icNew, fallback: Icons.add_box, size: 36),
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
              icon: const AppIcon(AppAssets.icMeusArcos, fallback: Icons.folder_special, size: 36),
              titulo: 'Meus Arcos',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArcoListaScreen(modo: ArcoListaModo.meusArcos),
                ),
              ),
            ),
            _MenuCard(
              icon: const AppIcon(AppAssets.icCompartilhados, fallback: Icons.share, size: 36),
              titulo: 'Arcos Compartilhados',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArcoListaScreen(modo: ArcoListaModo.compartilhados),
                ),
              ),
            ),
            _MenuCard(
              icon: const AppIcon(AppAssets.icAvaliacao, fallback: Icons.rate_review, size: 36),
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
  final Widget icon;
  final String titulo;
  final VoidCallback onTap;

  const _MenuCard({required this.icon, required this.titulo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: icon,
        title: Text(titulo, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
