import 'package:flutter/material.dart';

import 'cadastro_screen.dart';

class PreCadastroScreen extends StatelessWidget {
  const PreCadastroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bem-vindo')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.school, size: 96),
              const SizedBox(height: 24),
              const Text(
                'Vamos criar sua conta no ARCO. No próximo passo você informa '
                'seus dados e escolhe se é docente ou discente.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Avançar'),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const CadastroScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
