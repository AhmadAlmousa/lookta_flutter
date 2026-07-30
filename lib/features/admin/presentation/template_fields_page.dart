import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/transport/ai_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../operations/application/ai_provider.dart';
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
          onPressed: () => _edit(context, ref, templateId, null),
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
                      children: [
                        for (final field in value)
                          _FieldRow(field: field, templateId: templateId),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldRow extends ConsumerWidget {
  const _FieldRow({required this.field, required this.templateId});

  final CatalogTemplateField field;
  final String templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(field.defaultLabel),
        subtitle: Text(
          [
            field.fieldKey,
            field.fieldType,
            ?field.unit,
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
              onPressed: () => _edit(context, ref, templateId, field),
            ),
            IconButton(
              tooltip: context.l10n.delete,
              icon: Icon(Icons.delete_outline, color: context.lookta.danger),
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
  var _proposals = const <_Proposal>[];
  String? _error;
  var _drafted = false;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.aiDraftTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aiAdvisory,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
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
    setState(() {
      _busy = true;
      _error = null;
    });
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
        },
      );
      if (!mounted) return;
      setState(() {
        _proposals = _proposalsOf(response.result);
        _drafted = true;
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
      () => repository.saveTemplateField(
        templateId: widget.templateId,
        patch: <String, Object?>{
          'field_key': proposal.fieldKey,
          // ponytail: only the catalogue-language label is written; the English
          // one lives in `template_field_translations` and needs its own write.
          'default_label': proposal.label,
          'field_type': proposal.fieldType,
          'canonical_options': isSelect ? proposal.options : const <String>[],
          'is_required': proposal.isRequired,
        },
      ),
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
) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  final patch = await showDialog<Map<String, Object?>>(
    context: context,
    builder: (context) => _FieldDialog(field: field),
  );
  if (patch == null || !context.mounted) return;
  await runAdminAction(
    context,
    ref,
    () => repository.saveTemplateField(
      fieldId: field?.id,
      templateId: templateId,
      patch: patch,
    ),
    refresh: () => ref.invalidate(adminTemplateFieldsProvider(templateId)),
  );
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
  late final _key = TextEditingController(text: widget.field?.fieldKey ?? '');
  late final _placeholder = TextEditingController(
    text: widget.field?.defaultPlaceholder ?? '',
  );
  late final _unit = TextEditingController(text: widget.field?.unit ?? '');
  late final _options = TextEditingController(
    text: widget.field?.canonicalOptions.join('\n') ?? '',
  );
  late final _sortOrder = TextEditingController(
    text: '${widget.field?.sortOrder ?? 0}',
  );
  late String _type = widget.field?.fieldType ?? 'text';
  late bool _required = widget.field?.isRequired ?? false;
  late bool _filterable = widget.field?.isFilterable ?? false;
  late bool _critical = widget.field?.isCritical ?? false;

  /// The key is immutable once products answer it; only a new field sets one.
  bool get _isNew => widget.field == null;

  @override
  void dispose() {
    _label.dispose();
    _key.dispose();
    _placeholder.dispose();
    _unit.dispose();
    _options.dispose();
    _sortOrder.dispose();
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
          children: [
            TextField(
              controller: _label,
              decoration: InputDecoration(labelText: context.l10n.fieldLabel),
              onChanged: (value) {
                if (_isNew) _key.text = _keyOf(value);
              },
            ),
            TextField(
              controller: _key,
              enabled: _isNew,
              decoration: InputDecoration(
                labelText: context.l10n.fieldKey,
                helperText: context.l10n.fieldKeyHelp,
              ),
            ),
            const SizedBox(height: 12),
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
            if (isSelect)
              TextField(
                controller: _options,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldOptions,
                  helperText: context.l10n.fieldOptionsHelp,
                ),
                maxLines: 4,
              ),
            TextField(
              controller: _placeholder,
              decoration: InputDecoration(
                labelText: context.l10n.fieldPlaceholder,
              ),
            ),
            TextField(
              controller: _unit,
              decoration: InputDecoration(labelText: context.l10n.fieldUnit),
            ),
            TextField(
              controller: _sortOrder,
              decoration: InputDecoration(
                labelText: context.l10n.fieldSortOrder,
              ),
              keyboardType: TextInputType.number,
            ),
            SwitchListTile(
              value: _required,
              onChanged: (value) => setState(() => _required = value),
              title: Text(context.l10n.fieldRequired),
              subtitle: Text(context.l10n.fieldRequiredHelp),
            ),
            SwitchListTile(
              value: _filterable,
              onChanged: (value) => setState(() => _filterable = value),
              title: Text(context.l10n.fieldFilterable),
            ),
            SwitchListTile(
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
        FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
      ],
    );
  }

  void _submit() {
    final options = _options.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    Navigator.of(context).pop(<String, Object?>{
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
      'sort_order': int.tryParse(_sortOrder.text.trim()) ?? 0,
    });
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
