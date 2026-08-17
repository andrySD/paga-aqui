/// Compile-time app flavor. Android `productFlavors` are `dev` and `prod`.
enum AppFlavor {
  dev,
  prod;

  String get envFileName => '.env.$name';
}

/// Parses [raw] from `--dart-define=FLAVOR=...`.
///
/// Accepts `dev` / `prod` (any case, surrounding whitespace). Empty or unknown
/// values throw so a mistyped define cannot silently hit the wrong backend.
AppFlavor parseAppFlavor(String raw) {
  final value = raw.trim().toLowerCase();
  for (final flavor in AppFlavor.values) {
    if (flavor.name == value) return flavor;
  }
  throw StateError('Unknown FLAVOR "$raw". Use dev or prod.');
}

/// `FLAVOR` dart-define; defaults to [AppFlavor.dev].
AppFlavor currentAppFlavor() {
  return parseAppFlavor(
    const String.fromEnvironment('FLAVOR', defaultValue: 'dev'),
  );
}
