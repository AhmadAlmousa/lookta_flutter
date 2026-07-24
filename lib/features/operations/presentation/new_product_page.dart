import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/incoming_share/incoming_share_coordinator.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_content_widgets.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/ali_ingest_provider.dart';

/// First curator ingest step for a shared or pasted AliExpress URL.
class NewProductPage extends ConsumerStatefulWidget {
  /// Creates the source-ingest page.
  const NewProductPage({this.initialUrl, super.key});

  /// Optional safe URL supplied by the platform share sheet.
  final String? initialUrl;

  @override
  ConsumerState<NewProductPage> createState() => _NewProductPageState();
}

class _NewProductPageState extends ConsumerState<NewProductPage> {
  late final TextEditingController _urlController;
  String? _submittedUrl;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialUrl);
    if (IncomingShareCoordinator.extractAliExpressUri(widget.initialUrl) !=
        null) {
      _submittedUrl = widget.initialUrl;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _submit() {
    final uri = IncomingShareCoordinator.extractAliExpressUri(
      _urlController.text,
    );
    setState(() {
      _localError = uri == null ? context.l10n.aliUrlInvalid : null;
      _submittedUrl = uri?.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final preview = _submittedUrl == null
        ? null
        : ref.watch(aliIngestProvider(_submittedUrl!));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.go('/curator'),
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(context.l10n.newProduct),
      ),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.sourceInputTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.sourceInputBody,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: context.l10n.aliExpressUrl,
                  hintText: 'https://www.aliexpress.com/item/…',
                  errorText: _localError,
                  prefixIcon: const Icon(Icons.link),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.travel_explore),
                label: Text(context.l10n.fetchSource),
              ),
              const SizedBox(height: 30),
              if (preview case AsyncData(:final value))
                _PreviewCard(preview: value)
              else if (preview case AsyncError(:final error))
                LooktaInlineError(
                  message: error is AliIngestException
                      ? error.message
                      : context.l10n.sourceFetchFailed,
                  onRetry: () {
                    ref.invalidate(aliIngestProvider(_submittedUrl!));
                  },
                )
              else if (preview case AsyncLoading())
                const LooktaSkeleton(expand: true, height: 220),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview});

  final AliIngestPreview preview;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_outlined),
                const SizedBox(width: 10),
                Text(
                  context.l10n.sourcePreview,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 18),
            SelectableText(
              preview.sourceTitle ?? context.l10n.sourceTitleMissing,
            ),
            const SizedBox(height: 12),
            LooktaOperationalText(
              context.l10n.sourceProductId(preview.productId),
            ),
            Text(context.l10n.sourceMediaCount(preview.mediaCount)),
            const SizedBox(height: 18),
            Text(
              context.l10n.humanReviewRequired,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
