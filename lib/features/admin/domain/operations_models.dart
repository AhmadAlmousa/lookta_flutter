/// Administrator operations models: broadcasts and interface settings.
library;

/// Who a broadcast reaches.
enum BroadcastAudience {
  /// Every account.
  everyone('everyone'),

  /// Accounts whose role is shopper.
  shoppers('shoppers'),

  /// Accounts whose role is curator.
  curators('curators');

  const BroadcastAudience(this.wireName);

  /// Value stored in `notification_campaigns.audience`.
  final String wireName;

  /// Reads a server value, defaulting to the narrowest audience.
  ///
  /// An unrecognized audience is shown as `curators` rather than `everyone`,
  /// so a future value can never be misread as reaching more people.
  static BroadcastAudience fromWire(Object? value) =>
      BroadcastAudience.values
          .where((audience) => audience.wireName == value)
          .firstOrNull ??
      BroadcastAudience.curators;
}

/// How a broadcast is delivered.
enum BroadcastDelivery {
  /// Notification inbox only.
  inApp('in_app'),

  /// Device notification only.
  device('device'),

  /// Both.
  both('both');

  const BroadcastDelivery(this.wireName);

  /// Value stored in `public.delivery_mode`.
  final String wireName;

  /// Reads a server value, defaulting to the least intrusive delivery.
  static BroadcastDelivery fromWire(Object? value) =>
      BroadcastDelivery.values
          .where((delivery) => delivery.wireName == value)
          .firstOrNull ??
      BroadcastDelivery.inApp;
}

/// Dispatch state of a queued broadcast.
enum BroadcastStatus {
  /// Waiting for the dispatcher.
  queued('queued'),

  /// Being dispatched.
  running('running'),

  /// Delivered.
  succeeded('succeeded'),

  /// Dispatch failed.
  failed('failed'),

  /// A state this build does not recognize.
  unknown('');

  const BroadcastStatus(this.wireName);

  /// Value stored in `public.queue_status`.
  final String wireName;

  /// Reads a server value without failing on an unrecognized state.
  static BroadcastStatus fromWire(Object? value) =>
      BroadcastStatus.values
          .where((status) => status.wireName == value)
          .firstOrNull ??
      BroadcastStatus.unknown;
}

/// One broadcast notification.
class Broadcast {
  /// Creates a broadcast.
  const Broadcast({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.delivery,
    required this.status,
    required this.createdAt,
    this.internalPath,
    this.recipientCount,
    this.sentAt,
  });

  /// Reads a `notification_campaigns` row.
  factory Broadcast.fromRow(Map<String, Object?> row) {
    return Broadcast(
      id: row['id']! as String,
      title: row['title'] as String? ?? '',
      body: row['body'] as String? ?? '',
      internalPath: row['internal_path'] as String?,
      audience: BroadcastAudience.fromWire(row['audience']),
      delivery: BroadcastDelivery.fromWire(row['delivery']),
      status: BroadcastStatus.fromWire(row['status']),
      recipientCount: (row['recipient_count'] as num?)?.toInt(),
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      sentAt: DateTime.tryParse(row['sent_at'] as String? ?? '')?.toLocal(),
    );
  }

  /// Broadcast identifier.
  final String id;

  /// Notification title.
  final String title;

  /// Notification body.
  final String body;

  /// Internal destination the notification opens, when it has one.
  final String? internalPath;

  /// Who it reaches.
  final BroadcastAudience audience;

  /// How it is delivered.
  final BroadcastDelivery delivery;

  /// Dispatch state.
  final BroadcastStatus status;

  /// Accounts it reached, once dispatch reported.
  final int? recipientCount;

  /// When it was composed.
  final DateTime createdAt;

  /// When the dispatcher sent it.
  final DateTime? sentAt;
}

/// Whether [value] is an internal path a notification may open.
///
/// Mirrors `private.is_internal_path`, which stays the authority. Checking here
/// too means an external destination is refused before it is ever stored.
bool isInternalPath(String value) {
  if (!value.startsWith('/') || value.startsWith('//')) return false;
  if (value.contains('..')) return false;
  return RegExp(r'^/[a-z0-9/_?=&%.-]*$').hasMatch(value);
}

/// Interface and localization settings, which are one row.
class InterfaceSettings {
  /// Creates the settings row.
  const InterfaceSettings({
    required this.supportedLanguages,
    required this.defaultLanguage,
    required this.defaultTheme,
    required this.savedSearchDigestHours,
    this.updatedAt,
  });

  /// Reads the `app_settings` singleton row.
  factory InterfaceSettings.fromRow(Map<String, Object?> row) {
    final languages = row['supported_languages'];
    return InterfaceSettings(
      supportedLanguages: languages is List<Object?>
          ? List.unmodifiable(languages.whereType<String>())
          : const <String>['ar'],
      defaultLanguage: row['default_language'] as String? ?? 'ar',
      defaultTheme: row['default_theme'] as String? ?? 'system',
      savedSearchDigestHours:
          (row['saved_search_default_digest_hours'] as num?)?.toInt() ?? 24,
      updatedAt: DateTime.tryParse(
        row['updated_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  /// Languages the catalogue and editors offer.
  final List<String> supportedLanguages;

  /// Language used when a reader states no preference.
  final String defaultLanguage;

  /// One of `system`, `light`, or `dark`.
  final String defaultTheme;

  /// Hours between saved-search digests, from 1 to 168.
  final int savedSearchDigestHours;

  /// When an administrator last saved.
  final DateTime? updatedAt;

  /// Appearance values the server accepts.
  static const themes = ['system', 'light', 'dark'];

  /// Whether this combination satisfies the row's own check constraints.
  ///
  /// Removing a language never deletes stored translations; it only stops the
  /// editors offering it, which is why an unsupported default is the only
  /// combination refused here.
  bool get isValid =>
      supportedLanguages.isNotEmpty &&
      supportedLanguages.contains(defaultLanguage) &&
      themes.contains(defaultTheme) &&
      savedSearchDigestHours >= 1 &&
      savedSearchDigestHours <= 168;

  /// Copies these settings with individual fields replaced.
  InterfaceSettings copyWith({
    List<String>? supportedLanguages,
    String? defaultLanguage,
    String? defaultTheme,
    int? savedSearchDigestHours,
  }) => InterfaceSettings(
    supportedLanguages: supportedLanguages ?? this.supportedLanguages,
    defaultLanguage: defaultLanguage ?? this.defaultLanguage,
    defaultTheme: defaultTheme ?? this.defaultTheme,
    savedSearchDigestHours:
        savedSearchDigestHours ?? this.savedSearchDigestHours,
    updatedAt: updatedAt,
  );

  /// The patch `app_settings` accepts.
  Map<String, Object?> toPatch() => <String, Object?>{
    'supported_languages': supportedLanguages,
    'default_language': defaultLanguage,
    'default_theme': defaultTheme,
    'saved_search_default_digest_hours': savedSearchDigestHours,
  };
}

/// Whether a provider application is authorized, and for how much longer.
///
/// Read from `provider_grant_status`, which deliberately cannot return the
/// token itself: an administrator needs to know that a connection exists and
/// when it dies, never what it is.
class ProviderGrant {
  /// Creates a grant status row.
  const ProviderGrant({
    required this.kind,
    required this.name,
    required this.isConnected,
    this.credentialKind = 'oauth',
    this.modelName,
    this.account,
    this.accessExpiresAt,
    this.refreshExpiresAt,
  });

  /// Reads one row of the status function.
  factory ProviderGrant.fromRow(Map<String, Object?> row) {
    DateTime? time(String key) {
      final value = row[key];
      return value is String ? DateTime.tryParse(value)?.toLocal() : null;
    }

    return ProviderGrant(
      kind: row['provider_kind'] as String? ?? '',
      name: row['provider_name'] as String? ?? '',
      isConnected: row['is_connected'] as bool? ?? false,
      credentialKind: row['credential_kind'] as String? ?? 'oauth',
      modelName: row['model_name'] as String?,
      account: row['connected_account'] as String?,
      accessExpiresAt: time('access_expires_at'),
      refreshExpiresAt: time('refresh_expires_at'),
    );
  }

  /// Stable provider identifier, such as `aliexpress_ds`.
  final String kind;

  /// Human-readable provider name.
  final String name;

  /// Whether a stored authorization exists.
  final bool isConnected;

  /// How the credential is obtained: `oauth` or `api_key`.
  ///
  /// The two are restored differently — a code is exchanged, a key is
  /// pasted — so this decides which surface offers the provider, not merely
  /// how it is described.
  final String credentialKind;

  /// Model this provider is routed to, when one is chosen.
  final String? modelName;

  /// Provider-side account the authorization belongs to.
  final String? account;

  /// When the access token stops working.
  final DateTime? accessExpiresAt;

  /// When the refresh token stops working, after which only a person can
  /// restore the connection.
  final DateTime? refreshExpiresAt;

  /// Whether the connection can no longer renew itself.
  ///
  /// The refresh deadline is the one that matters: an expired access token
  /// renews on the next call, an expired refresh token cannot.
  bool get needsReconnect =>
      isConnected &&
      refreshExpiresAt != null &&
      !refreshExpiresAt!.isAfter(DateTime.now());

  /// How long until only a person can restore this, or null when unknown.
  ///
  /// Negative once the deadline has passed, so a caller can distinguish "gone"
  /// from "going" without a second comparison.
  Duration? get timeToReconnect => refreshExpiresAt?.difference(DateTime.now());

  /// Whether this connection is close enough to death to say so unprompted.
  ///
  /// A day, matching `process_provider_grant_alerts`. The console home is the
  /// screen an administrator actually opens, so this is where the warning has
  /// to appear — the inbox alert fired correctly in July and nobody read it.
  bool get isExpiringSoon =>
      isConnected &&
      timeToReconnect != null &&
      timeToReconnect! < const Duration(hours: 24);

  /// Whether this provider is configured with a pasted key rather than a
  /// granted authorization.
  bool get usesApiKey => credentialKind == 'api_key';
}
