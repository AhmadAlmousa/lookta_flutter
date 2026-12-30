import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/domain/result.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/auth_controller.dart';

/// Where the recovery journey currently stands.
enum _RecoveryStage { restoring, form, invalidLink, success }

/// Completes a password recovery started from an emailed link.
class SetPasswordPage extends ConsumerStatefulWidget {
  /// Creates the recovery completion screen.
  const SetPasswordPage({super.key});

  @override
  ConsumerState<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends ConsumerState<SetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  _RecoveryStage _stage = _RecoveryStage.restoring;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // The recovery link restores a session through the deep-link handler, so
    // the form waits for it rather than assuming it is already present.
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    final repository = ref.read(authRepositoryProvider);
    if (repository.hasRecoverySession) {
      _setStage(_RecoveryStage.form);
      return;
    }
    // A cold start restores the session shortly after the first frame, so the
    // link is only declared dead once that window has passed.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) {
      return;
    }
    _setStage(
      repository.hasRecoverySession
          ? _RecoveryStage.form
          : _RecoveryStage.invalidLink,
    );
  }

  void _setStage(_RecoveryStage stage) {
    if (mounted) {
      setState(() => _stage = stage);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(_passwordController.text);
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);
    switch (result) {
      case Success<void>():
        _setStage(_RecoveryStage.success);
      case Failure<void>(:final failure):
        setState(() => _errorMessage = _message(failure));
    }
  }

  String _message(AppFailure failure) => switch (failure.code) {
    AppFailureCode.validation => context.l10n.authErrorValidation,
    AppFailureCode.network ||
    AppFailureCode.unavailable => context.l10n.authErrorNetwork,
    _ => context.l10n.authErrorUnknown,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 560,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 60),
          child: switch (_stage) {
            _RecoveryStage.restoring => const _Restoring(),
            _RecoveryStage.invalidLink => _InvalidLink(
              onRequestNew: () => context.go('/forgot-password'),
            ),
            _RecoveryStage.success => _Success(
              onContinue: () => context.go('/'),
            ),
            _RecoveryStage.form => _PasswordForm(
              formKey: _formKey,
              passwordController: _passwordController,
              confirmController: _confirmController,
              errorMessage: _errorMessage,
              isBusy: _isBusy,
              onSubmit: _submit,
            ),
          },
        ),
      ),
    );
  }
}

class _Restoring extends StatelessWidget {
  const _Restoring();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('set-password-restoring'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LooktaWordmark(name: context.l10n.appName),
        ),
        const SizedBox(height: 34),
        Text(
          context.l10n.setPasswordRestoring,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

class _InvalidLink extends StatelessWidget {
  const _InvalidLink({required this.onRequestNew});

  final VoidCallback onRequestNew;

  @override
  Widget build(BuildContext context) {
    return LooktaEmptyState(
      key: const ValueKey('set-password-invalid'),
      icon: Icons.link_off_rounded,
      title: context.l10n.setPasswordInvalidTitle,
      body: context.l10n.setPasswordInvalidBody,
      actionLabel: context.l10n.setPasswordRequestNew,
      onAction: onRequestNew,
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return LooktaEmptyState(
      key: const ValueKey('set-password-success'),
      icon: Icons.lock_reset_rounded,
      title: context.l10n.setPasswordSuccessTitle,
      body: context.l10n.setPasswordSuccessBody,
      actionLabel: context.l10n.continueAction,
      onAction: onContinue,
    );
  }
}

class _PasswordForm extends StatelessWidget {
  const _PasswordForm({
    required this.formKey,
    required this.passwordController,
    required this.confirmController,
    required this.errorMessage,
    required this.isBusy,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final String? errorMessage;
  final bool isBusy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: formKey,
      child: Column(
        key: const ValueKey('set-password-form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LooktaWordmark(name: context.l10n.appName),
          ),
          const SizedBox(height: 34),
          Text(
            l10n.setPasswordTitle,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 26),
          TextFormField(
            key: const ValueKey('set-password-new-field'),
            controller: passwordController,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: l10n.setPasswordNew,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
            ),
            validator: (value) =>
                (value?.length ?? 0) < 6 ? l10n.passwordTooShort : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('set-password-confirm-field'),
            controller: confirmController,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: l10n.setPasswordConfirm,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
            ),
            validator: (value) => value == passwordController.text
                ? null
                : l10n.setPasswordMismatch,
          ),
          const SizedBox(height: 16),
          if (errorMessage case final message?) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.error.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.all(Corner.control),
              ),
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton(
            key: const ValueKey('set-password-submit'),
            onPressed: isBusy ? null : onSubmit,
            child: isBusy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.setPasswordAction),
          ),
        ],
      ),
    );
  }
}
