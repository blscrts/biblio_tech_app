import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'theme/app_colors.dart';
import 'widgets/app_text_field.dart';
import 'widgets/bibliogest_app_bar.dart';
import 'widgets/form_card.dart';
import 'widgets/password_field.dart';
import 'widgets/primary_button.dart';

/// Pantalla de Inicio de Sesión de BiblioGest.
/// Valida correo y contraseña consultando directamente la colección 'usuarios' en Cloud Firestore.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores para capturar el texto ingresado por el usuario
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Estado de carga para mostrar indicador visual mientras consulta a Firebase
  bool _cargando = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Método asíncrono que consulta Cloud Firestore para validar correo y contraseña.
  /// Incluye validación de campos vacíos y manejo de excepciones (try-catch).
  Future<void> _iniciarSesion() async {
    final correo = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // 1. Validación básica de campos vacíos
    if (correo.isEmpty || password.isEmpty) {
      _mostrarMensaje(
        'Por favor, ingresa tu correo institucional y contraseña.',
        Colors.orange.shade800,
      );
      return;
    }

    setState(() => _cargando = true);

    try {
      // 2. Consulta a la colección 'usuarios' en Cloud Firestore por correo
      final consulta = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('correo', isEqualTo: correo)
          .limit(1)
          .get();

      if (!mounted) return;

      // 3. Verificación de existencia del usuario en la base de datos
      if (consulta.docs.isEmpty) {
        _mostrarMensaje(
          'El correo ingresado no se encuentra registrado en BiblioGest.',
          Colors.red.shade700,
        );
      } else {
        final datosUsuario = consulta.docs.first.data();
        final bool estaActivo = datosUsuario['activo'] ?? false;
        final String passwordGuardada = (datosUsuario['password'] ?? '').toString();
        final String nombre = datosUsuario['nombres'] ?? 'Usuario';
        final String rol = datosUsuario['rol'] ?? 'Lector';
        final String institucion =
            datosUsuario['institucion'] ?? 'Sin institución';

        if (!estaActivo) {
          _mostrarMensaje(
            'Tu cuenta se encuentra inactiva. Contacta al administrador.',
            Colors.red.shade700,
          );
        } else if (passwordGuardada.isNotEmpty && password != passwordGuardada) {
          // 4. Validación de contraseña contra el campo 'password' de Firebase
          _mostrarMensaje(
            'Contraseña incorrecta. Verifica tus credenciales.',
            Colors.red.shade700,
          );
        } else {
          // Acceso exitoso mostrando datos traídos desde la nube
          _mostrarMensaje(
            '¡Bienvenido $nombre! ($rol - $institucion)',
            Colors.green.shade700,
          );

          // Regresa a la pantalla principal si se abrió mediante navegación
          if (Navigator.canPop(context)) {
            Navigator.pop(context, datosUsuario);
          }
        }
      }
    } on FirebaseException catch (e) {
      // Captura errores específicos de conexión o permisos con Firebase
      _mostrarMensaje(
        'Error de conexión con Firebase: ${e.message}',
        Colors.red.shade700,
      );
    } catch (e) {
      // Captura cualquier otro error inesperado en tiempo de ejecución
      _mostrarMensaje(
        'Ocurrió un error inesperado al iniciar sesión.',
        Colors.red.shade700,
      );
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  /// Muestra notificaciones visuales limpias en la parte inferior de la pantalla.
  void _mostrarMensaje(String texto, Color colorFondo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: colorFondo,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD8D0C8),
      // Barra superior reutilizable del proyecto BiblioGest
      appBar: const BiblioGestAppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            // Tarjeta blanca reutilizable con sombra
            child: FormCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xFFE0ECFF),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 48,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Iniciar Sesión',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ingresa tus credenciales de biblioteca',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  // Campo de correo electrónico reutilizable
                  AppTextField(
                    label: 'Correo institucional',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  // Campo de contraseña reutilizable con botón de visibilidad
                  PasswordField(
                    label: 'Contraseña',
                    controller: _passwordController,
                  ),
                  const SizedBox(height: 24),
                  // Indicador de carga o botón principal azul reutilizable
                  _cargando
                      ? const CircularProgressIndicator(color: AppColors.primary)
                      : PrimaryButton(
                          text: 'Ingresar',
                          onPressed: _iniciarSesion,
                        ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      _mostrarMensaje(
                        'Contacta al bibliotecario para restablecer tu clave.',
                        AppColors.primaryDark,
                      );
                    },
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: TextStyle(color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
