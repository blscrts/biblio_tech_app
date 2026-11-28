import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';

/// Punto de entrada principal de la aplicación BiblioGest.
/// Inicializa la conexión en la nube con Firebase antes de cargar la interfaz.
void main() async {
  // Asegura que los enlaces de Flutter estén listos antes de llamar a Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Firebase usando las credenciales web del proyecto bibliogest-app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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
        colorSchemeSeed: const Color(0xFF0B7BD6),
      ),
      home: const LoginScreen(),
    );
  }
}
