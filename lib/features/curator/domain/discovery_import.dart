/// Bulk-import rules for the curator discovery surface.
library;

/// Most candidates one bulk import may carry.
///
/// Each one costs a fresh provider fetch and a durable draft, and the
/// specification caps a batch here so a mistake stays small enough to undo by
/// hand.
const maximumBulkImport = 10;

/// What happened to one selected candidate.
enum ImportStatus {
  /// A draft was created.
  imported,

  /// The product is already in the catalogue, so nothing was created.
  skipped,

  /// The provider fetch or the draft creation failed.
  failed,
}

/// The result of importing one candidate.
class ImportOutcome {
  /// Creates an outcome.
  const ImportOutcome({
    required this.productId,
    required this.status,
    this.detail,
  });

  /// AliExpress product identifier the outcome belongs to.
  final String productId;

  /// What happened.
  final ImportStatus status;

  /// Server-provided explanation, kept for a failure the curator must act on.
  final String? detail;
}

/// Counts of [outcomes] by status, in the order the specification reports them.
({int imported, int skipped, int failed}) importTotals(
  Iterable<ImportOutcome> outcomes,
) => (
  imported: outcomes
      .where((outcome) => outcome.status == ImportStatus.imported)
      .length,
  skipped: outcomes
      .where((outcome) => outcome.status == ImportStatus.skipped)
      .length,
  failed: outcomes
      .where((outcome) => outcome.status == ImportStatus.failed)
      .length,
);

/// Adds or removes [productId] from [selection], holding the batch cap.
///
/// Deselecting always works; only growing past [maximum] is refused, so a
/// curator who reaches the cap can still change their mind about which ten.
Set<String> toggledSelection(
  Set<String> selection,
  String productId, {
  int maximum = maximumBulkImport,
}) {
  if (selection.contains(productId)) {
    return {...selection}..remove(productId);
  }
  if (selection.length >= maximum) {
    return selection;
  }
  return {...selection, productId};
}
