import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/contact/contact_message_validation.dart';

void main() {
  test('empty or whitespace email is valid because the field is optional', () {
    expect(isOptionalContactEmailValid(''), isTrue);
    expect(isOptionalContactEmailValid('   '), isTrue);
  });

  test('rejects a local-part without domain', () {
    expect(isOptionalContactEmailValid('cc'), isFalse);
    expect(isOptionalContactEmailValid('not-an-email'), isFalse);
    expect(isOptionalContactEmailValid('cc@x'), isFalse);
  });

  test('accepts a minimal local@domain.tld email', () {
    expect(isOptionalContactEmailValid('user@example.com'), isTrue);
    expect(isOptionalContactEmailValid('  a@b.c  '), isTrue);
  });

  test('rejects email longer than the RPC limit', () {
    final local = 'a' * 251;
    expect(isOptionalContactEmailValid('$local@x.y'), isFalse);
  });

  test('empty or whitespace phone is valid because the field is optional', () {
    expect(isOptionalContactPhoneValid(''), isTrue);
    expect(isOptionalContactPhoneValid('   '), isTrue);
  });

  test('rejects letters-only paste leftovers and short numbers', () {
    expect(isOptionalContactPhoneValid('abc'), isFalse);
    expect(isOptionalContactPhoneValid('666666'), isFalse);
    expect(isOptionalContactPhoneValid('1234567'), isFalse);
    expect(isOptionalContactPhoneValid('+1234567'), isFalse);
  });

  test('accepts 8–20 digits after stripping separators', () {
    expect(isOptionalContactPhoneValid('12345678'), isTrue);
    expect(isOptionalContactPhoneValid('+12345678'), isTrue);
    expect(isOptionalContactPhoneValid('  +5351111111  '), isTrue);
    expect(isOptionalContactPhoneValid('12345678901234567890'), isTrue);
    expect(isOptionalContactPhoneValid('123456789012345678901'), isFalse);
  });
}
