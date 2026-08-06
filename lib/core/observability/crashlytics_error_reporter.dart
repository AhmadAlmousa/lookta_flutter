import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'diagnostic_redaction.dart';
import 'error_reporter.dart';

/// Sends a redacted failure to a crash service.
typedef CrashRecorder =
    Future<void> Function(
      Object error,
      StackTrace stackTrace, {
      String? reason,
      bool fatal,
    });

/// Reports failures to Firebase Crashlytics.
///
/// The reporter is deliberately constructed over a function rather than over
/// `FirebaseCrashlytics` itself: the redaction that runs before the call is
/// the part worth testing, and a test cannot instantiate a Firebase plugin.
///
/// **No account identifier is ever attached.** `setUserIdentifier` is not
/// called anywhere in this application, so a report names a subsystem and a
/// failure and never a person.
class CrashlyticsErrorReporter implements ErrorReporter {
  /// Creates a reporter over a [record] sink.
  const CrashlyticsErrorReporter(this._record);

  /// Creates a reporter over the Crashlytics instance of this build.
  factory CrashlyticsErrorReporter.forFirebase() {
    return CrashlyticsErrorReporter(FirebaseCrashlytics.instance.recordError);
  }

  final CrashRecorder _record;

  @override
  void recordError({
    required String name,
    required RedactedError error,
    required String message,
    required StackTrace stackTrace,
    required bool fatal,
  }) {
    // Crashlytics delivery is asynchronous and best effort; a failure to
    // report must never surface to a shopper or replace the original error.
    unawaited(
      _record(
        error,
        stackTrace,
        reason: '$name: $message',
        fatal: fatal,
      ).catchError((Object _) {}),
    );
  }
}
