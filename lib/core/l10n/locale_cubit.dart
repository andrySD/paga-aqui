import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';

part 'locale_cubit.freezed.dart';
part 'locale_state.dart';

/// App-wide locale override. A null override follows the device locale.
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._cache) : super(LocaleState(overrideLocale: _cache.read()));

  final LocaleLocalCache _cache;

  Future<void> toggle({required Locale currentLocale}) async {
    final effective = state.overrideLocale ?? currentLocale;
    final next = effective.languageCode == 'es'
        ? const Locale('en')
        : const Locale('es');

    try {
      await _cache.write(next);
    } catch (_) {
      return;
    }

    if (isClosed) return;
    emit(state.copyWith(overrideLocale: next));
  }
}
