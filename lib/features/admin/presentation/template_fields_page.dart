import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/incoming_share/incoming_share_coordinator.dart';
import '../../../core/transport/ai_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../operations/application/ai_provider.dart';
import '../../operations/application/ali_ingest_provider.dart';
import '../application/admin_providers.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// The fields of one specification template.
///
/// This is the surface the whole product depends on: a template field is what
/// makes two products in a category comparable, so its key, type, and required
/// flag are catalogue governance rather than editorial preference.
class TemplateFieldsPage extends ConsumerWidget {
  /// Creates the template-field surface.
  const TemplateFieldsPage({required this.templateId, super.key});

  /// Template being edited.
  final String templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fields = ref.watch(adminTemplateFieldsProvider(templateId));
    final templates = ref.watch(adminTemplatesProvider);
    final template = templates.asData?.value
        .where((candidate) => candidate.id == templateId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/admin/templates'),
        title: Text(context.l10n.templateFields),
      ),
      body: AdminPage(
        title: template?.defaultName ?? context.l10n.templateFields,
        description: template == null
            ? null
            : context.l10n.templateFieldsBody(template.categoryName),
        onRefresh: () async =>
            ref.invalidate(adminTemplateFieldsProvider(templateId)),
        action: FilledButton.icon(
          onPressed: () => _edit(
            context,
            ref,
            templateId,
            null,
            fields.asData?.value ?? const [],
          ),
          icon: const Icon(Icons.add),
          label: Text(context.l10n.addField),
        ),
        child: Column(
          children: [
            _Drafts(templateId: templateId, template: template),
            AdminAsync<List<CatalogTemplateField>>(
              value: fields,
              onRetry: () =>
                  ref.invalidate(adminTemplateFieldsProvider(templateId)),
              builder: (context, value) => value.isEmpty
                  ? LooktaEmptyState(
                      icon: Icons.list_alt_outlined,
                      title: context.l10n.fieldsEmptyTitle,
                      body: context.l10n.fieldsEmptyBody,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.dragToReorderHint,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 12),
                        _FieldList(templateId: templateId, fields: value),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The template's fields, reorderable by drag.
class _FieldList extends ConsumerWidget {
  const _FieldList({required this.templateId, required this.fields});

  final String templateId;
  final List<CatalogTemplateField> fields;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorderItem: (oldIndex, newIndex) =>
          _reorder(context, ref, oldIndex, newIndex),
      children: [
        for (var i = 0; i < fields.length; i++)
          _FieldRow(
            key: ValueKey(fields[i].id),
            field: fields[i],
            templateId: templateId,
            allFields: fields,
            dragIndex: i,
          ),
      ],
    );
  }

  Future<void> _reorder(
    BuildContext context,
    WidgetRef ref,
    int oldIndex,
    int newIndex,
  ) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final sortOrders = reorderedSortOrders(
      fields,
      oldIndex,
      newIndex,
      (field) => field.id,
    );
    await runAdminAction(
      context,
      ref,
      () => repository.reorderTemplateFields(sortOrders),
      refresh: () => ref.invalidate(adminTemplateFieldsProvider(templateId)),
    );
  }
}

class _FieldRow extends ConsumerWidget {
  const _FieldRow({
    required this.field,
    required this.templateId,
    required this.allFields,
    required this.dragIndex,
    super.key,
  });

  final CatalogTemplateField field;
  final String templateId;
  final List<CatalogTemplateField> allFields;

  /// This row's position among the template's fields, for the drag handle.
  final int dragIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: dragIndex,
          child: Icon(
            Icons.drag_indicator,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(field.defaultLabel),
        subtitle: Text(
          [
            field.fieldKey,
            field.fieldType,
            ?field.unit,
            if (field.translations['en'] case final english?) english.label,
            if (field.isRequired) context.l10n.fieldRequired,
            if (field.isFilterable) context.l10n.fieldFilterable,
            if (field.isCritical) context.l10n.fieldCritical,
            if (field.canonicalOptions.isNotEmpty)
              field.canonicalOptions.join(', '),
          ].join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  _edit(context, ref, templateId, field, allFields),
            ),
            IconButton(
              tooltip: context.l10n.delete,
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteField,
      // `product_specs.field_id` references the field with `on delete
      // restrict`, so the server refuses while any product still answers it.
      body: context.l10n.deleteFieldConfirm,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.deleteTemplateField(field.id),
      refresh: () => ref.invalidate(adminTemplateFieldsProvider(templateId)),
    );
  }
}

/// One field the assistant proposed, held in local state and never written.
typedef _Proposal = ({
  String fieldKey,
  String label,
  String englishLabel,
  String fieldType,
  bool isRequired,
  List<String> options,
});

/// Reads the model's `fields` list into proposals this build can actually save.
///
/// A type outside `public.template_field_type` is dropped rather than coerced:
/// guessing which enum member was meant is invention, not repair.
List<_Proposal> _proposalsOf(Map<String, Object?> result) {
  final proposals = <_Proposal>[];
  for (final field in aiObjectList(result, 'fields')) {
    final fieldType = aiText(field, 'field_type') ?? '';
    if (!CatalogTemplateField.authorableTypes.contains(fieldType)) continue;
    final englishLabel = aiText(field, 'label_en');
    final label = aiText(field, 'label_ar') ?? englishLabel;
    if (label == null) continue;
    proposals.add((
      // ponytail: two proposals can sanitize to the same key; the unique index
      // refuses the second and its message is what the administrator reads.
      fieldKey: _keyOf(aiText(field, 'key') ?? englishLabel ?? ''),
      label: label,
      englishLabel: englishLabel ?? '',
      fieldType: fieldType,
      isRequired: field['is_required'] == true,
      options: aiTextList(field, 'options'),
    ));
  }
  return proposals;
}

/// Parses the AliExpress URLs an operator pasted, one per line.
///
/// Blank lines and duplicates are dropped silently; a line that is not a
/// recognizable AliExpress URL is dropped too, since [_Drafts._draft] can only
/// report how many links were unusable, not which.
List<String> _parsedUrls(String text) {
  final seen = <String>{};
  final urls = <String>[];
  for (final line in text.split('\n')) {
    final uri = IncomingShareCoordinator.extractAliExpressUri(line);
    if (uri == null) continue;
    final normalized = uri.toString();
    if (seen.add(normalized)) urls.add(normalized);
  }
  return urls;
}

/// Fields drafted by the assistant, staged until an administrator adds one.
///
/// Nothing here reaches the database on its own: [_DraftsState._add] goes
/// through `saveTemplateField`, the same write the Add field form uses, so
/// validation, ordering and audit stay in one place.
class _Drafts extends ConsumerStatefulWidget {
  const _Drafts({required this.templateId, required this.template});

  final String templateId;
  final CatalogTemplate? template;

  @override
  ConsumerState<_Drafts> createState() => _DraftsState();
}

class _DraftsState extends ConsumerState<_Drafts> {
  final _urls = TextEditingController();
  var _proposals = const <_Proposal>[];
  String? _error;
  String? _skippedNotice;
  var _drafted = false;
  var _busy = false;

  /// Most product URLs one draft request will ground suggestions in.
  ///
  /// Bounded the same way [AdminRepository.bulkLimit] bounds a batch: enough
  /// to be useful, few enough that a person can still tell what was read.
  static const _maxUrls = 5;

  @override
  void dispose() {
    _urls.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.aiDraftTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aiAdvisory,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _urls,
            minLines: 2,
            maxLines: 6,
            // One URL per line is the whole input format, and a URL keyboard
            // has no return key: its action is Go, which submitted the field
            // instead of starting the second line. Multiline restores the
            // newline; the address is pasted rather than typed anyway, so the
            // URL-specific keys were never worth the line break they cost.
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              labelText: context.l10n.aiDraftUrlsLabel,
              helperText: context.l10n.aiDraftUrlsHelp,
              hintText: 'https://www.aliexpress.com/item/…',
              prefixIcon: const Icon(Icons.link),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _draft,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(
                  _drafted
                      ? context.l10n.aiDraftRerun
                      : context.l10n.aiDraftRun,
                ),
              ),
              if (_busy) ...[
                const SizedBox(width: 16),
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          if (_error case final message?) ...[
            const SizedBox(height: 12),
            LooktaInlineError(message: message, contentRemainsAvailable: true),
          ],
          if (_skippedNotice case final message?) ...[
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (_drafted && _proposals.isEmpty && _error == null) ...[
            const SizedBox(height: 12),
            Text(context.l10n.aiDraftNothing),
          ],
          if (_proposals.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              context.l10n.aiDraftStaged,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            for (final proposal in _proposals)
              _ProposalRow(
                proposal: proposal,
                onAdd: () => _add(proposal),
                onDiscard: () => _remove(proposal),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _draft() async {
    // Riverpod rewraps whatever a provider throws, so the demo build's refusal
    // cannot be caught as the `AiException` it started as.
    final AiRepository assistant;
    try {
      assistant = ref.read(aiRepositoryProvider);
    } catch (_) {
      setState(() => _error = context.l10n.aiUnavailable);
      return;
    }
    final urls = _parsedUrls(_urls.text).take(_maxUrls).toList(growable: false);
    setState(() {
      _busy = true;
      _error = null;
      _skippedNotice = null;
    });
    // Grounding is optional: with no URL the assistant still drafts from the
    // template and category name alone, the way it always has.
    final sourceProducts = <Map<String, Object?>>[];
    var failedCount = 0;
    if (urls.isNotEmpty) {
      final ingest = ref.read(aliIngestRepositoryProvider);
      for (final url in urls) {
        try {
          final response = await ingest.preview(url);
          sourceProducts.add(<String, Object?>{
            'title': response.content.sourceTitle,
            'properties': [
              for (final property in response.properties)
                <String, Object?>{
                  'name': property.name,
                  'value': property.value,
                },
            ],
          });
        } on AliIngestException {
          failedCount += 1;
        }
      }
      if (sourceProducts.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.l10n.aiDraftUrlsFailed;
        });
        return;
      }
    }
    try {
      final response = await assistant.assist(
        action: 'suggest_template',
        input: <String, Object?>{
          'template_name': widget.template?.defaultName ?? '',
          'category': widget.template?.categoryName ?? '',
          'existing_field_keys': [
            for (final field
                in ref
                        .read(adminTemplateFieldsProvider(widget.templateId))
                        .asData
                        ?.value ??
                    const <CatalogTemplateField>[])
              field.fieldKey,
          ],
          'source_products': sourceProducts,
        },
      );
      if (!mounted) return;
      setState(() {
        _proposals = _proposalsOf(response.result);
        _drafted = true;
        _skippedNotice = failedCount == 0
            ? null
            : context.l10n.aiDraftUrlsSkipped(failedCount);
      });
    } on AiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add(_Proposal proposal) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final isSelect = CatalogTemplateField.isSelectType(proposal.fieldType);
    final added = await runAdminAction(
      context,
      ref,
      () async {
        final id = await repository.saveTemplateField(
          templateId: widget.templateId,
          patch: <String, Object?>{
            'field_key': proposal.fieldKey,
            'default_label': proposal.label,
            'field_type': proposal.fieldType,
            'canonical_options': isSelect ? proposal.options : const <String>[],
            'is_required': proposal.isRequired,
          },
        );
        if (proposal.englishLabel.isNotEmpty) {
          await repository.saveTemplateFieldTranslation(
            id,
            label: proposal.englishLabel,
          );
        }
      },
      refresh: () =>
          ref.invalidate(adminTemplateFieldsProvider(widget.templateId)),
      successMessage: context.l10n.aiDraftAdded,
    );
    if (!added || !mounted) return;
    _remove(proposal);
  }

  /// Drops one proposal from the staging list.
  ///
  /// Discarding and adding leave the same way, because a proposal that has
  /// been written is no longer a proposal.
  void _remove(_Proposal proposal) {
    setState(
      () => _proposals = [
        for (final kept in _proposals)
          if (kept != proposal) kept,
      ],
    );
  }
}

class _ProposalRow extends StatelessWidget {
  const _ProposalRow({
    required this.proposal,
    required this.onAdd,
    required this.onDiscard,
  });

  final _Proposal proposal;
  final VoidCallback onAdd;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    // A select with no permitted values is refused here rather than sent: the
    // column is what makes two products comparable, and an empty list makes it
    // unanswerable.
    final needsOptions =
        CatalogTemplateField.isSelectType(proposal.fieldType) &&
        proposal.options.isEmpty;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        title: Text(proposal.label),
        subtitle: Text(
          [
            proposal.fieldKey,
            proposal.fieldType,
            if (proposal.englishLabel.isNotEmpty) proposal.englishLabel,
            if (proposal.isRequired) context.l10n.fieldRequired,
            if (proposal.options.isNotEmpty) proposal.options.join(', '),
            if (needsOptions) context.l10n.aiDraftOptionsMissing,
          ].join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: onDiscard,
              child: Text(context.l10n.aiDiscard),
            ),
            FilledButton(
              onPressed: needsOptions ? null : onAdd,
              child: Text(context.l10n.add),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _edit(
  BuildContext context,
  WidgetRef ref,
  String templateId,
  CatalogTemplateField? field,
  List<CatalogTemplateField> allFields,
) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  final result = await showDialog<_FieldDraft>(
    context: context,
    builder: (context) => _FieldDialog(field: field),
  );
  if (result == null || !context.mounted) return;
  final patch = result.patch;
  if (field == null) {
    patch['sort_order'] = nextSortOrder(
      allFields.map((existing) => existing.sortOrder),
    );
  }
  await runAdminAction(
    context,
    ref,
    () async {
      final id = await repository.saveTemplateField(
        fieldId: field?.id,
        templateId: templateId,
        patch: patch,
      );
      await repository.saveTemplateFieldTranslation(
        id,
        label: result.labelEnglish,
        placeholder: result.placeholderEnglish,
      );
    },
    refresh: () => ref.invalidate(adminTemplateFieldsProvider(templateId)),
  );
}

/// What one field dialog session produced.
class _FieldDraft {
  const _FieldDraft({
    required this.patch,
    this.labelEnglish,
    this.placeholderEnglish,
  });

  /// The `template_fields` columns to write.
  final Map<String, Object?> patch;

  /// English label, or null/blank to clear the translation row.
  final String? labelEnglish;

  /// English placeholder, ignored unless [labelEnglish] is also set.
  final String? placeholderEnglish;
}

class _FieldDialog extends StatefulWidget {
  const _FieldDialog({required this.field});

  final CatalogTemplateField? field;

  @override
  State<_FieldDialog> createState() => _FieldDialogState();
}

class _FieldDialogState extends State<_FieldDialog> {
  late final _label = TextEditingController(
    text: widget.field?.defaultLabel ?? '',
  );
  late final _labelEnglish = TextEditingController(
    text: widget.field?.translations['en']?.label ?? '',
  );
  late final _key = TextEditingController(text: widget.field?.fieldKey ?? '');
  late final _placeholder = TextEditingController(
    text: widget.field?.defaultPlaceholder ?? '',
  );
  late final _placeholderEnglish = TextEditingController(
    text: widget.field?.translations['en']?.placeholder ?? '',
  );
  late final _unit = TextEditingController(text: widget.field?.unit ?? '');
  late final _options = TextEditingController(
    text: widget.field?.canonicalOptions.join('\n') ?? '',
  );
  late String _type = widget.field?.fieldType ?? 'text';
  late bool _required = widget.field?.isRequired ?? false;
  // A newly authored field defaults to filterable: most specification values
  // are useful public facets, and this is easier to switch off for the few
  // that are not than to remember to switch on for the many that are.
  late bool _filterable = widget.field?.isFilterable ?? true;
  late bool _critical = widget.field?.isCritical ?? false;

  /// The key is immutable once products answer it; only a new field sets one.
  bool get _isNew => widget.field == null;

  @override
  void dispose() {
    _label.dispose();
    _labelEnglish.dispose();
    _key.dispose();
    _placeholder.dispose();
    _placeholderEnglish.dispose();
    _unit.dispose();
    _options.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSelect = CatalogTemplateField.isSelectType(_type);
    return AlertDialog(
      title: Text(_isNew ? context.l10n.addField : context.l10n.editField),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _label,
              decoration: InputDecoration(labelText: context.l10n.fieldLabel),
              onChanged: (value) {
                setState(() {});
                if (_isNew) _key.text = _keyOf(value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelEnglish,
              decoration: InputDecoration(
                labelText: context.l10n.fieldLabelEnglish,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _key,
              enabled: _isNew,
              decoration: InputDecoration(
                labelText: context.l10n.fieldKey,
                helperText: context.l10n.fieldKeyHelp,
              ),
            ),
            const Divider(height: 28),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: CatalogTemplateField.authorableTypes.contains(_type)
                  ? _type
                  : 'text',
              decoration: InputDecoration(labelText: context.l10n.fieldType),
              items: [
                for (final type in CatalogTemplateField.authorableTypes)
                  DropdownMenuItem(value: type, child: Text(type)),
              ],
              onChanged: (value) => setState(() => _type = value ?? _type),
            ),
            if (isSelect) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _options,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldOptions,
                  helperText: context.l10n.fieldOptionsHelp,
                ),
                maxLines: 4,
              ),
            ],
            const Divider(height: 28),
            TextField(
              controller: _placeholder,
              decoration: InputDecoration(
                labelText: context.l10n.fieldPlaceholder,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _placeholderEnglish,
              decoration: InputDecoration(
                labelText: context.l10n.fieldPlaceholderEnglish,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _unit,
              decoration: InputDecoration(labelText: context.l10n.fieldUnit),
            ),
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _required,
              onChanged: (value) => setState(() => _required = value),
              title: Text(context.l10n.fieldRequired),
              subtitle: Text(context.l10n.fieldRequiredHelp),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _filterable,
              onChanged: (value) => setState(() => _filterable = value),
              title: Text(context.l10n.fieldFilterable),
              subtitle: Text(context.l10n.fieldFilterableHelp),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _critical,
              onChanged: (value) => setState(() => _critical = value),
              title: Text(context.l10n.fieldCritical),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _label.text.trim().isEmpty ? null : _submit,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }

  void _submit() {
    final options = _options.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    Navigator.of(context).pop(
      _FieldDraft(
        patch: <String, Object?>{
          'default_label': _label.text.trim(),
          if (_isNew) 'field_key': _keyOf(_key.text),
          'field_type': _type,
          'canonical_options': CatalogTemplateField.isSelectType(_type)
              ? options
              : [],
          'default_placeholder': _placeholder.text.trim().isEmpty
              ? null
              : _placeholder.text.trim(),
          'unit': _unit.text.trim().isEmpty ? null : _unit.text.trim(),
          'is_required': _required,
          'is_filterable': _filterable,
          'is_critical': _critical,
        },
        labelEnglish: _labelEnglish.text.trim(),
        placeholderEnglish: _placeholderEnglish.text.trim(),
      ),
    );
  }
}

/// Mirrors the `^[a-z][a-z0-9_]*$` check on `template_fields.field_key`.
String _keyOf(String value) {
  final lowered = value.toLowerCase().trim();
  final underscored = lowered.replaceAll(RegExp('[^a-z0-9]+'), '_');
  final trimmed = underscored.replaceAll(RegExp(r'^_+|_+$'), '');
  if (trimmed.isEmpty) return 'field';
  return RegExp('^[a-z]').hasMatch(trimmed) ? trimmed : 'f_$trimmed';
}
