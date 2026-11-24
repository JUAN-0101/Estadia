import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Configuración del mapa (OpenStreetMap, no requiere API key).
class MapsConfig {
  static const LatLng centroPenjamo = LatLng(20.4316, -101.7204);
  static const double zoomInicial = 14;

  static const String tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Debe coincidir con el applicationId de Android.
  static const String userAgentPackage = 'com.example.app_prueba';

  static TileLayer capaBase() =>
      TileLayer(urlTemplate: tileUrl, userAgentPackageName: userAgentPackage);

  /// OpenStreetMap exige mostrar su atribución.
  static Widget atribucion() => RichAttributionWidget(
    attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
  );
}
