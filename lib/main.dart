import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/libros_screen.dart';
import 'screens/perfil_screen.dart';
import 'theme/app_colors.dart';

/// Punto de entrada de BiblioGest.
/// Inicializa Firebase (login) y luego carga la app con sus rutas.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BiblioGestApp());
}

class BiblioGestApp extends StatelessWidget {
  const BiblioGestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BiblioGest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/catalogo': (_) => const LibrosScreen(),
        '/perfil': (_) => const PerfilScreen(),
      },
    );
  }
}
