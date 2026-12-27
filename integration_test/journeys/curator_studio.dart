import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:material_ui/material_ui.dart';

import '../harness/app_harness.dart';

/// Phase 7 exit check: a curator turns a URL into a draft, edits it, is
/// refused a premature submission, submits, is rejected, repairs, resubmits —
/// and the source evidence survives all of it.
void main() {
  const curator = 'curator@lookta.test';
  const sourceProductId = '1005001';

  Future<AppHarness> asCurator(WidgetTester tester) async {
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(curator, 'correct horse battery')
      ..restoreSession(app.auth.userFor(curator));
    app.account.roles[curator] = AccountRole.curator;
    app.aliIngest.addSource(productId: sourceProductId);
    await app.restart();
    return app;
  }

  /// Walks the new-product form from a pasted URL to an open editor.
  ///
  /// Returns the identifier of the draft the server created, read from the
  /// repository rather than from the route, so the assertions that follow are
  /// about the row and not about what the URL bar happens to say.
  Future<String> createDraft(WidgetTester tester, AppHarness app) async {
    await app.openDeepLink('/curator/new?url=$_sourceUrl');

    await tester.tap(find.text(_fetchSource));
    await app.settle();
    expect(find.text(_sourcePreview), findsOneWidget);

    // The category is the one decision this form requires. Opening the menu
    // and taking its last entry keeps the journey independent of which
    // fixture categories exist and what they are called.
    final dropdown = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(dropdown.first);
    await app.settle();
    await tester.tap(dropdown.first);
    await app.settle();
    await tester.tap(
      find.byType(DropdownMenuItem<String>).last,
      warnIfMissed: false,
    );
    await app.settle();

    await tester.tap(find.text(_createDraft));
    await app.settle();

    return app.curator.products.single['id']! as String;
  }

  testWidgets('a shared URL becomes a draft with its source evidence intact', (
    tester,
  ) async {
    final app = await asCurator(tester);

    final draftId = await createDraft(tester, app);

    // The draft is the server's, created in one call, and the editor opened
    // on it rather than on a client-side sketch of it.
    check(app.curator.mutations).contains('create:$draftId');
    // The expressive section jump and the section itself share this label.
    expect(find.text(_sourceEvidence), findsNWidgets(2));

    // What the provider said is on the row, unedited: this is the evidence
    // every later assertion is checking has survived.
    final draft = app.curator.products.single;
    check(draft['ali_product_id']).equals(sourceProductId);
    check(draft['source_url']).equals(_sourceUrl);
  });

  testWidgets('submission is refused until the editorial fields are written', (
    tester,
  ) async {
    final app = await asCurator(tester);
    await createDraft(tester, app);

    // A fresh draft carries the provider's facts and none of the curator's
    // judgement, so two of the four blockers apply and the control is
    // disabled rather than offered and then refused. The other two are
    // already satisfied: the import brought a gallery, and the fixture
    // category has no specification template to leave unanswered.
    await tester.ensureVisible(find.text(_submitForReview));
    await app.settle();
    expect(find.textContaining(_blockerDescription), findsOneWidget);
    expect(find.textContaining(_blockerReason), findsOneWidget);
    check(_submitEnabled(tester)).isFalse;

    await _write(tester, app, _descriptionLabel, 'وصف عربي حقيقي.');
    await _write(tester, app, _reasonLabel, 'اخترناه لأن جودته تفوق سعره.');

    // Writing what the callout asked for is enough on its own: the curator
    // does not have to save, or touch anything else, before the editor
    // stops saying the fields are missing and offers the control.
    expect(find.textContaining(_blockerDescription), findsNothing);
    expect(find.textContaining(_blockerReason), findsNothing);
    check(_submitEnabled(tester)).isTrue;

    await _submit(tester, app);

    check(app.curator.products.single['status']).equals('pending');
    check(
      app.curator.products.single['description_ar'],
    ).equals('وصف عربي حقيقي.');
  });

  testWidgets('a returned product is repaired and resubmitted', (tester) async {
    final app = await asCurator(tester);
    final draftId = await createDraft(tester, app);

    await _write(tester, app, _descriptionLabel, 'وصف عربي حقيقي.');
    await _write(tester, app, _reasonLabel, 'اخترناه لأن جودته تفوق سعره.');
    await _submit(tester, app);

    // Only a reviewer can return a product, so this is `set_product_status`
    // and not something the studio can do to itself; the curator meets it on
    // their next visit, which is why the app is booted again around it.
    app.curator.rejectFromReview(draftId, _rejectionNote);
    await app.restart();
    await app.openDeepLink('/curator/edit/$draftId');

    // The product is editable again and says why it came back — in the
    // callout the curator has to read, and in the revision the return was
    // recorded as, which is why the note is on screen twice.
    expect(find.text(_administratorFeedback), findsOneWidget);
    expect(find.textContaining(_rejectionNote), findsWidgets);

    await _write(tester, app, _descriptionLabel, _repairedDescription);
    await _submit(tester, app);

    // Two submissions of the same row, the second carrying the repair, and
    // the rejection no longer applying to it.
    check(
      app.curator.mutations.where((each) => each == 'submit:$draftId'),
    ).length.equals(2);
    final product = app.curator.products.single;
    check(product['status']).equals('pending');
    check(product['rejection_note']).isNull;
    check(product['description_ar']).equals(_repairedDescription);

    // The point of the whole journey: nothing the curator or the reviewer did
    // touched what the provider said this product is.
    check(product['ali_product_id']).equals(sourceProductId);
    check(product['source_url']).equals(_sourceUrl);
  });
}

const _sourceUrl = 'https://www.aliexpress.com/item/1005001.html';
const _rejectionNote = 'الوصف عام أكثر مما ينبغي.';
const _repairedDescription = 'وصف يعالج ملاحظة المشرف بتفصيل الخامة.';

// The app is Arabic-first and the journey does not override the locale, so it
// drives the copy a curator actually sees. The administrator journeys navigate
// by hardcoded English destination labels and never had to face this.
const _fetchSource = 'جلب المصدر';
const _sourcePreview = 'معاينة المصدر';
const _createDraft = 'أنشئ المسودة';
const _sourceEvidence = 'أدلة المصدر';
const _blockerDescription = 'أضف وصفاً بالعربية.';
const _blockerReason = 'أضف المبرّر التحريري بالعربية.';
const _descriptionLabel = 'الوصف (بالعربية)';
const _reasonLabel = 'لماذا دخل المختارات (بالعربية)';
const _submitForReview = 'أرسل للمراجعة';
const _submitAnywayTitle = 'إرسال رغم هذه الملاحظات؟';
const _submitAnyway = 'إرسال على أي حال';
const _pendingReview = 'بانتظار المراجعة';
const _administratorFeedback = 'ملاحظات المشرف';

/// Whether the editor is currently offering to submit.
///
/// The filled half of the floating dock: submitting is the action that ends
/// the editing session, so it carries the emphasis and saving a draft does not.
bool _submitEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(
          find.widgetWithText(FilledButton, _submitForReview),
        )
        .onPressed !=
    null;

/// Types into one labelled editor field.
Future<void> _write(
  WidgetTester tester,
  AppHarness app,
  String label,
  String text,
) async {
  final field = find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await app.settle();
}

/// Submits the open draft and confirms the quality warnings it carries.
///
/// This draft has no tags and no non-Arabic copy, which the server accepts and
/// a reviewer would rather it had not. That is the difference between a
/// warning and a blocker, and the reason submitting takes a second tap here
/// instead of being refused.
///
/// Success is read from where the curator ends up, not from the confirmation
/// notice: the notice is a four-second `SnackBar` and settling the navigation
/// outlives it.
///
/// **A successful submission closes the editor**, which is the whole of field
/// report item 4: a submitted product is no longer its curator's to write, so
/// staying on it left the curator holding a form whose Save had quietly
/// stopped working. Leaving is therefore the assertion, and the product's own
/// list is where it lands. This journey asserted the opposite until 10 August
/// 2026 — that the editor stayed open and said it was locked — and had been
/// failing since the fix shipped on the 7th.
Future<void> _submit(WidgetTester tester, AppHarness app) async {
  await tester.ensureVisible(find.text(_submitForReview));
  await app.settle();
  await tester.tap(find.text(_submitForReview));
  await app.settle();

  expect(find.text(_submitAnywayTitle), findsOneWidget);
  await tester.tap(find.text(_submitAnyway));
  await app.settle();

  expect(find.text(_submitForReview), findsNothing);
  expect(find.text(_sourceEvidence), findsNothing);
  expect(find.text(_pendingReview), findsWidgets);
}
