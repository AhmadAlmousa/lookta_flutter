import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

void main() {
  group('submission warnings', () {
    test('a complete draft carries none', () {
      final warnings = submissionWarnings(
        tagCount: 2,
        imageCount: 4,
        translationCount: 1,
      );

      check(warnings).isEmpty();
    });

    test('each thin draft names its own reason', () {
      check(
        submissionWarnings(tagCount: 0, imageCount: 4, translationCount: 1),
      ).deepEquals(<SubmissionWarning>[SubmissionWarning.noTags]);
      check(
        submissionWarnings(tagCount: 2, imageCount: 1, translationCount: 1),
      ).deepEquals(<SubmissionWarning>[SubmissionWarning.singleImage]);
      check(
        submissionWarnings(tagCount: 2, imageCount: 4, translationCount: 0),
      ).deepEquals(<SubmissionWarning>[SubmissionWarning.noTranslation]);
    });

    test('an empty gallery is a blocker, so it is not warned about twice', () {
      // Zero images is `SubmissionBlocker.heroImage`; warning about it here
      // as well would show the same problem as both an obstacle and advice.
      final warnings = submissionWarnings(
        tagCount: 2,
        imageCount: 0,
        translationCount: 1,
      );

      check(warnings).not((it) => it.contains(SubmissionWarning.singleImage));
    });
  });
}
