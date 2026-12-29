import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/app.dart';
import 'package:melodix/core/theme/melodix_logo.dart';
import 'package:melodix/features/auth/auth_keys.dart';
import 'package:melodix/features/search/search_keys.dart';
import 'package:melodix/features/search/search_result.dart';
import 'package:melodix/features/search/search_screen.dart';
import 'package:melodix/features/search/youtube_search_client.dart';
import 'package:melodix/features/splash/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Doble de búsqueda: los tests no llaman a la Edge Function ni a YouTube.
class FakeYoutubeSearchClient implements YoutubeSearchClient {
  FakeYoutubeSearchClient({
    this.results = const [
      SearchResult(
        videoId: 'demoVideo1',
        title: 'Resultado de prueba',
        channelTitle: 'Canal de prueba',
      ),
    ],
    this.errorMessage,
  });

  final List<SearchResult> results;
  final String? errorMessage;

  @override
  Future<List<SearchResult>> search(String query, {int maxResults = 15}) async {
    if (errorMessage != null) {
      throw YoutubeSearchException(errorMessage!);
    }
    return results;
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  YoutubeSearchClient? searchClient,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        youtubeSearchClientProvider.overrideWithValue(
          searchClient ?? FakeYoutubeSearchClient(),
        ),
      ],
      child: const MelodixApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _settleSearch(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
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

  testWidgets('Google button on login opens the mock admin shell', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Iniciar sesión con Google'), findsOneWidget);
    expect(
      find.text('En desarrollo, Google entra como admin.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(AuthKeys.loginGoogle));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(
      find.text('Tu música, en un vistazo. El contenido llegará más adelante.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('admin'), findsWidgets);
  });

  testWidgets('Google button on register opens the mock admin shell', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.ensureVisible(find.byKey(AuthKeys.loginGoRegister));
    await tester.tap(find.byKey(AuthKeys.loginGoRegister));
    await tester.pumpAndSettle();

    expect(find.text('Continuar con Google'), findsOneWidget);
    await tester.ensureVisible(find.byKey(AuthKeys.registerGoogle));
    await tester.tap(find.byKey(AuthKeys.registerGoogle));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(
      find.text('Tu música, en un vistazo. El contenido llegará más adelante.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('admin'), findsWidgets);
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

  testWidgets('Search tab shows field, categories and mocked results', (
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
    expect(find.text('Jazz'), findsOneWidget);
    expect(find.byKey(SearchKeys.category('Pop')), findsOneWidget);
    expect(find.byKey(SearchKeys.category('Jazz')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Buscar'), findsNothing);
    expect(find.byKey(const Key('search-submit')), findsNothing);
    expect(find.byKey(SearchKeys.clear), findsNothing);
    expect(find.byTooltip('Borrar búsqueda'), findsNothing);

    await tester.tap(find.byKey(SearchKeys.field));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text(kSearchEmptyValidation), findsOneWidget);
    expect(find.byKey(SearchKeys.results), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);

    await tester.enterText(find.byKey(SearchKeys.field), 'Bohemian Rhapsody');
    await tester.pump();
    expect(find.byKey(SearchKeys.clear), findsOneWidget);
    expect(find.byTooltip('Borrar búsqueda'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _settleSearch(tester);

    expect(find.byKey(SearchKeys.results), findsOneWidget);
    expect(find.text('Resultado de prueba'), findsOneWidget);
    expect(find.text('Canal de prueba'), findsOneWidget);
    expect(find.byKey(SearchKeys.result('demoVideo1')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(SearchKeys.resultCover('demoVideo1'))),
      const Size(56, 56),
    );
    expect(find.text('Bohemian Rhapsody'), findsOneWidget);
    expect(find.text(kSearchEmptyValidation), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsNothing);
    expect(find.text(kSearchCategoriesTitle), findsNothing);
    expect(find.text('Pop'), findsNothing);

    await tester.tap(find.byKey(SearchKeys.clear));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byKey(SearchKeys.field)).controller?.text,
      isEmpty,
    );
    expect(find.byKey(SearchKeys.clear), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);
    expect(find.text(kSearchCategoriesTitle), findsOneWidget);
    expect(find.text('Pop'), findsOneWidget);
    expect(find.byKey(SearchKeys.results), findsNothing);

    await tester.tap(find.byKey(SearchKeys.category('Rock')));
    await _settleSearch(tester);

    expect(
      tester.widget<TextField>(find.byKey(SearchKeys.field)).controller?.text,
      'Rock',
    );
    expect(find.byKey(SearchKeys.results), findsOneWidget);
    expect(find.text('Resultado de prueba'), findsOneWidget);
    expect(find.byKey(SearchKeys.categories), findsNothing);
    expect(find.text('Pop'), findsNothing);
    expect(find.byKey(SearchKeys.clear), findsOneWidget);

    await tester.tap(find.byKey(SearchKeys.clear));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byKey(SearchKeys.field)).controller?.text,
      isEmpty,
    );
    expect(find.byKey(SearchKeys.clear), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);
    expect(find.byKey(SearchKeys.category('Rock')), findsOneWidget);
    expect(find.byKey(SearchKeys.results), findsNothing);
  });

  testWidgets('Search clear button hides when empty and restores categories', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'admin');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    expect(find.byKey(SearchKeys.clear), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);

    await tester.enterText(find.byKey(SearchKeys.field), 'Daft Punk');
    await tester.pump();
    expect(find.byKey(SearchKeys.clear), findsOneWidget);
    expect(find.byTooltip('Borrar búsqueda'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _settleSearch(tester);
    expect(find.byKey(SearchKeys.categories), findsNothing);
    expect(find.byKey(SearchKeys.results), findsOneWidget);
    expect(find.text('Resultado de prueba'), findsOneWidget);

    await tester.tap(find.byKey(SearchKeys.clear));
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byKey(SearchKeys.field)).controller?.text,
      isEmpty,
    );
    expect(find.byKey(SearchKeys.clear), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsOneWidget);
    expect(find.text(kSearchCategoriesTitle), findsOneWidget);
    expect(find.text('Pop'), findsOneWidget);
    expect(find.byKey(SearchKeys.results), findsNothing);
    expect(find.text(kSearchEmptyValidation), findsNothing);
  });

  testWidgets('Search shows the Spanish server error without fake results', (
    tester,
  ) async {
    const serverMessage =
        'Búsqueda no configurada en el servidor (YOUTUBE_API_KEY inválida o API no habilitada).';
    await _pumpApp(
      tester,
      searchClient: FakeYoutubeSearchClient(errorMessage: serverMessage),
    );

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'admin');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(SearchKeys.field), 'Queen');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _settleSearch(tester);

    expect(find.byKey(SearchKeys.error), findsOneWidget);
    expect(find.text(serverMessage), findsOneWidget);
    expect(find.byKey(SearchKeys.results), findsNothing);
    expect(find.text('Resultado de prueba'), findsNothing);
    expect(find.byKey(SearchKeys.categories), findsNothing);
  });

  testWidgets('Search shows empty copy when the server returns no videos', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      searchClient: FakeYoutubeSearchClient(results: const []),
    );

    await tester.enterText(find.byKey(AuthKeys.loginEmail), 'admin');
    await tester.enterText(find.byKey(AuthKeys.loginPassword), 'admin');
    await tester.tap(find.byKey(AuthKeys.loginSubmit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(SearchKeys.field), 'zzzz-no-hits');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _settleSearch(tester);

    expect(find.byKey(SearchKeys.emptyResults), findsOneWidget);
    expect(find.text(kSearchEmptyResultsCopy), findsOneWidget);
    expect(find.byKey(SearchKeys.results), findsNothing);
  });

  test('Edge Function errors keep the Spanish server message', () {
    const error = FunctionsHttpException(
      status: 503,
      details: {
        'error': 'misconfigured',
        'message': 'Búsqueda no configurada en el servidor (YOUTUBE_API_KEY inválida o API no habilitada).',
      },
    );

    expect(
      spanishMessageFromFunctionError(error),
      'Búsqueda no configurada en el servidor (YOUTUBE_API_KEY inválida o API no habilitada).',
    );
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
