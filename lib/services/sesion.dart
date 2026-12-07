import 'package:flutter/foundation.dart';

/// Datos del usuario que inició sesión (vienen de Cloud Firestore).
class UsuarioSesion {
  const UsuarioSesion({
    required this.id,
    required this.correo,
    required this.nombres,
    this.apellidos = '',
    this.rol = 'Lector',
    this.institucion = '',
  });

  final String id; // id del documento en Firestore
  final String correo;
  final String nombres;
  final String apellidos;
  final String rol;
  final String institucion;
}

/// Sesión actual de la app. Vacía al abrir; el login la llena.
/// Cualquier pantalla puede consultarla con Sesion.actual.value.
class Sesion {
  Sesion._();

  static final ValueNotifier<UsuarioSesion?> actual =
      ValueNotifier<UsuarioSesion?>(null);

  static bool get activa => actual.value != null;

  static void iniciar(UsuarioSesion usuario) => actual.value = usuario;

  static void cerrar() => actual.value = null;
}