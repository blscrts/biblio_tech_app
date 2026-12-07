// Pruebas del módulo "Perfil de usuario" de BiblioGest.
// Ejecutar con: flutter test test/perfil_screen_test.dart --reporter expanded
//
// Estas pruebas NO usan la API real ni Firebase: usan una API simulada
// (FakeApiService) y una sesión creada a mano.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:biblio_tech_app/models/institucion.dart';
import 'package:biblio_tech_app/models/usuario.dart';
import 'package:biblio_tech_app/screens/perfil_screen.dart';
import 'package:biblio_tech_app/services/api_service.dart';
import 'package:biblio_tech_app/services/sesion.dart';
import 'package:biblio_tech_app/widgets/password_field.dart';
import 'package:biblio_tech_app/widgets/primary_button.dart';

/// API simulada: devuelve datos fijos y recuerda qué institución se guardó.
class FakeApiService implements ApiService {
  int? ultimaInstitucionGuardada;

  @override
  Future<List<Institucion>> obtenerInstituciones() async => const [
        Institucion(id: 1, nombre: 'Biblioteca municipal'),
        Institucion(id: 2, nombre: 'Biblioteca escolar'),
        Institucion(id: 3, nombre: 'Biblioteca universitaria'),
        Institucion(id: 4, nombre: 'Centro comunitario'),
        Institucion(id: 5, nombre: 'Biblioteca parroquial'),
        Institucion(id: 6, nombre: 'Otro'),
      ];

  @override
  Future<Usuario> obtenerUsuario(int id) async => const Usuario(
        id: 1,
        nombres: 'Ana María',
        apellidos: 'Torres Rojas',
      );

  @override
  Future<Usuario> actualizarInstitucion(int id, int institucionId) async {
    ultimaInstitucionGuardada = institucionId;
    return Usuario(
      id: id,
      nombres: 'Ana María',
      apellidos: 'Torres Rojas',
      institucionId: institucionId,
    );
  }
}

/// API simulada que no responde (como si el servidor estuviera apagado).
class ApiCaida extends FakeApiService {
  @override
  Future<List<Institucion>> obtenerInstituciones() async =>
      throw ApiException('No se pudo conectar con el servidor');
}

/// Usuario de prueba que "inició sesión" (sin institución registrada).
const usuarioPrueba = UsuarioSesion(
  id: 'u1',
  correo: 'ana@bibliogest.edu.pe',
  nombres: 'Ana María',
  apellidos: 'Torres Rojas',
  rol: 'Lector',
  institucion: 'Sin institución',
);

/// Monta la pantalla con tamaño de celular y espera a que cargue.
/// Con usuario: null se prueba la pantalla SIN sesión iniciada.
Future<FakeApiService> cargarPerfil(
  WidgetTester tester, {
  UsuarioSesion? usuario = usuarioPrueba,
  FakeApiService? api,
}) async {
  tester.view.physicalSize = const Size(1080, 3600); // 360 x 1200 lógicos
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  Sesion.cerrar();
  if (usuario != null) Sesion.iniciar(usuario);
  addTearDown(Sesion.cerrar);

  final servicio = api ?? FakeApiService();
  await tester.pumpWidget(MaterialApp(home: PerfilScreen(api: servicio)));
  await tester.pumpAndSettle();
  return servicio;
}

/// Busca el TextField interno que muestra el texto indicado.
Finder campoConTexto(String texto) => find.byWidgetPredicate(
      (w) => w is TextField && w.controller?.text == texto,
    );

void main() {
  group('PerfilScreen', () {
    testWidgets('CP-01: muestra los elementos principales de la pantalla',
        (tester) async {
      await cargarPerfil(tester);

      expect(find.text('BiblioGest'), findsOneWidget);
      expect(find.byType(CircleAvatar), findsOneWidget);
      expect(find.text('Cambiar foto de usuario'), findsOneWidget);
      expect(find.text('Cambiar contraseña'), findsOneWidget);
      expect(find.text('Guardar cambios'), findsOneWidget);
    });

    testWidgets('CP-02: nombres y apellidos son solo lectura',
        (tester) async {
      await cargarPerfil(tester);

      final nombres = tester.widget<TextField>(campoConTexto('Ana María'));
      final apellidos =
          tester.widget<TextField>(campoConTexto('Torres Rojas'));

      expect(nombres.readOnly, isTrue);
      expect(apellidos.readOnly, isTrue);
    });

    testWidgets('CP-03: la lista de instituciones muestra las 6 opciones',
        (tester) async {
      await cargarPerfil(tester);

      await tester.tap(find.byType(DropdownButtonFormField<Institucion>));
      await tester.pumpAndSettle();

      expect(find.text('Biblioteca municipal'), findsOneWidget);
      expect(find.text('Biblioteca escolar'), findsOneWidget);
      expect(find.text('Biblioteca universitaria'), findsOneWidget);
      expect(find.text('Centro comunitario'), findsOneWidget);
      expect(find.text('Biblioteca parroquial'), findsOneWidget);
      expect(find.text('Otro'), findsOneWidget);
    });

    testWidgets('CP-04: al elegir una institución queda seleccionada',
        (tester) async {
      await cargarPerfil(tester);

      await tester.tap(find.byType(DropdownButtonFormField<Institucion>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Centro comunitario').last);
      await tester.pumpAndSettle();

      // Con el menú cerrado, solo queda el valor dentro del campo.
      expect(find.text('Centro comunitario'), findsOneWidget);
      expect(find.text('Biblioteca municipal'), findsNothing);
    });

    testWidgets('CP-05: la contraseña inicia oculta y el ojito la alterna',
        (tester) async {
      await cargarPerfil(tester);

      final textField = find.descendant(
        of: find.byType(PasswordField),
        matching: find.byType(TextField),
      );

      // Estado inicial: oculta
      expect(tester.widget<TextField>(textField).obscureText, isTrue);

      // Mostrar
      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();
      expect(tester.widget<TextField>(textField).obscureText, isFalse);

      // Ocultar de nuevo
      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();
      expect(tester.widget<TextField>(textField).obscureText, isTrue);
    });

    testWidgets('CP-06: guardar sin institución muestra un aviso',
        (tester) async {
      final api = await cargarPerfil(tester);

      await tester.tap(find.text('Guardar cambios'));
      await tester.pump();

      expect(
        find.text('Selecciona tu institución o espacio comunitario'),
        findsOneWidget,
      );
      expect(find.text('Cambios guardados'), findsNothing);
      expect(api.ultimaInstitucionGuardada, isNull); // no se envió nada
    });

    testWidgets('CP-07: guardar con institución confirma los cambios',
        (tester) async {
      final api = await cargarPerfil(tester);

      await tester.tap(find.byType(DropdownButtonFormField<Institucion>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Biblioteca escolar').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar cambios'));
      await tester.pump(); // inicia el guardado
      await tester.pump(); // termina y muestra el mensaje

      expect(find.text('Cambios guardados'), findsOneWidget);
      expect(api.ultimaInstitucionGuardada, 2); // id de "Biblioteca escolar"
    });
  });

  group('PerfilScreen - sesión', () {
    testWidgets('CP-08: sin sesión no hay datos y no se puede guardar',
        (tester) async {
      await cargarPerfil(tester, usuario: null);

      expect(find.text('Inicia sesión para ver los datos de tu perfil.'),
          findsOneWidget);
      expect(find.text('Ana María'), findsNothing);

      final guardar = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Guardar cambios'),
      );
      expect(guardar.onPressed, isNull); // botón desactivado
    });

    testWidgets('CP-09: con sesión muestra los datos del usuario',
        (tester) async {
      await cargarPerfil(
        tester,
        usuario: const UsuarioSesion(
          id: 'u1',
          correo: 'ana@bibliogest.edu.pe',
          nombres: 'Ana María',
          apellidos: 'Torres Rojas',
          institucion: 'Centro comunitario',
        ),
      );

      expect(campoConTexto('Ana María'), findsOneWidget);
      expect(campoConTexto('Torres Rojas'), findsOneWidget);
      expect(find.text('Centro comunitario'), findsOneWidget); // preseleccionada
      expect(find.text('Cerrar sesión'), findsOneWidget);
    });
  });

  group('PerfilScreen - sin conexión', () {
    testWidgets(
        'CP-11: si la API no responde, muestra los datos de la sesión y no deja guardar',
        (tester) async {
      await cargarPerfil(
        tester,
        api: ApiCaida(),
        usuario: const UsuarioSesion(
          id: 'u1',
          correo: 'ana@bibliogest.edu.pe',
          nombres: 'Ana María',
          apellidos: 'Torres Rojas',
          institucion: 'Centro comunitario',
        ),
      );

      // Los datos de la sesión se ven igual
      expect(campoConTexto('Ana María'), findsOneWidget);
      expect(find.text('Centro comunitario'), findsOneWidget);

      // Aviso visible y botón de guardar desactivado
      expect(
        find.text(
            'Sin conexión con el servidor: por ahora no se pueden guardar cambios.'),
        findsOneWidget,
      );
      final guardar = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Guardar cambios'),
      );
      expect(guardar.onPressed, isNull);
    });
  });

  group('Widget reutilizable', () {
    testWidgets('CP-10: PrimaryButton muestra su texto y ejecuta onPressed',
        (tester) async {
      var veces = 0;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PrimaryButton(text: 'Aceptar', onPressed: () => veces++),
        ),
      ));

      expect(find.text('Aceptar'), findsOneWidget);
      await tester.tap(find.text('Aceptar'));
      expect(veces, 1);
    });
  });
}