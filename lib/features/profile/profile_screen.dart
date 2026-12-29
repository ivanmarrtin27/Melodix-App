import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/motion/pressable_scale.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/auth_keys.dart';
import 'package:melodix/features/auth/auth_session.dart';
import 'package:melodix/features/shell/screen_header.dart';

const String kProfilePhotoDeferredMessage =
    'La foto de perfil llegará con la cuenta real.';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  String? _nameError;
  bool _didLoadName = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadName) {
      return;
    }
    _didLoadName = true;
    final session = ref.read(authControllerProvider);
    _nameController.text = session?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _loadNameField(AuthSession? session) {
    setState(() {
      _nameController.text = session?.displayName ?? '';
      _nameError = null;
    });
  }

  void _saveName() {
    final error = ref
        .read(authControllerProvider.notifier)
        .updateDisplayName(_nameController.text);
    setState(() => _nameError = error);
  }

  void _onChangePhoto() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(kProfilePhotoDeferredMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider);
    ref.listen<AuthSession?>(authControllerProvider, (previous, next) {
      if (previous?.email == next?.email) {
        return;
      }
      _loadNameField(next);
    });

    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: SafeArea(
        child: Padding(
          padding: TabScreenLayout.screenPadding,
          child: ContentEntrance(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ScreenHeader(
                          title: 'Perfil',
                          subtitle: 'Tu cuenta de Melodix.',
                        ),
                        const SizedBox(height: 28),
                        if (session != null) ...[
                          _ProfileHeader(session: session),
                          const SizedBox(height: 28),
                          const Text(
                            'Nombre visible',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: AuthKeys.displayName,
                            controller: _nameController,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _saveName(),
                            decoration: const InputDecoration(
                              hintText:
                                  'Opcional. Se guarda solo en esta sesión',
                            ),
                          ),
                          if (_nameError != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _nameError!,
                              style: const TextStyle(color: Color(0xFFFF8A80)),
                            ),
                          ],
                          const SizedBox(height: 12),
                          PressableScale(
                            child: FilledButton(
                              key: AuthKeys.saveDisplayName,
                              onPressed: _saveName,
                              child: const Text('Guardar nombre'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          PressableScale(
                            child: OutlinedButton.icon(
                              key: AuthKeys.changePhoto,
                              onPressed: _onChangePhoto,
                              icon: const Icon(Icons.photo_outlined),
                              label: const Text('Cambiar foto'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: MelodixColors.accent,
                                side: BorderSide(
                                  color: MelodixColors.accent.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ] else
                          const Text(
                            'Sin sesión',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final identifier = session.email;
    final showIdentifier = session.visibleName != identifier;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          key: AuthKeys.avatar,
          radius: 36,
          backgroundColor: MelodixColors.accentDeep,
          child: Text(
            session.avatarInitial,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.visibleName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (showIdentifier) ...[
                const SizedBox(height: 4),
                Text(
                  identifier,
                  style: const TextStyle(
                    color: MelodixColors.muted,
                    fontSize: 14,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Sesión de prueba local. Todavía no hay Supabase.',
                style: TextStyle(color: MelodixColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
