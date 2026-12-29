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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _formError;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final error = ref
        .read(authControllerProvider.notifier)
        .register(
          email: _emailController.text,
          password: _passwordController.text,
          confirmPassword: _confirmController.text,
        );
    if (error != null) {
      setState(() => _formError = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Crea tu cuenta',
      child: Form(
        key: _formKey,
        child: StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          children: [
            TextFormField(
              key: AuthKeys.registerEmail,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
              ),
              validator: AuthValidators.email,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: AuthKeys.registerPassword,
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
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
              validator: AuthValidators.registerPassword,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: AuthKeys.registerConfirm,
              controller: _confirmController,
              obscureText: _obscureConfirm,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Confirmar contraseña',
                suffixIcon: IconButton(
                  tooltip: _obscureConfirm
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  onPressed: () {
                    setState(() => _obscureConfirm = !_obscureConfirm);
                  },
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) => AuthValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            AnimatedFormError(message: _formError),
            const SizedBox(height: 20),
            PressableScale(
              child: FilledButton(
                key: AuthKeys.registerSubmit,
                onPressed: _submit,
                child: const Text('Registrarme'),
              ),
            ),
            const AuthOrDivider(),
            GoogleSignInButton(
              key: AuthKeys.registerGoogle,
              label: 'Continuar con Google',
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
              key: AuthKeys.registerGoLogin,
              onPressed: () => context.go('/login'),
              child: const Text('¿Ya tienes cuenta? Inicia sesión'),
            ),
            const SizedBox(height: 16),
            const Text(
              'El registro es local y de prueba. No se envía a ningún servidor.',
              textAlign: TextAlign.center,
              style: TextStyle(color: MelodixColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
