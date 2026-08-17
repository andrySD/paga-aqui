import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/env/app_flavor.dart';

void main() {
  test('maps dev and prod to their env files', () {
    expect(parseAppFlavor('dev').envFileName, '.env.dev');
    expect(parseAppFlavor('prod').envFileName, '.env.prod');
  });

  test('does not map prod onto the dev env file', () {
    expect(parseAppFlavor('prod').envFileName, isNot('.env.dev'));
    expect(parseAppFlavor('prod'), isNot(AppFlavor.dev));
  });

  test('accepts mixed case and surrounding whitespace', () {
    expect(parseAppFlavor(' DEV '), AppFlavor.dev);
    expect(parseAppFlavor('Prod'), AppFlavor.prod);
  });

  test('rejects an unknown flavor instead of defaulting to dev', () {
    expect(() => parseAppFlavor('staging'), throwsStateError);
    expect(
      () => parseAppFlavor('staging'),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('Unknown FLAVOR'),
        ),
      ),
    );
  });

  test('rejects empty or whitespace-only flavor', () {
    expect(() => parseAppFlavor(''), throwsStateError);
    expect(() => parseAppFlavor('   '), throwsStateError);
  });
}
