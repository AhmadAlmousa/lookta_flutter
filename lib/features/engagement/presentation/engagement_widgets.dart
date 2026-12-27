import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';

/// Guest state shared by every monitoring surface.
///
/// Local monitoring is deliberately not implied: saved searches and watchlists
/// are evaluated by the backend, so they cannot exist without an account.
class MonitoringSignInCard extends StatelessWidget {
  /// Creates the sign-in explanation.
  const MonitoringSignInCard({required this.returnTo, super.key});

  /// Destination to come back to after signing in.
  final String returnTo;

  @override
  Widget build(BuildContext context) {
    return LooktaEmptyState(
      icon: Icons.lock_outline_rounded,
      title: context.l10n.monitoringSignInTitle,
      body: context.l10n.monitoringSignInBody,
      actionLabel: context.l10n.signIn,
      onAction: () => context.push(
        Uri(path: '/login', queryParameters: {'returnTo': returnTo}).toString(),
      ),
    );
  }
}

/// Formats [moment] as a short relative time, falling back to a date.
///
/// Anything older than a day reads better as a calendar date than as a growing
/// hour count, so the relative form stops there.
String relativeTime(BuildContext context, DateTime moment) {
  final elapsed = DateTime.now().difference(moment);
  if (elapsed.inMinutes < 1) {
    return context.l10n.relativeJustNow;
  }
  if (elapsed.inHours < 1) {
    return context.l10n.relativeMinutesAgo(elapsed.inMinutes);
  }
  if (elapsed.inHours < 24) {
    return context.l10n.relativeHoursAgo(elapsed.inHours);
  }
  return LatinDigits.date(Localizations.localeOf(context).toString(), moment);
}

/// Asks for confirmation before a destructive monitoring change.
Future<bool> confirmDestructiveAction(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final material = MaterialLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(material.cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(material.deleteButtonTooltip),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
