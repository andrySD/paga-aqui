String googleMapsSearchUrl({
  required double latitude,
  required double longitude,
}) {
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$latitude,$longitude',
  }).toString();
}

String formatPlaceShareMessage({
  required String title,
  required List<String> typeLabels,
  required double latitude,
  required double longitude,
  required String attribution,
}) {
  final placeSummary = [
    title,
    if (typeLabels.isNotEmpty) typeLabels.join(', '),
  ].join('\n');

  return [
    placeSummary,
    googleMapsSearchUrl(latitude: latitude, longitude: longitude),
    attribution,
  ].join('\n\n');
}
