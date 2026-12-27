import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../account/application/account_providers.dart';
import '../../account/domain/account_profile.dart';
import '../application/auth_controller.dart';

/// Access a destination requires.
enum RoleRequirement {
  /// Curator Studio, which administrators may also reach.
  curator,

  /// Administrator console.
  administrator;

  bool _isSatisfiedBy(AccountProfile profile) => switch (this) {
    RoleRequirement.curator => profile.canCurate,
    RoleRequirement.administrator => profile.canAdminister,
  };
}

/// Gates a protected destination behind a live role check.
///
/// This is interface enforcement layered over row-level security, which stays
/// the authority: the gate decides what to render, never what the backend will
/// permit. It is preferred over a router redirect because the four outcomes
/// below need distinct interfaces, and a redirect that fires before the profile
/// resolves would either flash protected content or bounce a legitimate curator
/// to the sign-in screen.
class RoleGate extends ConsumerWidget {
  /// Gates [child] behind [requirement].
  const RoleGate({
    required this.requirement,
    required this.child,
    required this.returnTo,
    super.key,
  });

  /// Access the destination requires.
  final RoleRequirement requirement;

  /// Internal destination to resume after a successful sign-in.
  final String returnTo;

  /// Protected content.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    if (user == null) {
      return _GateMessage(
        icon: Icons.lock_outline_rounded,
        title: context.l10n.accessSignInRequiredTitle,
        body: context.l10n.accessSignInRequiredBody,
        actionLabel: context.l10n.signIn,
        onAction: () =>
            context.go('/login?returnTo=${Uri.encodeComponent(returnTo)}'),
      );
    }

    final profile = ref.watch(accountProfileProvider);
    return profile.when(
      // A *re*-check keeps the workspace on screen. Swapping it for the spinner
      // unmounted whatever was open — an editor mid-edit lost every field — and
      // row-level security stays the authority either way, so a role that has
      // just been revoked is still refused by the server on the next write.
      skipLoadingOnReload: true,
      // Protected content is never rendered optimistically while the
      // server-authoritative role is still loading.
      loading: () => _GateMessage(
        icon: Icons.hourglass_empty_rounded,
        title: context.l10n.accessCheckingTitle,
        body: '',
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: LooktaInlineError(
            message: context.l10n.accessCheckFailed,
            onRetry: () => ref.invalidate(accountProfileProvider),
          ),
        ),
      ),
      data: (value) {
        if (value == null) {
          return _GateMessage(
            icon: Icons.lock_outline_rounded,
            title: context.l10n.accessSignInRequiredTitle,
            body: context.l10n.accessSignInRequiredBody,
            actionLabel: context.l10n.signIn,
            onAction: () =>
                context.go('/login?returnTo=${Uri.encodeComponent(returnTo)}'),
          );
        }
        // Access is denied here regardless of the session, and row-level
        // security denies it again on the server. Signing out is offered as an
        // action rather than performed automatically, because an immediate
        // sign-out would replace this explanation with the sign-in prompt
        // before the person had a chance to read why they were stopped.
        if (!value.isActive) {
          return _GateMessage(
            icon: Icons.person_off_outlined,
            title: context.l10n.accessDisabledTitle,
            body: context.l10n.accessDisabledBody,
            actionLabel: context.l10n.signOut,
            onAction: () =>
                unawaited(ref.read(authControllerProvider.notifier).signOut()),
          );
        }
        if (!requirement._isSatisfiedBy(value)) {
          return _GateMessage(
            icon: Icons.block_outlined,
            title: context.l10n.accessForbiddenTitle,
            body: context.l10n.accessForbiddenBody,
            actionLabel: context.l10n.backHome,
            onAction: () => context.go('/'),
          );
        }
        return child;
      },
    );
  }
}

class _GateMessage extends StatelessWidget {
  const _GateMessage({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.child,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child:
              child ??
              LooktaEmptyState(
                icon: icon,
                title: title,
                body: body,
                actionLabel: actionLabel,
                onAction: onAction,
              ),
        ),
      ),
    );
  }
}
