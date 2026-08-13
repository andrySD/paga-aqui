import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';

part 'theme_cubit.freezed.dart';
part 'theme_state.dart';

/// App-wide theme override. A null override follows the system brightness.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._cache) : super(ThemeState(overrideMode: _cache.read()));

  final ThemeLocalCache _cache;

  Future<void> toggle({required Brightness currentBrightness}) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;

    try {
      await _cache.write(next);
    } catch (_) {
      return;
    }

    if (isClosed) return;
    emit(state.copyWith(overrideMode: next));
  }
}
