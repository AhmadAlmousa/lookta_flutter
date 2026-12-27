import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/domain/result.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../auth/application/auth_controller.dart';
import '../application/account_providers.dart';
import '../data/account_repository.dart';

/// Everything an account holder can change about their own account.
///
/// Profile was read-only: a display name chosen at registration could never be
/// corrected, a signed-in reader could only change their password by asking
/// for a reset email, and there was no way to leave at all.
class AccountSettingsPage extends ConsumerWidget {
  /// Creates the account settings screen.
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(accountProfileProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/profile'),
        title: Text(context.l10n.accountSettings),
      ),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 640,
          child: profile == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DisplayNameSection(initialName: profile.displayName),
                    const SizedBox(height: 32),
                    const _PasswordSection(),
                    const SizedBox(height: 32),
                    const _CloseAccountSection(),
                  ],
                ),
        ),
      ),
    );
  }
}

class _DisplayNameSection extends ConsumerStatefulWidget {
  const _DisplayNameSection({required this.initialName});

  final String initialName;

  @override
  ConsumerState<_DisplayNameSection> createState() =>
      _DisplayNameSectionState();
}

class _DisplayNameSectionState extends ConsumerState<_DisplayNameSection> {
  late final _name = TextEditingController(text: widget.initialName);
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repository = ref.read(accountRepositoryProvider);
    final name = _name.text.trim();
    if (repository == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await repository.updateDisplayName(name);
      ref.invalidate(accountProfileProvider);
      if (mounted) _say(context, context.l10n.displayNameSaved);
    } on AppFailure catch (failure) {
      if (mounted) _say(context, failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: context.l10n.displayNameTitle,
      body: context.l10n.displayNameBody,
      children: [
        TextField(
          controller: _name,
          enabled: !_busy,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: context.l10n.fieldName),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonal(
            onPressed: _busy ? null : _save,
            child: Text(context.l10n.save),
          ),
        ),
      ],
    );
  }
}

class _PasswordSection extends ConsumerStatefulWidget {
  const _PasswordSection();

  @override
  ConsumerState<_PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends ConsumerState<_PasswordSection> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (_current.text.isEmpty || _next.text.length < 8) {
      _say(context, context.l10n.passwordTooShort);
      return;
    }
    setState(() => _busy = true);
    final result = await ref
        .read(authControllerProvider.notifier)
        .changePassword(
          currentPassword: _current.text,
          newPassword: _next.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success():
        _current.clear();
        _next.clear();
        _say(context, context.l10n.passwordChanged);
      case Failure(:final failure):
        _say(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: context.l10n.changePasswordTitle,
      body: context.l10n.changePasswordBody,
      children: [
        TextField(
          controller: _current,
          obscureText: true,
          enabled: !_busy,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: context.l10n.currentPasswordLabel,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _next,
          obscureText: true,
          enabled: !_busy,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(labelText: context.l10n.newPasswordLabel),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonal(
            onPressed: _busy ? null : _change,
            child: Text(context.l10n.changePasswordAction),
          ),
        ),
      ],
    );
  }
}

class _CloseAccountSection extends ConsumerStatefulWidget {
  const _CloseAccountSection();

  @override
  ConsumerState<_CloseAccountSection> createState() =>
      _CloseAccountSectionState();
}

class _CloseAccountSectionState extends ConsumerState<_CloseAccountSection> {
  var _busy = false;

  /// Closes the account after a confirmation that names the consequence.
  ///
  /// What closing means is the server's decision, not this screen's: an
  /// account holding no catalogue entries is deleted outright, one that
  /// curated something is deactivated so the products keep a valid owner until
  /// an administrator reassigns them. The dialog therefore promises only what
  /// is true of both, and the outcome is reported afterwards.
  Future<void> _close() async {
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.closeAccountConfirmTitle),
        content: Text(context.l10n.closeAccountConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.closeAccountAction),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;

    setState(() => _busy = true);
    try {
      final outcome = await repository.closeAccount();
      await ref.read(authControllerProvider.notifier).signOut();
      if (!mounted) return;
      _say(
        context,
        outcome == AccountClosure.deleted
            ? context.l10n.closeAccountDeleted
            : context.l10n.closeAccountDeactivated,
      );
      context.go('/');
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() => _busy = false);
        _say(context, failure.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: context.l10n.closeAccountTitle,
      body: context.l10n.closeAccountBody,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _close,
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            icon: const Icon(Icons.person_remove_outlined),
            label: Text(context.l10n.closeAccountAction),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.children,
  });

  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

void _say(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
