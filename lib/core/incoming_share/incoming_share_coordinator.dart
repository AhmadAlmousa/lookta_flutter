import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:share_handler/share_handler.dart';

import '../foundation/app_logger.dart';

/// Routes supported AliExpress text shares into the curator ingest journey.
class IncomingShareCoordinator {
  /// Creates an incoming-share coordinator.
  IncomingShareCoordinator(this._handler);

  final ShareHandlerPlatform _handler;
  StreamSubscription<SharedMedia>? _subscription;
  bool _started = false;

  static const _initialShareTimeout = Duration(milliseconds: 250);

  /// Starts handling the initial share and subsequent share events.
  Future<void> start(ValueChanged<Uri> onAliExpressUrl) async {
    if (_started) {
      return;
    }
    _started = true;
    try {
      final initialMedia = await _handler.getInitialSharedMedia().timeout(
        _initialShareTimeout,
        onTimeout: () => null,
      );
      _handle(initialMedia, onAliExpressUrl);
      await _handler.resetInitialSharedMedia().timeout(
        _initialShareTimeout,
        onTimeout: () {},
      );
      _subscription = _handler.sharedMediaStream.listen(
        (media) => _handle(media, onAliExpressUrl),
        onError: (Object error, StackTrace stackTrace) {
          _logFailure(error, stackTrace);
        },
      );
    } on Object catch (error, stackTrace) {
      _logFailure(error, stackTrace);
    }
  }

  /// Extracts the first safe AliExpress HTTPS URL from shared text.
  static Uri? extractAliExpressUri(String? content) {
    if (content == null || content.trim().isEmpty) {
      return null;
    }
    final candidates = RegExp(
      r"""https://[^\s<>"']+""",
    ).allMatches(content).map((match) => match.group(0)).whereType<String>();
    for (final candidate in candidates) {
      final normalized = candidate.replaceFirst(
        RegExp(r'[\]\[(){}،,.;:!?]+$'),
        '',
      );
      final uri = Uri.tryParse(normalized);
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.hasPort ||
          uri.userInfo.isNotEmpty) {
        continue;
      }
      final host = uri.host.toLowerCase();
      if (host == 'aliexpress.com' || host.endsWith('.aliexpress.com')) {
        return uri.replace(fragment: '');
      }
    }
    return null;
  }

  void _handle(SharedMedia? media, ValueChanged<Uri> onAliExpressUrl) {
    final uri = extractAliExpressUri(media?.content);
    if (uri != null) {
      onAliExpressUrl(uri);
    }
  }

  void _logFailure(Object error, StackTrace stackTrace) {
    AppLogger.error(
      name: 'lookta.incoming_share',
      message: 'Incoming share handling is unavailable.',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Stops listening for new share events.
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
