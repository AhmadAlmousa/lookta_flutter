import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme_controller.dart';
import '../../../l10n/l10n.dart';
import '../../auth/application/auth_controller.dart';
import '../application/device_notifications.dart';
import '../application/engagement_providers.dart';
import '../domain/engagement_models.dart';

/// Turns the current search into a recurring backend monitor.
///
/// A guest is sent to sign-in with [returnTo] rather than being offered a
/// local-only save: the evaluator runs on the server, so a device-only saved
/// search would never produce a result.
Future<void> saveCurrentSearch(
  BuildContext context,
  WidgetRef ref, {
  required String query,
  required Map<String, String> filterParameters,
  required String returnTo,
}) async {
  if (ref.read(authControllerProvider).asData?.value == null) {
    await context.push(
      Uri(path: '/login', queryParameters: {'returnTo': returnTo}).toString(),
    );
    return;
  }
  final repository = ref.read(engagementRepositoryProvider);
  if (repository == null) {
    return;
  }

  final trimmedQuery = query.trim();
  final name = await showDialog<String>(
    context: context,
    builder: (context) => _SaveSearchDialog(
      initialName: trimmedQuery.isEmpty
          ? context.l10n.savedSearchAllProducts
          : trimmedQuery,
    ),
  );
  if (name == null || !context.mounted) {
    return;
  }

  // Device delivery is offered only when this device is already registered;
  // otherwise the saved search would promise a channel that does not exist.
  final deviceReady =
      ref.read(deviceNotificationsProvider).asData?.value ?? false;
  try {
    await repository.createSavedSearch(
      name: name,
      query: trimmedQuery.isEmpty ? null : trimmedQuery,
      filters: filterParameters,
      countryCode: ref.read(shippingCountryControllerProvider),
      currencyCode: ref.read(displayCurrencyControllerProvider),
      delivery: deviceReady ? DeliveryMode.both : DeliveryMode.inApp,
    );
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.engagementActionFailed)),
      );
    }
    return;
  }
  ref.invalidate(savedSearchesProvider);
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(context.l10n.savedSearchSaved),
      action: SnackBarAction(
        label: context.l10n.viewAll,
        onPressed: () => context.push('/saved-searches'),
      ),
    ),
  );
}

class _SaveSearchDialog extends StatefulWidget {
  const _SaveSearchDialog({required this.initialName});

  final String initialName;

  @override
  State<_SaveSearchDialog> createState() => _SaveSearchDialogState();
}

class _SaveSearchDialogState extends State<_SaveSearchDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.saveThisSearch),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: 120,
          decoration: InputDecoration(
            labelText: context.l10n.savedSearchNameLabel,
          ),
          validator: (value) => (value ?? '').trim().isEmpty
              ? context.l10n.savedSearchNameRequired
              : null,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }
}
