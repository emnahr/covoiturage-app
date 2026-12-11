import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_logo_mark.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/auth_session.dart';
import 'auth_action_controller.dart';
import 'auth_providers.dart';

enum _AuthMode { signIn, signUp, passwordReset }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(authSessionProvider);
    final actionState = ref.watch(authActionControllerProvider);
    final hasSupabaseConfiguration = ref
        .watch(appConfigProvider)
        .hasSupabaseConfiguration;
    final session = sessionState.asData?.value;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AppLogoMark(size: 48)),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      session == null ? _title : 'Votre compte',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      session == null
                          ? _subtitle
                          : 'Vous êtes connecté avec votre compte Wassalni.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.mutedForeground),
                    ),
                    if (sessionState.isLoading && session == null) ...[
                      const SizedBox(height: AppSpacing.md),
                      const Center(child: CircularProgressIndicator()),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Vérification de la session…',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.mutedForeground),
                      ),
                    ],
                    if (!hasSupabaseConfiguration) ...[
                      const SizedBox(height: AppSpacing.md),
                      _FeedbackBanner(
                        message: BackendConfigurationException().message,
                        isError: true,
                      ),
                    ] else if (sessionState.hasError) ...[
                      const SizedBox(height: AppSpacing.md),
                      _FeedbackBanner(
                        message: _exceptionMessage(sessionState.error!),
                        isError: true,
                      ),
                    ],
                    if (session != null)
                      _buildSignedInView(session, actionState)
                    else if (!sessionState.isLoading)
                      _buildForm(actionState),
                    if (session != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Retour',
                        variant: AppButtonVariant.text,
                        expand: true,
                        onPressed: () => context.go('/'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AuthActionState actionState) {
    final needsPassword = _mode != _AuthMode.passwordReset;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_mode == _AuthMode.signUp) ...[
                AppTextField(
                  controller: _nameController,
                  label: 'Nom complet',
                  hintText: 'Votre nom',
                  textInputAction: TextInputAction.next,
                  validator: _validateName,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppTextField(
                controller: _emailController,
                label: 'Adresse e-mail',
                hintText: 'vous@exemple.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: needsPassword
                    ? TextInputAction.next
                    : TextInputAction.done,
                validator: _validateEmail,
              ),
              if (needsPassword) ...[
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _passwordController,
                  label: 'Mot de passe',
                  hintText: 'Votre mot de passe',
                  obscureText: !_isPasswordVisible,
                  textInputAction: _mode == _AuthMode.signUp
                      ? TextInputAction.next
                      : TextInputAction.done,
                  suffixIcon: IconButton(
                    tooltip: _isPasswordVisible
                        ? 'Masquer le mot de passe'
                        : 'Afficher le mot de passe',
                    onPressed: () => setState(
                      () => _isPasswordVisible = !_isPasswordVisible,
                    ),
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Saisissez votre mot de passe.'
                      : null,
                ),
              ],
              if (_mode == _AuthMode.signUp) ...[
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _confirmationController,
                  label: 'Confirmer le mot de passe',
                  hintText: 'Répétez votre mot de passe',
                  obscureText: !_isPasswordVisible,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirmez votre mot de passe.';
                    }
                    if (value != _passwordController.text) {
                      return 'Les mots de passe ne correspondent pas.';
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
        if (actionState.message case final message?) ...[
          const SizedBox(height: AppSpacing.md),
          _FeedbackBanner(message: message, isError: actionState.isError),
        ],
        if (_mode == _AuthMode.signIn)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _changeMode(_AuthMode.passwordReset),
              child: const Text('Mot de passe oublié ?'),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: _submitLabel,
          expand: true,
          isLoading: actionState.isLoading,
          onPressed: actionState.isLoading ? null : _submit,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_mode != _AuthMode.passwordReset)
          TextButton(
            onPressed: actionState.isLoading
                ? null
                : () => _changeMode(
                    _mode == _AuthMode.signIn
                        ? _AuthMode.signUp
                        : _AuthMode.signIn,
                  ),
            child: Text(
              _mode == _AuthMode.signIn
                  ? 'Créer un compte'
                  : 'J’ai déjà un compte',
            ),
          )
        else
          TextButton(
            onPressed: actionState.isLoading
                ? null
                : () => _changeMode(_AuthMode.signIn),
            child: const Text('Retour à la connexion'),
          ),
      ],
    );
  }

  Widget _buildSignedInView(AuthSession session, AuthActionState actionState) {
    final identity =
        session.user.email ?? session.user.phone ?? session.user.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        SelectableText(identity, textAlign: TextAlign.center),
        if (actionState.message case final message?) ...[
          const SizedBox(height: AppSpacing.md),
          _FeedbackBanner(message: message, isError: actionState.isError),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Se déconnecter',
          variant: AppButtonVariant.ink,
          expand: true,
          isLoading: actionState.isLoading,
          onPressed: actionState.isLoading ? null : _signOut,
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(authActionControllerProvider.notifier);
    final email = _emailController.text.trim();
    switch (_mode) {
      case _AuthMode.signIn:
        final result = await controller.signIn(
          email: email,
          password: _passwordController.text,
        );
        if (mounted && result?.sessionEstablished == true) context.go('/');
      case _AuthMode.signUp:
        final result = await controller.signUp(
          email: email,
          password: _passwordController.text,
          name: _nameController.text.trim(),
        );
        if (mounted && result?.sessionEstablished == true) context.go('/');
      case _AuthMode.passwordReset:
        await controller.sendPasswordResetEmail(email);
    }
  }

  Future<void> _signOut() async {
    final signedOut = await ref
        .read(authActionControllerProvider.notifier)
        .signOut();
    if (mounted && signedOut) context.go('/');
  }

  void _changeMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _isPasswordVisible = false;
      _passwordController.clear();
      _confirmationController.clear();
    });
    ref.read(authActionControllerProvider.notifier).clearMessage();
  }

  String get _title => switch (_mode) {
    _AuthMode.signIn => 'Heureux de vous revoir',
    _AuthMode.signUp => 'Créer votre compte',
    _AuthMode.passwordReset => 'Réinitialiser le mot de passe',
  };

  String get _subtitle => switch (_mode) {
    _AuthMode.signIn => 'Connectez-vous pour retrouver votre espace.',
    _AuthMode.signUp =>
      'Inscrivez-vous avec votre nom et votre adresse e-mail.',
    _AuthMode.passwordReset =>
      'Saisissez votre e-mail pour recevoir un lien de réinitialisation.',
  };

  String get _submitLabel => switch (_mode) {
    _AuthMode.signIn => 'Se connecter',
    _AuthMode.signUp => 'Créer mon compte',
    _AuthMode.passwordReset => 'Envoyer le lien',
  };

  static String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Saisissez votre adresse e-mail.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Saisissez une adresse e-mail valide.';
    }
    return null;
  }

  static String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Saisissez votre nom complet.';
    }
    return null;
  }

  static String _exceptionMessage(Object error) => error is AppException
      ? error.message
      : 'Impossible de vérifier la session. Réessayez.';
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.destructive : AppColors.mintForeground;
    final background = isError
        ? AppColors.destructive.withValues(alpha: 0.1)
        : AppColors.mint;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            size: 20,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
