/// A user-safe failure exposed by application and domain boundaries.
sealed class AppFailure {
  const AppFailure({required this.code, this.cause});

  /// Stable identifier used to select localized presentation copy.
  final String code;

  /// Optional internal cause that must never be rendered directly to users.
  final Object? cause;
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({super.cause}) : super(code: 'unexpected');
}
