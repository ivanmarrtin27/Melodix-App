import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/motion/pressable_scale.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/auth_keys.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: ContentEntrance(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perfil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tu cuenta de Melodix.',
                  style: TextStyle(color: MelodixColors.muted, fontSize: 16),
                ),
                const SizedBox(height: 24),
                Text(
                  session?.email ?? 'Sin sesión',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sesión de prueba local. Todavía no hay Supabase.',
                  style: TextStyle(color: MelodixColors.muted, fontSize: 13),
                ),
                const Spacer(),
                PressableScale(
                  child: FilledButton(
                    key: AuthKeys.logout,
                    onPressed: () {
                      ref.read(authControllerProvider.notifier).logout();
                    },
                    child: const Text('Cerrar sesión'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
