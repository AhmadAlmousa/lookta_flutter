import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/l10n.dart';
import '../domain/csv_export.dart';

/// The button that turns one admin table into a CSV file and hands it to
/// the platform share sheet.
///
/// This is the only route the data on an admin analytics screen has out of
/// the app — there is no other export, download, or copy affordance — so a
/// share failure is surfaced rather than swallowed, following the same
/// try/catch-and-tell shape the product-sharing button on the shopper side
/// already uses.
class CsvExportAction extends StatefulWidget {
  /// Creates an export button for one table.
  ///
  /// [header] and each entry of [rows] must be the same length; [rows]
  /// holds only data rows, so [CsvExportAction] can tell an empty table
  /// apart from one with content without inspecting the header.
  const CsvExportAction({
    required this.header,
    required this.rows,
    required this.filename,
    required this.shareSubject,
    super.key,
  });

  /// Localized column headers, already in export order.
  final List<String> header;

  /// One list of cell values per row, header excluded.
  final List<List<String>> rows;

  /// The file name offered to the share sheet.
  final String filename;

  /// The subject line the share sheet offers alongside the file.
  final String shareSubject;

  @override
  State<CsvExportAction> createState() => _CsvExportActionState();
}

class _CsvExportActionState extends State<CsvExportAction> {
  var _busy = false;

  bool get _hasData => widget.rows.isNotEmpty;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final bytes = Uint8List.fromList(
        CsvDocument([widget.header, ...widget.rows]).toBytes(),
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, name: widget.filename, mimeType: 'text/csv'),
          ],
          fileNameOverrides: [widget.filename],
          subject: widget.shareSubject,
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.csvExportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: _busy || !_hasData ? null : _export,
      icon: _busy
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.file_download_outlined, size: 18),
      label: Text(context.l10n.csvExport),
    );
    // A disabled button with no explanation reads as broken rather than as
    // refused, so the empty case names its own reason instead of just
    // greying out.
    return _hasData
        ? button
        : Tooltip(message: context.l10n.csvExportEmpty, child: button);
  }
}
