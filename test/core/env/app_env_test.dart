import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/env/app_env.dart';

void main() {
  const source = '.env.dev';

  test('reads required keys and optional Google client id', () {
    final env = AppEnv.fromMap(const {
      'SUPABASE_URL': 'https://example.supabase.co',
      'SUPABASE_ANON_KEY': 'anon-key',
      'GOOGLE_WEB_CLIENT_ID': 'web-client.apps.googleusercontent.com',
    }, source: source);

    expect(env.supabaseUrl, 'https://example.supabase.co');
    expect(env.supabaseAnonKey, 'anon-key');
    expect(env.googleWebClientId, 'web-client.apps.googleusercontent.com');
  });

  test('trims surrounding whitespace on keys', () {
    final env = AppEnv.fromMap(const {
      'SUPABASE_URL': '  https://example.supabase.co  ',
      'SUPABASE_ANON_KEY': '  anon-key  ',
      'GOOGLE_WEB_CLIENT_ID': '  web-id  ',
    }, source: source);

    expect(env.supabaseUrl, 'https://example.supabase.co');
    expect(env.supabaseAnonKey, 'anon-key');
    expect(env.googleWebClientId, 'web-id');
  });

  test('allows an empty Google client id', () {
    final env = AppEnv.fromMap(const {
      'SUPABASE_URL': 'https://example.supabase.co',
      'SUPABASE_ANON_KEY': 'anon-key',
    }, source: source);

    expect(env.googleWebClientId, isEmpty);
  });

  test('throws when SUPABASE_URL is missing', () {
    expect(
      () => AppEnv.fromMap(const {
        'SUPABASE_ANON_KEY': 'anon-key',
      }, source: source),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          allOf(contains('SUPABASE_URL'), contains(source)),
        ),
      ),
    );
  });

  test('throws when SUPABASE_ANON_KEY is whitespace-only', () {
    expect(
      () => AppEnv.fromMap(const {
        'SUPABASE_URL': 'https://example.supabase.co',
        'SUPABASE_ANON_KEY': '   ',
      }, source: source),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('.env.dev'),
        ),
      ),
    );
  });

  test('does not treat an empty URL as a usable backend', () {
    expect(
      () => AppEnv.fromMap(const {
        'SUPABASE_URL': '',
        'SUPABASE_ANON_KEY': 'anon-key',
      }, source: '.env.prod'),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('.env.prod'),
        ),
      ),
    );
  });

  test('appcastUrl is derived from supabaseUrl', () {
    final env = AppEnv.fromMap(const {
      'SUPABASE_URL': 'https://example.supabase.co',
      'SUPABASE_ANON_KEY': 'anon-key',
    }, source: source);

    expect(
      env.appcastUrl,
      startsWith(
        'https://example.supabase.co/storage/v1/object/public/app-public/appcast.xml?v=',
      ),
    );
  });

  test('appcastUrl strips trailing slash on supabaseUrl', () {
    final env = AppEnv.fromMap(const {
      'SUPABASE_URL': 'https://example.supabase.co/',
      'SUPABASE_ANON_KEY': 'anon-key',
    }, source: source);

    expect(
      env.appcastUrl,
      startsWith(
        'https://example.supabase.co/storage/v1/object/public/app-public/appcast.xml?v=',
      ),
    );
  });
}
