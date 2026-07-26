import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/affiliate_link_contract.dart';
import '../../../core/transport/edge_function_error.dart';

/// Asks the backend for an approved outbound AliExpress destination.
///
/// The application never constructs an affiliate URL: the server generates,
/// validates, and records every outbound destination.
abstract interface class AffiliateLinkRepository {
  /// Generates or reuses a destination and records the click idempotently.
  Future<AffiliateLinkResponse> generate(AffiliateLinkRequest request);
}

/// Supabase implementation of the outbound affiliate boundary.
class SupabaseAffiliateLinkRepository implements AffiliateLinkRepository {
  /// Creates a repository over an initialized Supabase client.
  const SupabaseAffiliateLinkRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AffiliateLinkResponse> generate(AffiliateLinkRequest request) async {
    try {
      final response = await _client.functions.invoke(
        'affiliate-link',
        body: request.toJson(),
      );
      return AffiliateLinkResponse.fromJson(response.data);
    } on FunctionException catch (error) {
      throw edgeFunctionFailure(
        error,
        'The AliExpress link could not be opened.',
      );
    }
  }
}
