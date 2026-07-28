import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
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
      appBar: AppBar(title: Text(context.l10n.templateFields)),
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
        child: AdminAsync<List<CatalogTemplateField>>(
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
    final isSelect = _type == 'single_select' || _type == 'multi_select';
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
      'canonical_options': _type == 'single_select' || _type == 'multi_select'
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

  /// Mirrors the `^[a-z][a-z0-9_]*$` check on `template_fields.field_key`.
  static String _keyOf(String value) {
    final lowered = value.toLowerCase().trim();
    final underscored = lowered.replaceAll(RegExp('[^a-z0-9]+'), '_');
    final trimmed = underscored.replaceAll(RegExp(r'^_+|_+$'), '');
    if (trimmed.isEmpty) return 'field';
    return RegExp('^[a-z]').hasMatch(trimmed) ? trimmed : 'f_$trimmed';
  }
}
