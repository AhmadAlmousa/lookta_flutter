import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'admin_widgets.dart';

/// The console's pointer at the visual Home editor.
///
/// This page used to be the way Home was composed: a list of rows behind a
/// dialog, over `homepage_sections`. Decision 36 replaced both — the layout
/// now lives in `homepage_layouts`/`homepage_blocks` and is arranged on the
/// real Home itself, because a list of rows cannot express a width, a height,
/// one featured product, or a draft.
///
/// The route is kept rather than deleted so an administrator who bookmarked it
/// lands somewhere that explains itself, instead of on a 404 that reads like
/// the feature was removed.
class HomepageSectionsPage extends ConsumerWidget {
  /// Creates the redirect surface.
  const HomepageSectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdminPage(
      title: context.l10n.navHomepageSections,
      description: context.l10n.homepageSectionsBody,
      child: AdminCard(
        title: context.l10n.editLayout,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.homepageEditorMoved),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
              label: Text(context.l10n.homepageEditorOpen),
            ),
          ],
        ),
      ),
    );
  }
}
