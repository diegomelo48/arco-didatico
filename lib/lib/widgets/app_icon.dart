import 'package:flutter/material.dart';

/// Ícone vindo de assets/images, com um ícone do Material como reserva caso
/// o arquivo não seja encontrado.
class AppIcon extends StatelessWidget {
  final String asset;
  final IconData fallback;
  final double size;

  const AppIcon(this.asset, {super.key, this.fallback = Icons.circle, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(fallback, size: size),
    );
  }
}
