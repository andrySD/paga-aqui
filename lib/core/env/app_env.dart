/// Supabase / Google keys loaded from a flavor env file.
final class AppEnv {
  const AppEnv({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.googleWebClientId,
  });

  /// Public Storage path for the Sparkle Appcast used by `upgrader`.
  static const appcastObjectPath = 'app-public/appcast.xml';

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String googleWebClientId;

  /// `{SUPABASE_URL}/storage/v1/object/public/app-public/appcast.xml`
  ///
  /// Appends a short-lived cache-buster so Cloudflare/public Storage HITs do not
  /// keep serving a stale Appcast after we republish.
  String get appcastUrl {
    final base = supabaseUrl.endsWith('/')
        ? supabaseUrl.substring(0, supabaseUrl.length - 1)
        : supabaseUrl;
    final path = '$base/storage/v1/object/public/$appcastObjectPath';
    final bust = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 30000;
    return '$path?v=$bust';
  }

  /// Reads keys from [env] (typically `dotenv.env`).
  ///
  /// [source] is the file name used in the error (e.g. `.env.dev`).
  /// Empty or whitespace-only `SUPABASE_URL` / `SUPABASE_ANON_KEY` fail.
  /// `GOOGLE_WEB_CLIENT_ID` may be empty (Google sign-in is not required to
  /// open the map).
  factory AppEnv.fromMap(Map<String, String> env, {required String source}) {
    final supabaseUrl = env['SUPABASE_URL']?.trim() ?? '';
    final supabaseAnonKey = env['SUPABASE_ANON_KEY']?.trim() ?? '';
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY in $source. '
        'See README.md for the expected values.',
      );
    }
    return AppEnv(
      supabaseUrl: supabaseUrl,
      supabaseAnonKey: supabaseAnonKey,
      googleWebClientId: env['GOOGLE_WEB_CLIENT_ID']?.trim() ?? '',
    );
  }
}
