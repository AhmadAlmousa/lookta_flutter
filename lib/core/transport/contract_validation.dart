/// Shared validation primitives for JSON transport contracts.
final class ContractValidation {
  /// Reads a JSON object with string property names.
  static Map<String, Object?> object(Object? value, String fieldName) {
    if (value is! Map<Object?, Object?>) {
      throw FormatException('Expected "$fieldName" to be an object.');
    }
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw FormatException('Expected "$fieldName" keys to be strings.');
      }
      result[entry.key as String] = entry.value;
    }
    return result;
  }

  /// Ensures an object contains all required contract properties.
  static void requireFields(
    Map<String, Object?> json,
    Set<String> fieldNames,
    String contractName,
  ) {
    for (final fieldName in fieldNames) {
      if (!json.containsKey(fieldName)) {
        throw FormatException(
          'Missing required "$fieldName" in $contractName.',
        );
      }
    }
  }

  /// Rejects properties not declared by a closed contract object.
  static void rejectUnknownFields(
    Map<String, Object?> json,
    Set<String> fieldNames,
    String contractName,
  ) {
    for (final fieldName in json.keys) {
      if (!fieldNames.contains(fieldName)) {
        throw FormatException('Unexpected "$fieldName" in $contractName.');
      }
    }
  }

  /// Reads a required non-empty string property.
  static String requiredNonEmptyString(
    Map<String, Object?> json,
    String fieldName, {
    int? maximumLength,
  }) {
    final value = json[fieldName];
    if (value is! String || value.isEmpty) {
      throw FormatException('Expected "$fieldName" to be a non-empty string.');
    }
    if (maximumLength case final maximum? when value.length > maximum) {
      throw FormatException(
        'Expected "$fieldName" to be at most $maximum long.',
      );
    }
    return value;
  }

  /// Reads a required string property, including an intentionally empty value.
  static String requiredString(Map<String, Object?> json, String fieldName) {
    return switch (json[fieldName]) {
      final String value => value,
      _ => throw FormatException('Expected "$fieldName" to be a string.'),
    };
  }

  /// Reads a nullable string property.
  static String? nullableString(Map<String, Object?> json, String fieldName) {
    return switch (json[fieldName]) {
      null => null,
      final String value => value,
      _ => throw FormatException('Expected "$fieldName" to be a string.'),
    };
  }

  /// Reads a nullable finite number within the provided inclusive bounds.
  static double? nullableNumber(
    Map<String, Object?> json,
    String fieldName, {
    double? minimum,
    double? maximum,
  }) {
    return switch (json[fieldName]) {
      null => null,
      final num value when value.isFinite => _boundedNumber(
        value.toDouble(),
        fieldName,
        minimum: minimum,
        maximum: maximum,
      ),
      _ => throw FormatException('Expected "$fieldName" to be a number.'),
    };
  }

  /// Reads a nullable non-negative integer property.
  static int? nullableNonNegativeInteger(
    Map<String, Object?> json,
    String fieldName,
  ) {
    return switch (json[fieldName]) {
      null => null,
      final int value when value >= 0 => value,
      _ => throw FormatException(
        'Expected "$fieldName" to be a non-negative integer.',
      ),
    };
  }

  /// Reads a required boolean property.
  static bool requiredBoolean(Map<String, Object?> json, String fieldName) {
    return switch (json[fieldName]) {
      final bool value => value,
      _ => throw FormatException('Expected "$fieldName" to be a boolean.'),
    };
  }

  /// Reads an HTTPS URI property.
  static Uri requiredHttpsUri(Map<String, Object?> json, String fieldName) {
    final value = requiredNonEmptyString(json, fieldName);
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw FormatException('Expected "$fieldName" to be an HTTPS URI.');
    }
    return uri;
  }

  /// Reads a UUID string property.
  static String requiredUuid(Map<String, Object?> json, String fieldName) {
    final value = requiredNonEmptyString(json, fieldName);
    if (!_uuidPattern.hasMatch(value)) {
      throw FormatException('Expected "$fieldName" to be a UUID.');
    }
    return value;
  }

  /// Whether [value] is a well-formed UUID.
  ///
  /// Untrusted identifiers arriving from a URL are checked with this before
  /// they are attached to a request that requires one.
  static bool isUuid(String value) => _uuidPattern.hasMatch(value);

  /// Reads a required ISO-8601 timestamp.
  static DateTime requiredDateTime(
    Map<String, Object?> json,
    String fieldName,
  ) {
    final value = requiredNonEmptyString(json, fieldName);
    if (!_dateTimePattern.hasMatch(value)) {
      throw FormatException('Expected "$fieldName" to be an ISO timestamp.');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw FormatException('Expected "$fieldName" to be an ISO timestamp.');
    }
    return parsed;
  }

  /// Validates an uppercase ISO country code.
  static String countryCode(String value, String fieldName) {
    if (!_countryCodePattern.hasMatch(value)) {
      throw FormatException('Expected "$fieldName" to be an ISO country code.');
    }
    return value;
  }

  /// Validates an uppercase ISO currency code.
  static String currencyCode(String value, String fieldName) {
    if (!_currencyCodePattern.hasMatch(value)) {
      throw FormatException(
        'Expected "$fieldName" to be an ISO currency code.',
      );
    }
    return value;
  }

  static double _boundedNumber(
    double value,
    String fieldName, {
    double? minimum,
    double? maximum,
  }) {
    if (minimum case final lower? when value < lower) {
      throw FormatException('Expected "$fieldName" to be at least $lower.');
    }
    if (maximum case final upper? when value > upper) {
      throw FormatException('Expected "$fieldName" to be at most $upper.');
    }
    return value;
  }

  static final RegExp _countryCodePattern = RegExp(r'^[A-Z]{2}$');
  static final RegExp _currencyCodePattern = RegExp(r'^[A-Z]{3}$');
  static final RegExp _dateTimePattern = RegExp(r'^\d{4}-\d{2}-\d{2}T');
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}'
    r'-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}
