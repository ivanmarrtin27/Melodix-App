import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/app.dart';
import 'package:melodix/core/theme/melodix_logo.dart';
import 'package:melodix/features/auth/auth_keys.dart';
import 'package:melodix/features/search/search_keys.dart';
import 'package:melodix/features/search/search_screen.dart';
import 'package:melodix/features/splash/splash_screen.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MelodixApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash shows only the Melodix logo', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MelodixApp()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(MelodixLogo), findsWidgets);
    expect(find.text('Melodix'), findsNothing);
  });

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
    expect(find.byKey(SearchKeys.field), findsOneWidget);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);
    expect(find.text(kSearchCategoriesTitle), findsOneWidget);

    await tester.tap(find.text('Biblioteca').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Tus listas y favoritos aparecerán aquí.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('Tu cuenta de Melodix.'), findsOneWidget);
    expect(find.text('alumno@melodix.test'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(AuthKeys.avatar),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );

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

  testWidgets('Search tab shows field, categories and next-step state', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'admin');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    expect(find.byKey(SearchKeys.field), findsOneWidget);
    expect(find.text('Temas, artistas…'), findsOneWidget);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);
    expect(find.text(kSearchCategoriesTitle), findsOneWidget);
    expect(find.text('Pop'), findsOneWidget);
    expect(find.text('Rock'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Buscar'), findsNothing);
    expect(find.byKey(const Key('search-submit')), findsNothing);

    await tester.tap(find.byKey(SearchKeys.field));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text(kSearchEmptyValidation), findsOneWidget);
    expect(find.text(kSearchNextStepCopy), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);

    await tester.enterText(find.byKey(SearchKeys.field), 'Bohemian Rhapsody');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(find.text(kSearchNextStepCopy), findsOneWidget);
    expect(find.text('Bohemian Rhapsody'), findsOneWidget);
    expect(find.text(kSearchEmptyValidation), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);

    await tester.tap(find.byKey(SearchKeys.category('Rock')));
    await tester.pump();

    expect(find.text('Rock'), findsWidgets);
    expect(
      tester.widget<TextField>(find.byKey(SearchKeys.field)).controller?.text,
      'Rock',
    );
    expect(find.text(kSearchNextStepCopy), findsOneWidget);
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

  testWidgets('Profile shows admin initial, local name, photo notice, logout', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'admin');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();

    expect(find.byKey(AuthKeys.avatar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AuthKeys.avatar),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );
    expect(find.text('admin'), findsWidgets);
    expect(
      find.text('Sesión de prueba local. Todavía no hay Supabase.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(AuthKeys.displayName));
    await tester.enterText(find.byKey(AuthKeys.displayName), 'Iván');
    await tester.ensureVisible(find.byKey(AuthKeys.saveDisplayName));
    await tester.tap(find.byKey(AuthKeys.saveDisplayName));
    await tester.pumpAndSettle();
    expect(find.text('Iván'), findsWidgets);

    await tester.ensureVisible(find.byKey(AuthKeys.changePhoto));
    await tester.tap(find.byKey(AuthKeys.changePhoto));
    await tester.pumpAndSettle();
    expect(
      find.text('La foto de perfil llegará con la cuenta real.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AuthKeys.logout));
    await tester.pumpAndSettle();
    expect(find.text('Inicia sesión para continuar'), findsOneWidget);
  });
}
