/// The way into edit mode, and the scaffold that holds it open.
///
/// Gated twice, deliberately. The button appears only for an administrator,
/// and every write goes through an RPC that re-checks the role against the
/// session. Cached role UI is never authorization — that rule does not bend
/// for a nicer editor. See decision 36.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../account/application/account_providers.dart';
import '../../catalog/application/discovery_providers.dart';
import '../application/admin_providers.dart';
import '../application/homepage_editor_controller.dart';
import 'admin_widgets.dart';
import 'homepage_editor_overlay.dart';

/// Shows the "Edit layout" action to an administrator, and nothing to anyone
/// else.
class HomepageEditEntry extends ConsumerWidget {
  /// Creates the entry point.
  const HomepageEditEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(accountProfileProvider).asData?.value;
    if (profile == null || !profile.isActive || !profile.canAdminister) {
      return const SizedBox.shrink();
    }
    if (ref.watch(adminRepositoryProvider) == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: OutlinedButton.icon(
          onPressed: () => openHomepageEditor(context, ref),
          icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
          label: Text(context.l10n.editLayout),
        ),
      ),
    );
  }
}

/// Opens edit mode over the whole screen.
///
/// A full-screen route rather than a panel beside Home: the canvas *is* Home,
/// and showing a second copy of it next to the real one would be the builder
/// this design exists to avoid.
Future<void> openHomepageEditor(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  // The default layout, deliberately, and not the administrator's own
  // shipping country. Passing a country here would create a market-specific
  // layout the first time anyone saved — quietly forking the Gulf Home away
  // from the default that every unauthored market falls back to. Choosing a
  // market is a picker, and it belongs with the properties surface rather
  // than with wherever the editor happened to be opened from.
  final controller = HomepageEditorController(repository: repository);
  await controller.load();
  if (!context.mounted) {
    controller.dispose();
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (routeContext) => _EditorScaffold(controller: controller),
    ),
  );
  // The public Home is composed from the *published* layout, so only a publish
  // can have changed it — but reloading is cheap and a stale Home behind a
  // closed editor is exactly the kind of thing nobody reports.
  ref.invalidate(homeDiscoveryProvider);
  controller.dispose();
}

/// Holds the editor open and guards the way out of it.
class _EditorScaffold extends StatelessWidget {
  const _EditorScaffold({required this.controller});

  final HomepageEditorController controller;

  /// Refuses to close on unsaved work without asking first.
  ///
  /// The canvas lives in memory until Save, which is what makes undo instant —
  /// and also what makes closing the editor the one gesture that can lose an
  /// afternoon.
  Future<bool> _confirmExit(BuildContext context) async {
    if (!controller.value.isDirty) return true;
    return confirmAction(
      context,
      title: context.l10n.editModeDiscard,
      body: context.l10n.editModeUnsaved(controller.value.blocks.length),
      confirmLabel: context.l10n.editModeDiscard,
      isDestructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: context.lookta.paper,
        body: HomepageEditorOverlay(
          controller: controller,
          onExit: () async {
            if (await _confirmExit(context) && context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
    );
  }
}
