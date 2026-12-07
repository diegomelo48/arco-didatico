import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Mantém dados offline em cache e sincroniza automaticamente ao reconectar
  // (substitui o cache SQLite manual do app Android original).
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);

  runApp(const ArcoApp());
}

class ArcoApp extends StatelessWidget {
  const ArcoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => Session(),
      child: MaterialApp(
        title: 'ARCO',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F4E78)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
