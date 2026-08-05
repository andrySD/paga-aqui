import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/models/geo_point/geo_point.dart';
import 'package:paga_aqui/data/repositories/geo_points/geo_points_repository.dart';

part 'map_bloc.freezed.dart';
part 'map_event.dart';
part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(this._repository) : super(const MapState()) {
    on<_MapEventStarted>(_onStarted);
    on<_MapEventMapTapped>(_onMapTapped);
    on<_MapEventTileErrorReported>(_onTileErrorReported);
    on<_MapEventRetryPressed>(_onRetryPressed);
    on<_MapEventMapReady>(_onMapReady);
  }

  final GeoPointsRepository _repository;

  Future<void> _onStarted(
    _MapEventStarted event,
    Emitter<MapState> emit,
  ) async {
    emit(state.copyWith(isLoadingPoints: true, loadError: false));
    try {
      final points = await _repository.fetchAll();
      emit(
        state.copyWith(
          points: points,
          isLoadingPoints: false,
          loadError: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingPoints: false,
          loadError: true,
        ),
      );
    }
  }

  Future<void> _onMapTapped(
    _MapEventMapTapped event,
    Emitter<MapState> emit,
  ) async {
    emit(state.copyWith(isSavingPoint: true, saveError: false));
    try {
      final point = await _repository.insert(
        lat: event.lat,
        lng: event.lng,
      );
      emit(
        state.copyWith(
          points: [...state.points, point],
          isSavingPoint: false,
          saveError: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isSavingPoint: false,
          saveError: true,
        ),
      );
    }
  }

  void _onTileErrorReported(
    _MapEventTileErrorReported event,
    Emitter<MapState> emit,
  ) {
    if (state.tileError) return;
    emit(state.copyWith(tileError: true));
  }

  void _onRetryPressed(
    _MapEventRetryPressed event,
    Emitter<MapState> emit,
  ) {
    emit(
      state.copyWith(
        tileError: false,
        tileLayerKey: state.tileLayerKey + 1,
        loadError: false,
        saveError: false,
      ),
    );
    add(const MapEvent.started());
  }

  void _onMapReady(
    _MapEventMapReady event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(mapReady: true));
  }
}
