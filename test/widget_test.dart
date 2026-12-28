import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/app.dart';
import 'package:melodix/features/auth/auth_keys.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MelodixApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Unauthenticated users land on the login screen', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Inicia sesión para continuar'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });

  testWidgets('Google sign-in button is visual only on login and register', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Iniciar sesión con Google'), findsOneWidget);
    await tester.tap(find.byKey(AuthKeys.loginGoogle));
    await tester.pumpAndSettle();

    expect(
      find.text('El inicio con Google aún no está disponible'),
      findsOneWidget,
    );
    expect(find.text('Inicia sesión para continuar'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(AuthKeys.loginGoRegister));
    await tester.tap(find.byKey(AuthKeys.loginGoRegister));
    await tester.pumpAndSettle();

    expect(find.text('Continuar con Google'), findsOneWidget);
    await tester.ensureVisible(find.byKey(AuthKeys.registerGoogle));
    await tester.tap(find.byKey(AuthKeys.registerGoogle));
    await tester.pumpAndSettle();

    expect(
      find.text('El inicio con Google aún no está disponible'),
      findsOneWidget,
    );
    expect(find.text('Crea tu cuenta'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });

  testWidgets('Login shows errors when fields are empty', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pump();

    expect(find.text('Introduce un usuario o correo'), findsOneWidget);
    expect(find.text('Introduce una contraseña'), findsOneWidget);
  });

  testWidgets('Register validates password length and confirmation', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.ensureVisible(find.byKey(AuthKeys.loginGoRegister));
    await tester.tap(find.byKey(AuthKeys.loginGoRegister));
    await tester.pumpAndSettle();

    expect(find.text('Crea tu cuenta'), findsOneWidget);

    await tester.enterText(
      find.byKey(AuthKeys.registerEmail),
      'alumno@melodix.test',
    );
    await tester.enterText(find.byKey(AuthKeys.registerPassword), 'corta');
    await tester.enterText(find.byKey(AuthKeys.registerConfirm), 'otra');
    await tester.tap(find.byKey(AuthKeys.registerSubmit));
    await tester.pump();

    expect(
      find.text('La contraseña debe tener al menos 8 caracteres'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(AuthKeys.registerPassword), 'clave123');
    await tester.enterText(find.byKey(AuthKeys.registerConfirm), 'distinta1');
    await tester.tap(find.byKey(AuthKeys.registerSubmit));
    await tester.pump();

    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
  });

  testWidgets('Register then browse tabs and log out from Perfil', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.ensureVisible(find.byKey(AuthKeys.loginGoRegister));
    await tester.tap(find.byKey(AuthKeys.loginGoRegister));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(AuthKeys.registerEmail),
      'alumno@melodix.test',
    );
    await tester.enterText(find.byKey(AuthKeys.registerPassword), 'clave123');
    await tester.enterText(find.byKey(AuthKeys.registerConfirm), 'clave123');
    await tester.tap(find.byKey(AuthKeys.registerSubmit));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(
      find.text('Tu música, en un vistazo. El contenido llegará más adelante.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Encuentra temas cuando conectemos la búsqueda oficial.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Biblioteca').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Tus listas y favoritos aparecerán aquí.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('Tu cuenta de Melodix.'), findsOneWidget);
    expect(find.text('alumno@melodix.test'), findsOneWidget);

    await tester.tap(find.byKey(AuthKeys.logout));
    await tester.pumpAndSettle();
    expect(find.text('Inicia sesión para continuar'), findsOneWidget);
  });

  testWidgets('Login succeeds after a mock register', (tester) async {
    await _pumpApp(tester);
    await tester.ensureVisible(find.byKey(AuthKeys.loginGoRegister));
    await tester.tap(find.byKey(AuthKeys.loginGoRegister));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(AuthKeys.registerEmail),
      'oyente@melodix.test',
    );
    await tester.enterText(find.byKey(AuthKeys.registerPassword), 'clave123');
    await tester.enterText(find.byKey(AuthKeys.registerConfirm), 'clave123');
    await tester.tap(find.byKey(AuthKeys.registerSubmit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AuthKeys.logout));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(AuthKeys.loginEmail),
      'oyente@melodix.test',
    );
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'clave123');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(
      find.text('Tu música, en un vistazo. El contenido llegará más adelante.'),
      findsOneWidget,
    );
  });

  testWidgets('Login rejects unknown mock credentials', (tester) async {
    await _pumpApp(tester);

    await tester.enterText(
      find.byKey(AuthKeys.loginEmail),
      'nadie@melodix.test',
    );
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'clave123');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pump();

    expect(find.text('Correo o contraseña incorrectos'), findsOneWidget);
  });

  testWidgets('Demo login with admin/admin enters the shell', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Usuario o correo'), findsOneWidget);

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'Admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'admin');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(
      find.text('Tu música, en un vistazo. El contenido llegará más adelante.'),
      findsOneWidget,
    );
  });

  testWidgets('Demo login rejects a wrong password', (tester) async {
    await _pumpApp(tester);

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'otra');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pump();

    expect(find.text('Correo o contraseña incorrectos'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });
}
