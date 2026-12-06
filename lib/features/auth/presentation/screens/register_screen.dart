import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/validation/form_validators.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/app_text_field.dart';
import 'package:sport_xp/features/auth/presentation/widgets/auth_feedback_banner.dart';

/// Écran d'inscription d'un nouvel athlète SportXP.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isSubmitting = false;
  bool _hasAttemptedSubmit = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _hasAttemptedSubmit = true;
      _failure = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmitting = true);

    final result = await ref.read(authStateProvider.notifier).register(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    if (result case FailureResult<AuthSession>(:final failure)) {
      setState(() => _failure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Inscription',
      scrollable: true,
      body: Form(
        key: _formKey,
        autovalidateMode: _hasAttemptedSubmit
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Créez votre profil SportXP',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Quelques informations pour personnaliser votre espace et démarrer votre progression.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_failure != null) ...<Widget>[
              AuthFeedbackBanner.fromFailure(_failure!),
              const SizedBox(height: AppSpacing.lg),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    controller: _firstNameController,
                    label: 'Prénom',
                    hintText: 'Alex',
                    prefixIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    enabled: !_isSubmitting,
                    validator: (value) => FormValidators.name(
                      value,
                      fieldLabel: 'Le prénom',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    controller: _lastNameController,
                    label: 'Nom',
                    hintText: 'Martin',
                    textInputAction: TextInputAction.next,
                    enabled: !_isSubmitting,
                    validator: (value) => FormValidators.name(
                      value,
                      fieldLabel: 'Le nom',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _emailController,
              label: 'Adresse email',
              hintText: 'alex.martin@sportxp.app',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              validator: FormValidators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _passwordController,
              label: 'Mot de passe',
              hintText: '8 caractères minimum',
              helperText: 'Au moins 8 caractères, 1 lettre et 1 chiffre.',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              validator: FormValidators.newPassword,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _confirmPasswordController,
              label: 'Confirmer le mot de passe',
              hintText: 'Répétez le mot de passe',
              prefixIcon: Icons.lock_reset_rounded,
              obscureText: true,
              textInputAction: TextInputAction.done,
              enabled: !_isSubmitting,
              validator: (value) => FormValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Créer mon compte',
              isFullWidth: true,
              size: AppButtonSize.large,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Déjà un compte ?',
                  style: theme.textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => context.pushReplacementNamed(
                            AppRoutes.loginName,
                          ),
                  child: const Text('Se connecter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
