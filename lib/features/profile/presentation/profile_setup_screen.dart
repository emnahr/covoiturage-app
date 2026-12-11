import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/domain/auth_session.dart';
import '../../auth/presentation/auth_action_controller.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/user_profile.dart';
import 'profile_providers.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentUserProfileProvider);
    final session = ref.watch(authSessionProvider).asData?.value;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: _buildContent(context, profileState, session),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AsyncValue<UserProfile?> profileState,
    AuthSession? session,
  ) {
    if (profileState.isLoading) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSpacing.md),
          Text('Vérification de votre profil…'),
        ],
      );
    }

    if (profileState.hasError) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Impossible de charger votre profil.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(_formatError(profileState.error!), textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Réessayer',
            expand: true,
            onPressed: () => ref.invalidate(currentUserProfileProvider),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(onPressed: _signOut, child: const Text('Se déconnecter')),
        ],
      );
    }

    if (profileState.asData?.value != null) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSpacing.md),
          Text('Profil enregistré. Ouverture de votre espace…'),
        ],
      );
    }

    if (session == null) {
      return const Text('Une session authentifiée est nécessaire.');
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Complétez votre profil',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Votre compte est connecté, mais aucun profil correspondant '
            'à son identifiant Supabase n’a été trouvé.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            session.user.email ?? '',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: _nameController,
            label: 'Nom complet',
            hintText: 'Votre nom',
            textInputAction: TextInputAction.done,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Saisissez votre nom complet.'
                : null,
          ),
          if (_errorMessage case final message?) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.destructive),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Enregistrer mon profil',
            expand: true,
            isLoading: _isSaving,
            onPressed: _isSaving ? null : () => _saveProfile(session),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: _isSaving ? null : _signOut,
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile(AuthSession session) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .completeMyProfile(session: session, name: _nameController.text);
      ref.invalidate(currentUserProfileProvider);
      if (mounted) context.go('/');
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _signOut() async {
    final signedOut = await ref
        .read(authActionControllerProvider.notifier)
        .signOut();
    if (mounted && signedOut) context.go('/auth');
  }

  static String _formatError(Object error) => error is AppException
      ? error.message
      : 'Vérifiez que la migration du profil a été appliquée, puis réessayez.';
}
