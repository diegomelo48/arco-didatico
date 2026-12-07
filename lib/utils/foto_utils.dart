import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'app_assets.dart';

/// A foto de perfil fica guardada no próprio documento do usuário no Firestore,
/// como texto base64 (imagem reduzida para ~256 px), sem precisar do Cloud
/// Storage (que agora exige o plano pago Blaze).
///
/// Compatível com contas antigas: se o campo `foto` for uma URL (http...),
/// continua sendo carregada pela rede.
const int fotoMaxLado = 256;
const int fotoQualidade = 70;

/// Converte a imagem escolhida (já reduzida pelo image_picker) em base64.
Future<String> fotoParaBase64(File arquivo) async {
  final bytes = await arquivo.readAsBytes();
  return base64Encode(bytes);
}

/// Devolve o ImageProvider certo para o valor salvo em `foto`.
ImageProvider fotoProvider(String? foto) {
  if (foto == null || foto.isEmpty) return const AssetImage(AppAssets.defAvatar);
  if (foto.startsWith('http')) return CachedNetworkImageProvider(foto);
  try {
    return MemoryImage(base64Decode(foto));
  } catch (_) {
    return const AssetImage(AppAssets.defAvatar);
  }
}
