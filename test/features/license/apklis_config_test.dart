import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/license/apklis_config.dart';

void main() {
  test('Apklis package id stays the prod listing, not the .dev suffix', () {
    expect(ApklisConfig.packageId, 'com.asddev.paga_aqui');
    expect(ApklisConfig.packageId, isNot(contains('.dev')));
  });

  test('skip-license stays off unless dart-define is set', () {
    expect(ApklisConfig.skipLicenseGate, isFalse);
  });
}
