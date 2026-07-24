import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/ali_ingest_contract.dart';

/// Reads a validated AliExpress source preview without exposing transport to UI.
abstract interface class AliIngestRepository {
  /// Validates [sourceUrl] through the server and returns bounded source facts.
  Future<AliIngestResponse> preview(String sourceUrl);
}

/// Supabase implementation of the curator source-preview boundary.
class SupabaseAliIngestRepository implements AliIngestRepository {
  /// Creates a repository using the initialized Supabase client.
  const SupabaseAliIngestRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AliIngestResponse> preview(String sourceUrl) async {
    final response = await _client.functions.invoke(
      'ali-ingest',
      body: {'url': sourceUrl},
    );
    final data = response.data;
    if (data is Map<Object?, Object?> &&
        data['error'] is Map<Object?, Object?>) {
      final error = data['error'] as Map<Object?, Object?>;
      throw AliIngestException(
        error['message'] is String
            ? error['message'] as String
            : 'Source preview failed.',
      );
    }
    try {
      return AliIngestResponse.fromJson(data);
    } on FormatException {
      throw const AliIngestException(
        'The backend returned an invalid preview.',
      );
    }
  }
}

/// A safe error surfaced by the curator ingest flow.
class AliIngestException implements Exception {
  /// Creates an ingest exception.
  const AliIngestException(this.message);

  /// User-safe failure description.
  final String message;

  @override
  String toString() => message;
}
