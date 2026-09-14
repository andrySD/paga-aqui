import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/features/contact/bloc/contact_message_bloc.dart';

class _FakeRepository implements ContactMessageRepository {
  Object? error;
  Completer<void>? delay;
  final calls =
      <
        ({
          String message,
          String phone,
          String email,
          ContactMessageSource source,
        })
      >[];

  @override
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required ContactMessageSource source,
  }) async {
    calls.add((message: message, phone: phone, email: email, source: source));
    if (delay != null) await delay!.future;
    if (error case final error?) throw error;
  }
}

ContactMessageBloc _bloc(_FakeRepository repository) {
  return ContactMessageBloc(
    repository: repository,
    source: ContactMessageSource.license,
  );
}

void main() {
  test('canSubmit requires a trimmed message only', () async {
    final bloc = _bloc(_FakeRepository());
    addTearDown(bloc.close);

    expect(bloc.state.canSubmit, isFalse);

    bloc.add(const ContactMessageEvent.messageChanged('  help  '));
    final withMessage = await bloc.stream.firstWhere(
      (state) => state.message == '  help  ',
    );
    expect(withMessage.canSubmit, isTrue);
  });

  test('phone-only submit succeeds and keeps the draft', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('Paywall stuck'))
      ..add(const ContactMessageEvent.phoneChanged('  +5351111111  '));
    await bloc.stream.firstWhere((state) => state.canSubmit);

    bloc.add(const ContactMessageEvent.submitted());
    final success = await bloc.stream.firstWhere((state) => state.didSucceed);

    expect(success.isSubmitting, isFalse);
    expect(success.message, 'Paywall stuck');
    expect(success.phone, '  +5351111111  ');
    expect(repository.calls, hasLength(1));
    expect(repository.calls.single.source, ContactMessageSource.license);
    expect(repository.calls.single.phone, '  +5351111111  ');
    expect(repository.calls.single.email, '');
  });

  test('email-only submit succeeds', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('A suggestion'))
      ..add(const ContactMessageEvent.emailChanged('user@example.com'));
    await bloc.stream.firstWhere((state) => state.canSubmit);
    bloc.add(const ContactMessageEvent.submitted());
    await bloc.stream.firstWhere((state) => state.didSucceed);

    expect(repository.calls.single.email, 'user@example.com');
    expect(repository.calls.single.phone, '');
  });

  test('whitespace message cannot submit even with a phone', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('   '))
      ..add(const ContactMessageEvent.phoneChanged('+5351111111'));
    await bloc.stream.firstWhere((state) => state.phone.isNotEmpty);

    expect(bloc.state.canSubmit, isFalse);
    bloc.add(const ContactMessageEvent.submitted());
    await Future<void>.delayed(Duration.zero);
    expect(repository.calls, isEmpty);
    expect(bloc.state.didSucceed, isFalse);
  });

  test('message-only submit succeeds without phone or email', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ContactMessageEvent.messageChanged('Need help'));
    await bloc.stream.firstWhere((state) => state.canSubmit);
    bloc.add(const ContactMessageEvent.submitted());
    await bloc.stream.firstWhere((state) => state.didSucceed);

    expect(repository.calls, hasLength(1));
    expect(repository.calls.single.phone, '');
    expect(repository.calls.single.email, '');
  });

  test('double submit is ignored while in flight', () async {
    final delay = Completer<void>();
    final repository = _FakeRepository()..delay = delay;
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('Need help'))
      ..add(const ContactMessageEvent.emailChanged('user@example.com'));
    await bloc.stream.firstWhere((state) => state.canSubmit);

    bloc
      ..add(const ContactMessageEvent.submitted())
      ..add(const ContactMessageEvent.submitted());
    await bloc.stream.firstWhere((state) => state.isSubmitting);
    expect(repository.calls, hasLength(1));
    expect(bloc.state.canSubmit, isFalse);

    delay.complete();
    await bloc.stream.firstWhere((state) => state.didSucceed);
    expect(repository.calls, hasLength(1));
  });

  test('invalid email is rejected locally and never reaches the repo', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('g'))
      ..add(const ContactMessageEvent.phoneChanged('66666666'))
      ..add(const ContactMessageEvent.emailChanged('cc'));
    await bloc.stream.firstWhere((state) => state.email == 'cc');

    bloc.add(const ContactMessageEvent.submitted());
    final invalid = await bloc.stream.firstWhere((state) => state.emailInvalid);

    expect(invalid.phoneInvalid, isFalse);
    expect(invalid.isSubmitting, isFalse);
    expect(invalid.didSucceed, isFalse);
    expect(invalid.errorCode, isNull);
    expect(repository.calls, isEmpty);
  });

  test('seven-digit phone is rejected locally and never reaches the repo', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('g'))
      ..add(const ContactMessageEvent.phoneChanged('1234567'));
    await bloc.stream.firstWhere((state) => state.phone == '1234567');

    bloc.add(const ContactMessageEvent.submitted());
    final invalid = await bloc.stream.firstWhere((state) => state.phoneInvalid);

    expect(invalid.emailInvalid, isFalse);
    expect(invalid.isSubmitting, isFalse);
    expect(repository.calls, isEmpty);
  });

  test('invalid phone is rejected locally and never reaches the repo', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('g'))
      ..add(const ContactMessageEvent.phoneChanged('666666'))
      ..add(const ContactMessageEvent.emailChanged('user@example.com'));
    await bloc.stream.firstWhere((state) => state.phone == '666666');

    bloc.add(const ContactMessageEvent.submitted());
    final invalid = await bloc.stream.firstWhere((state) => state.phoneInvalid);

    expect(invalid.emailInvalid, isFalse);
    expect(invalid.isSubmitting, isFalse);
    expect(invalid.didSucceed, isFalse);
    expect(repository.calls, isEmpty);
  });

  test('license draft with short phone and fake email stays local', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('g'))
      ..add(const ContactMessageEvent.phoneChanged('666666'))
      ..add(const ContactMessageEvent.emailChanged('cc'));
    await bloc.stream.firstWhere((state) => state.email == 'cc');

    bloc.add(const ContactMessageEvent.submitted());
    final invalid = await bloc.stream.firstWhere(
      (state) => state.emailInvalid && state.phoneInvalid,
    );

    expect(invalid.isSubmitting, isFalse);
    expect(invalid.didSucceed, isFalse);
    expect(invalid.errorCode, isNull);
    expect(repository.calls, isEmpty);
  });

  test('empty follow-up fields stay valid on submit', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ContactMessageEvent.messageChanged('Need help'));
    await bloc.stream.firstWhere((state) => state.canSubmit);
    bloc.add(const ContactMessageEvent.submitted());
    await bloc.stream.firstWhere((state) => state.didSucceed);

    expect(bloc.state.emailInvalid, isFalse);
    expect(bloc.state.phoneInvalid, isFalse);
    expect(repository.calls, hasLength(1));
  });

  test('editing a field clears only that field error', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('g'))
      ..add(const ContactMessageEvent.phoneChanged('666666'))
      ..add(const ContactMessageEvent.emailChanged('cc'));
    await bloc.stream.firstWhere((state) => state.email == 'cc');
    bloc.add(const ContactMessageEvent.submitted());
    await bloc.stream.firstWhere(
      (state) => state.emailInvalid && state.phoneInvalid,
    );

    bloc.add(const ContactMessageEvent.emailChanged('user@example.com'));
    final clearedEmail = await bloc.stream.firstWhere(
      (state) => !state.emailInvalid,
    );
    expect(clearedEmail.phoneInvalid, isTrue);
    expect(repository.calls, isEmpty);
  });

  test('failure keeps the draft and surfaces the mapped code', () async {
    final repository = _FakeRepository()..error = AppError.networkFailed;
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    bloc
      ..add(const ContactMessageEvent.messageChanged('Need help'))
      ..add(const ContactMessageEvent.phoneChanged('+5351111111'));
    await bloc.stream.firstWhere((state) => state.canSubmit);
    bloc.add(const ContactMessageEvent.submitted());
    final failed = await bloc.stream.firstWhere(
      (state) => state.errorCode != null,
    );

    expect(failed.didSucceed, isFalse);
    expect(failed.isSubmitting, isFalse);
    expect(failed.errorCode, AppError.networkFailed.code);
    expect(failed.message, 'Need help');
    expect(failed.phone, '+5351111111');
  });
}
