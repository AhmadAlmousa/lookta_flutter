/// What a reader has said they like. It stays on the phone.
class Taste {
  /// Creates a reader's taste.
  const Taste({
    this.interests = const {},
    this.passed = const [],
    this.personal = true,
  });

  /// Restores what [toJson] wrote.
  factory Taste.fromJson(Map<String, Object?> json) => Taste(
    interests: {...(json['interests'] as List<Object?>? ?? []).cast<String>()},
    passed: (json['passed'] as List<Object?>? ?? []).cast<String>(),
    personal: json['personal'] as bool? ?? true,
  );

  /// Chosen category identifiers.
  final Set<String> interests;

  /// Finds waved away in Surprise Me, newest first.
  final List<String> passed;

  /// Whether Lookta may order the "for you" finds.
  final bool personal;

  /// Produces a changed taste.
  Taste copyWith({
    Set<String>? interests,
    List<String>? passed,
    bool? personal,
  }) => Taste(
    interests: interests ?? this.interests,
    passed: passed ?? this.passed,
    personal: personal ?? this.personal,
  );

  /// Encodes the taste for the phone's preferences.
  Map<String, Object?> toJson() => {
    'interests': interests.toList(),
    'passed': passed,
    'personal': personal,
  };
}
