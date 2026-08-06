import 'dart:async';

import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Measures how long a named operation takes, when a build collects timings.
///
/// Only two operations are traced, and both were chosen because a regression
/// in them is invisible from the interface: startup restoration, which runs
/// before the first frame, and the outbound affiliate call, which is the one
/// path where a slow response costs the product money rather than patience.
///
/// A trace carries a name and a duration and nothing else. No product,
/// account, query, or destination is attached, so a timing cannot identify a
/// shopper or leak what they were looking at.
abstract interface class PerformanceTracer {
  /// Runs [action], recording how long it took under [name].
  ///
  /// The result and any error pass through untouched: a tracer must never
  /// change what the traced code returns or throws.
  Future<T> trace<T>(String name, Future<T> Function() action);
}

/// Measures nothing, for tests and builds without a performance service.
class NoopPerformanceTracer implements PerformanceTracer {
  /// Creates the inert tracer.
  const NoopPerformanceTracer();

  @override
  Future<T> trace<T>(String name, Future<T> Function() action) => action();
}

/// Records durations as Firebase Performance custom traces.
class FirebasePerformanceTracer implements PerformanceTracer {
  /// Creates a tracer over a [start] function returning a started trace.
  const FirebasePerformanceTracer(this._start);

  /// Creates a tracer over the Firebase Performance instance of this build.
  factory FirebasePerformanceTracer.forFirebase() {
    return FirebasePerformanceTracer((name) async {
      final trace = FirebasePerformance.instance.newTrace(name);
      await trace.start();
      return trace.stop;
    });
  }

  /// Starts a trace and returns the function that ends it.
  final Future<Future<void> Function()> Function(String name) _start;

  @override
  Future<T> trace<T>(String name, Future<T> Function() action) async {
    final Future<void> Function() stop;
    try {
      stop = await _start(name);
    } on Object {
      // A measurement that cannot start is not a reason to skip the work.
      return action();
    }
    try {
      return await action();
    } finally {
      unawaited(stop().catchError((Object _) {}));
    }
  }
}

/// Provides the tracer this build measures with.
///
/// Overridden at the root when a build has Firebase configured; every other
/// build, including every test, keeps the inert tracer.
final performanceTracerProvider = Provider<PerformanceTracer>(
  (ref) => const NoopPerformanceTracer(),
);
