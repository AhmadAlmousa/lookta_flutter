import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/admin_providers.dart';
import '../domain/operations_models.dart';
import 'admin_widgets.dart';

/// Composes broadcasts and shows what the dispatcher has done with them.
class BroadcastsPage extends ConsumerStatefulWidget {
  /// Creates the broadcast surface.
  const BroadcastsPage({super.key});

  @override
  ConsumerState<BroadcastsPage> createState() => _BroadcastsPageState();
}

class _BroadcastsPageState extends ConsumerState<BroadcastsPage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _path = TextEditingController();
  var _audience = BroadcastAudience.curators;
  var _delivery = BroadcastDelivery.inApp;
  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _path.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(adminBroadcastsProvider);
    final path = _path.text.trim();
    final pathIsValid = path.isEmpty || isInternalPath(path);
    return AdminPage(
      title: context.l10n.navBroadcasts,
      description: context.l10n.broadcastsBody,
      onRefresh: () async => ref.invalidate(adminBroadcastsProvider),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminCard(
            title: context.l10n.broadcastComposeTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _title,
                  decoration: InputDecoration(
                    labelText: context.l10n.fieldTitle,
                  ),
                  maxLength: 160,
                ),
                TextField(
                  controller: _body,
                  decoration: InputDecoration(
                    labelText: context.l10n.fieldBody,
                  ),
                  maxLines: 3,
                  maxLength: 1000,
                ),
                TextField(
                  controller: _path,
                  decoration: InputDecoration(
                    labelText: context.l10n.fieldInternalPath,
                    // The notification opens only a validated internal path;
                    // an external destination is refused by the check
                    // constraint, so it is refused here first.
                    helperText: context.l10n.fieldInternalPathHelp,
                    errorText: pathIsValid
                        ? null
                        : context.l10n.fieldInternalPathInvalid,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<BroadcastAudience>(
                        isExpanded: true,
                        initialValue: _audience,
                        decoration: InputDecoration(
                          labelText: context.l10n.fieldAudience,
                        ),
                        items: [
                          for (final audience in BroadcastAudience.values)
                            DropdownMenuItem(
                              value: audience,
                              child: Text(_audienceLabel(context, audience)),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _audience = value ?? _audience),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<BroadcastDelivery>(
                        isExpanded: true,
                        initialValue: _delivery,
                        decoration: InputDecoration(
                          labelText: context.l10n.fieldDelivery,
                        ),
                        items: [
                          for (final delivery in BroadcastDelivery.values)
                            DropdownMenuItem(
                              value: delivery,
                              child: Text(_deliveryLabel(context, delivery)),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _delivery = value ?? _delivery),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.broadcastQueueNote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.lookta.mutedInk,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy || !pathIsValid ? null : _queue,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(context.l10n.broadcastQueue),
                ),
              ],
            ),
          ),
          Text(
            context.l10n.broadcastHistoryTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          AdminAsync<List<Broadcast>>(
            value: history,
            onRetry: () => ref.invalidate(adminBroadcastsProvider),
            builder: (context, value) => value.isEmpty
                ? Text(context.l10n.broadcastHistoryEmpty)
                : Column(
                    children: [
                      for (final broadcast in value)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(broadcast.title),
                            subtitle: Text(
                              [
                                broadcast.status.wireName,
                                _audienceLabel(context, broadcast.audience),
                                _deliveryLabel(context, broadcast.delivery),
                                if (broadcast.recipientCount case final n?)
                                  context.l10n.broadcastRecipients(n),
                              ].join(' · '),
                            ),
                            trailing: Text(
                              broadcast.sentAt == null
                                  ? context.l10n.broadcastNotSent
                                  : broadcast.sentAt!
                                        .toIso8601String()
                                        .split('T')
                                        .first,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _queue() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final path = _path.text.trim();
    final confirmed = await confirmAction(
      context,
      title: context.l10n.broadcastQueue,
      body: context.l10n.broadcastQueueConfirm(
        _audienceLabel(context, _audience),
      ),
      confirmLabel: context.l10n.broadcastQueue,
      isDestructive: _audience == BroadcastAudience.everyone,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final queued = await runAdminAction(
      context,
      ref,
      () => repository.queueBroadcast(
        title: _title.text.trim(),
        body: _body.text.trim(),
        audience: _audience,
        delivery: _delivery,
        internalPath: path.isEmpty ? null : path,
      ),
      refresh: () => ref
        ..invalidate(adminBroadcastsProvider)
        ..invalidate(adminOverviewProvider),
      successMessage: context.l10n.broadcastQueued,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (queued) {
        _title.clear();
        _body.clear();
        _path.clear();
      }
    });
  }

  static String _audienceLabel(
    BuildContext context,
    BroadcastAudience audience,
  ) => switch (audience) {
    BroadcastAudience.everyone => context.l10n.audienceEveryone,
    BroadcastAudience.shoppers => context.l10n.audienceShoppers,
    BroadcastAudience.curators => context.l10n.audienceCurators,
  };

  static String _deliveryLabel(
    BuildContext context,
    BroadcastDelivery delivery,
  ) => switch (delivery) {
    BroadcastDelivery.inApp => context.l10n.deliveryInApp,
    BroadcastDelivery.device => context.l10n.deliveryDevice,
    BroadcastDelivery.both => context.l10n.deliveryBoth,
  };
}
