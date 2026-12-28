import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/router/app_router.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

class MelodixApp extends ConsumerWidget {
  const MelodixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Melodix',
      debugShowCheckedModeBanner: false,
      theme: buildMelodixTheme(),
      routerConfig: router,
    );
  }
}
