import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../application/auth_controller.dart';

/// Supported public account form.
enum AuthPageMode { signIn, register, forgotPassword }

/// Email/password authentication journey.
class AuthPage extends ConsumerStatefulWidget {
  /// Creates the selected authentication form.
  const AuthPage({required this.mode, this.returnTo, super.key});

  /// Form displayed to the user.
  final AuthPageMode mode;

  /// Validated internal destination restored after success.
  final String? returnTo;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _recoverySent = false;
  bool _confirmationRequired = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (next case AsyncData(:final value) when value != null && mounted) {
        context.go(widget.returnTo ?? '/');
      }
    });
    final authState = ref.watch(authControllerProvider);
    final isBusy = authState is AsyncLoading;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 560,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 60),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LooktaWordmark(name: context.l10n.appName),
                ),
                const SizedBox(height: 34),
                Text(
                  _title(context),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  _body(context),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 26),
                if (widget.mode == AuthPageMode.register) ...[
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    decoration: InputDecoration(
                      labelText: l10n.displayNameLabel,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l10n.displayNameRequired
                        : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  key: const ValueKey('auth-email-field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: widget.mode == AuthPageMode.forgotPassword
                      ? TextInputAction.done
                      : TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: l10n.emailLabel,
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return email.contains('@') ? null : l10n.emailInvalid;
                  },
                ),
                if (widget.mode != AuthPageMode.forgotPassword) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const ValueKey('auth-password-field'),
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: l10n.passwordLabel,
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                    ),
                    validator: (value) =>
                        (value?.length ?? 0) < 6 ? l10n.passwordTooShort : null,
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 58,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: switch (authState) {
                      AsyncError(:final error) => _StableMessage(
                        key: const ValueKey('auth-error'),
                        message: _errorMessage(context, error),
                        isError: true,
                      ),
                      _ when _confirmationRequired => _StableMessage(
                        key: const ValueKey('auth-confirmation-required'),
                        message: l10n.checkYourEmailBody,
                      ),
                      _ when _recoverySent => _StableMessage(
                        key: const ValueKey('auth-recovery-success'),
                        message: l10n.recoverySent,
                      ),
                      _ => const SizedBox(key: ValueKey('auth-message-empty')),
                    },
                  ),
                ),
                FilledButton(
                  key: const ValueKey('auth-submit-button'),
                  onPressed: isBusy ? null : _submit,
                  child: isBusy
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_primaryLabel(context)),
                ),
                const SizedBox(height: 10),
                if (widget.mode == AuthPageMode.signIn) ...[
                  TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text(l10n.forgotPasswordLink),
                  ),
                  TextButton(
                    onPressed: () => context.push('/register'),
                    child: Text(context.l10n.createAccount),
                  ),
                ] else
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(context.l10n.signIn),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _title(BuildContext context) => switch (widget.mode) {
    AuthPageMode.signIn => context.l10n.signIn,
    AuthPageMode.register => context.l10n.createAccount,
    AuthPageMode.forgotPassword => context.l10n.forgotPasswordTitle,
  };

  String _body(BuildContext context) => switch (widget.mode) {
    AuthPageMode.signIn => context.l10n.signInBody,
    AuthPageMode.register => context.l10n.registerBody,
    AuthPageMode.forgotPassword => context.l10n.forgotPasswordBody,
  };

  /// Maps a typed failure onto safe, localized copy.
  ///
  /// The backend's own wording is never shown: it is English-only and can name
  /// internals, and `AppFailure.toString()` would leak the failure code.
  String _errorMessage(BuildContext context, Object error) {
    final l10n = context.l10n;
    if (error is! AppFailure) {
      return l10n.authErrorUnknown;
    }
    return switch (error.code) {
      AppFailureCode.unauthorized => l10n.authErrorUnauthorized,
      AppFailureCode.validation ||
      AppFailureCode.conflict => l10n.authErrorValidation,
      AppFailureCode.network ||
      AppFailureCode.unavailable => l10n.authErrorNetwork,
      _ => l10n.authErrorUnknown,
    };
  }

  String _primaryLabel(BuildContext context) => switch (widget.mode) {
    AuthPageMode.signIn => context.l10n.signIn,
    AuthPageMode.register => context.l10n.createAccount,
    AuthPageMode.forgotPassword => context.l10n.forgotPasswordAction,
  };

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final email = _emailController.text.trim();
    if (widget.mode == AuthPageMode.forgotPassword) {
      await ref.read(authControllerProvider.notifier).sendPasswordReset(email);
      if (mounted) {
        setState(() => _recoverySent = true);
      }
      return;
    }
    if (widget.mode == AuthPageMode.register) {
      final outcome = await ref
          .read(authControllerProvider.notifier)
          .register(
            displayName: _nameController.text.trim(),
            email: email,
            password: _passwordController.text,
          );
      if (mounted) {
        setState(
          () => _confirmationRequired =
              outcome == RegistrationOutcome.confirmationRequired,
        );
      }
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .signIn(email: email, password: _passwordController.text);
  }
}

class _StableMessage extends StatelessWidget {
  const _StableMessage({
    required this.message,
    this.isError = false,
    super.key,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:
            (isError
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.tertiary)
                .withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Corner.control),
      ),
      child: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
