import 'package:flutter/material.dart';

import '../models/institucion.dart';
import '../services/api_service.dart';
import '../services/sesion.dart';
import '../theme/app_colors.dart';
import '../widgets/app_dropdown_field.dart';
import '../widgets/app_text_field.dart';
import '../widgets/avatar_picker.dart';
import '../widgets/bibliogest_app_bar.dart';
import '../widgets/form_card.dart';
import '../widgets/password_field.dart';
import '../widgets/primary_button.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key, this.api, this.usuarioId = 1});

  /// Servicio de la API. Si no se envía, usa el real.
  /// (Las pruebas envían uno falso para no depender del servidor.)
  final ApiService? api;

  /// Usuario de la API al que se guarda la institución (temporal).
  final int usuarioId;

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  /// Lista local que se usa cuando la API no responde,
  /// para que el perfil se vea igual con los datos de la sesión.
  static const _institucionesRespaldo = [
    Institucion(id: 1, nombre: 'Biblioteca municipal'),
    Institucion(id: 2, nombre: 'Biblioteca escolar'),
    Institucion(id: 3, nombre: 'Biblioteca universitaria'),
    Institucion(id: 4, nombre: 'Centro comunitario'),
    Institucion(id: 5, nombre: 'Biblioteca parroquial'),
    Institucion(id: 6, nombre: 'Otro'),
  ];

  late final ApiService _api = widget.api ?? ApiService();

  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  List<Institucion> _instituciones = [];
  Institucion? _institucion;

  bool _cargando = true;
  bool _guardando = false;
  bool _sinConexion = false;

  @override
  void initState() {
    super.initState();
    _cargarInstituciones();
  }

  @override
  void dispose() {
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  /// Busca en la lista la institución con ese nombre (sin distinguir mayúsculas).
  Institucion? _buscarInstitucion(String? nombre) {
    if (nombre == null) return null;
    for (final i in _instituciones) {
      if (i.nombre.toLowerCase() == nombre.trim().toLowerCase()) return i;
    }
    return null;
  }

  /// Llena (o vacía) los campos según haya o no sesión iniciada.
  void _sincronizarCampos() {
    final usuario = Sesion.actual.value;
    _nombresCtrl.text = usuario?.nombres ?? '';
    _apellidosCtrl.text = usuario?.apellidos ?? '';
    _passwordCtrl.text = usuario == null ? '' : '********';
    _institucion = _buscarInstitucion(usuario?.institucion);
  }

  Future<void> _cargarInstituciones() async {
    setState(() => _cargando = true);

    try {
      final instituciones = await _api.obtenerInstituciones();
      if (!mounted) return;
      setState(() {
        _instituciones = instituciones;
        _sinConexion = false;
        _sincronizarCampos();
        _cargando = false;
      });
    } on ApiException {
      // La API no responde: el perfil igual se muestra con los datos de la
      // sesión, pero sin poder guardar cambios.
      if (!mounted) return;
      setState(() {
        _instituciones = _institucionesRespaldo;
        _sinConexion = true;
        _sincronizarCampos();
        _cargando = false;
      });
    }
  }

  void _cerrarSesion() {
    Sesion.cerrar();
    setState(_sincronizarCampos);
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _guardar() async {
    final institucion = _institucion;
    if (institucion == null) {
      _mostrarMensaje('Selecciona tu institución o espacio comunitario');
      return;
    }

    setState(() => _guardando = true);
    try {
      await _api.actualizarInstitucion(widget.usuarioId, institucion.id);
      if (!mounted) return;
      _mostrarMensaje('Cambios guardados');
    } on ApiException catch (e) {
      if (!mounted) return;
      _mostrarMensaje(e.mensaje);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade100,
      appBar: const BiblioGestAppBar(),
      body: SafeArea(
        child: Center(
          child: _cargando
              ? const CircularProgressIndicator()
              : _formulario(),
        ),
      ),
    );
  }

  Widget _avisoSinConexion() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.cloud_off, color: Colors.orange.shade800),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Sin conexión con el servidor: por ahora no se pueden guardar cambios.',
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: _cargarInstituciones,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _formulario() {
    final logueado = Sesion.actual.value != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: FormCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AvatarPicker(
              // TODO: integrar image_picker
              onChangePhoto: () => _mostrarMensaje('Próximamente'),
            ),
            const SizedBox(height: 12),
            if (_sinConexion) _avisoSinConexion(),
            if (!logueado) ...[
              const Text(
                'Inicia sesión para ver los datos de tu perfil.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.primaryDark, fontSize: 16),
              ),
              const SizedBox(height: 12),
            ],
            AppTextField(
              label: 'Nombres',
              controller: _nombresCtrl,
              readOnly: true,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Apellidos',
              controller: _apellidosCtrl,
              readOnly: true,
            ),
            const SizedBox(height: 16),
            // Sin sesión, la lista se ve apagada y no se puede tocar.
            IgnorePointer(
              ignoring: !logueado,
              child: Opacity(
                opacity: logueado ? 1 : 0.5,
                child: AppDropdownField<Institucion>(
                  // Al cambiar la sesión se reconstruye con su valor inicial.
                  key: ValueKey(logueado),
                  label: 'Institución o Espacio Comunitario',
                  items: _instituciones,
                  value: _institucion,
                  itemLabel: (i) => i.nombre,
                  onChanged: (v) => setState(() => _institucion = v),
                ),
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Seguridad y Contraseña',
              controller: _passwordCtrl,
              readOnly: true,
            ),
            TextButton(
              // TODO: navegar a la pantalla de cambio de contraseña
              onPressed: logueado ? () {} : null,
              child: const Text(
                'Cambiar contraseña',
                style: TextStyle(color: AppColors.primaryDark, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              text: _guardando ? 'Guardando...' : 'Guardar cambios',
              onPressed:
                  (!logueado || _guardando || _sinConexion) ? null : _guardar,
            ),
            const SizedBox(height: 8),
            if (logueado)
              TextButton(
                onPressed: _cerrarSesion,
                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: AppColors.primaryDark, fontSize: 16),
                ),
              )
            else
              PrimaryButton(
                text: 'Iniciar sesión',
                onPressed: () => Navigator.pushNamed(context, '/login'),
              ),
          ],
        ),
      ),
    );
  }
}