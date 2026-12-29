import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/motion/pressable_scale.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/auth_keys.dart';
import 'package:melodix/features/auth/auth_scaffold.dart';
import 'package:melodix/features/auth/auth_validators.dart';
import 'package:melodix/features/auth/google_sign_in_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _formError;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final error = ref
        .read(authControllerProvider.notifier)
        .login(
          identifier: _identifierController.text,
          password: _passwordController.text,
        );
    if (error != null) {
      setState(() => _formError = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Inicia sesión para continuar',
      child: Form(
        key: _formKey,
        child: StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          children: [
            TextFormField(
              key: AuthKeys.loginEmail,
              controller: _identifierController,
              keyboardType: TextInputType.text,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Usuario o correo'),
              validator: AuthValidators.loginIdentifier,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: AuthKeys.loginPassword,
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Contraseña',
                suffixIcon: IconButton(
                  tooltip: _obscurePassword
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: AuthValidators.loginPassword,
            ),
            AnimatedFormError(message: _formError),
            const SizedBox(height: 20),
            PressableScale(
              child: FilledButton(
                key: AuthKeys.loginSubmit,
                onPressed: _submit,
                child: const Text('Entrar'),
              ),
            ),
            const AuthOrDivider(),
            GoogleSignInButton(
              key: AuthKeys.loginGoogle,
              label: 'Iniciar sesión con Google',
              onPressed: () => signInWithGoogleDevShortcut(ref),
            ),
            const SizedBox(height: 8),
            const Text(
              kGoogleDevAdminNote,
              textAlign: TextAlign.center,
              style: TextStyle(color: MelodixColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextButton(
              key: AuthKeys.loginGoRegister,
              onPressed: () => context.go('/register'),
              child: const Text('¿No tienes cuenta? Regístrate'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sesión de prueba local. Todavía no hay backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: MelodixColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 4),
            const Text(
              'Acceso demo: admin / admin',
              textAlign: TextAlign.center,
              style: TextStyle(color: MelodixColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
