import 'package:flutter/material.dart';
import 'package:paga_aqui/features/map/presentation/place_form_sheet.dart';

/// Legacy name for [PlaceFormSheet.showCreate].
class CreatePlaceSheet {
  const CreatePlaceSheet._();

  static Future<void> show(
    BuildContext context, {
    required double lat,
    required double lng,
  }) =>
      PlaceFormSheet.showCreate(context, lat: lat, lng: lng);
}
