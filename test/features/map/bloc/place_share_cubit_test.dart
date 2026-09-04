import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/share/app_share.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/features/map/bloc/place_share_cubit.dart';
import 'package:paga_aqui/l10n/app_localizations_en.dart';

Place _place() => Place(
  id: 'p1',
  title: 'Cafe La Habana',
  description: '',
  lat: 23.1,
  lng: -82.4,
  createdAt: DateTime.utc(2026),
  types: const [PlaceType.cafe, PlaceType.market],
);

class _FakeAppShare implements AppShare {
  AppShareResult result = AppShareResult.dismissed;
  Completer<AppShareResult>? pending;
  bool throwOnShare = false;
  final messages = <String>[];

  @override
  Future<AppShareResult> shareText(String text) {
    messages.add(text);
    if (throwOnShare) throw StateError('share failed');
    return pending?.future ?? Future.value(result);
  }
}

void main() {
  late _FakeAppShare appShare;
  late PlaceShareCubit cubit;

  setUp(() {
    appShare = _FakeAppShare();
    cubit = PlaceShareCubit(appShare);
  });

  tearDown(() => cubit.close());

  test('builds a localized payload and treats dismissal as silent', () async {
    await cubit.share(_place(), AppLocalizationsEn());

    expect(appShare.messages, hasLength(1));
    expect(appShare.messages.single, contains('Café, Market'));
    expect(appShare.messages.single, contains('23.1%2C-82.4'));
    expect(appShare.messages.single, endsWith('Shared from the Paga Aquí app'));
    expect(cubit.state, const PlaceShareState());
  });

  test('ignores a second share while the platform sheet is opening', () async {
    appShare.pending = Completer<AppShareResult>();

    final firstShare = cubit.share(_place(), AppLocalizationsEn());
    final secondShare = cubit.share(_place(), AppLocalizationsEn());

    expect(cubit.state.isSharing, isTrue);
    expect(appShare.messages, hasLength(1));

    appShare.pending!.complete(AppShareResult.success);
    await Future.wait([firstShare, secondShare]);

    expect(cubit.state, const PlaceShareState());
  });

  test('exposes unavailable result as a handled UI failure', () async {
    appShare.result = AppShareResult.unavailable;

    await cubit.share(_place(), AppLocalizationsEn());

    expect(cubit.state.isSharing, isFalse);
    expect(cubit.state.shareFailure, isTrue);

    cubit.shareFailureHandled();
    expect(cubit.state.shareFailure, isFalse);
  });

  test('converts plugin exceptions into a UI failure', () async {
    appShare.throwOnShare = true;

    await cubit.share(_place(), AppLocalizationsEn());

    expect(cubit.state.shareFailure, isTrue);
  });
}
