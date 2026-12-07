
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../config/maps_config.dart';
import '../../services/ubicacion_service.dart';
import '../../widgets/custom_map_pin.dart';
import 'evidencia_screen.dart';

class MapaUbicacionScreen extends StatefulWidget {
  const MapaUbicacionScreen({super.key});

  @override
  State<MapaUbicacionScreen> createState() =>
      _MapaUbicacionScreenState();
}

class _MapaUbicacionScreenState
    extends State<MapaUbicacionScreen> {
  final MapController _mapController = MapController();
  final UbicacionService _ubicacionService =
      UbicacionService();

  LatLng? _puntoSeleccionado;
  bool _cargando = false;

  Future<void> _obtenerUbicacion() async {
    if (!mounted || _cargando) return;

    setState(() => _cargando = true);

    try {
      final posicion =
          await _ubicacionService.obtenerUbicacion();

      if (!mounted) return;

      final punto = LatLng(
        posicion.latitude,
        posicion.longitude,
      );

      setState(() {
        _puntoSeleccionado = punto;
      });

      _mapController.move(punto, 17);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${e.toString().replaceFirst("Exception: ", "")}'
            '\nTambién puedes seleccionar la ubicación manualmente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final punto = _puntoSeleccionado;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF156B85),
        foregroundColor: Colors.white,
        title: const Text('Selecciona la ubicación'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: MapsConfig.centroPenjamo,
              initialZoom: MapsConfig.zoomInicial,
              onMapReady: () {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _obtenerUbicacion(),
                );
              },
              onTap: (_, punto) {
                if (_cargando) return;

                setState(() {
                  _puntoSeleccionado = punto;
                });
              },
            ),
            children: [
              MapsConfig.capaBase(),
              MarkerLayer(
                markers: [
                  if (punto != null)
                    Marker(
                      point: punto,
                      width: 44,
                      height: 44,
                      child: const CustomMapPin(),
                    ),
                ],
              ),
              MapsConfig.atribucion(),
            ],
          ),

          // Información de la ubicación.
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _cargando
                      ? 'Obteniendo ubicación GPS...'
                      : punto == null
                          ? 'Selecciona la ubicación en el mapa'
                          : 'Toca el mapa para mover el pin\n'
                              'Lat: ${punto.latitude.toStringAsFixed(5)}\n'
                              'Lng: ${punto.longitude.toStringAsFixed(5)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ),

          // Botón para volver a obtener la ubicación GPS.
          Positioned(
            bottom: 95,
            right: 24,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF156B85),
              tooltip: 'Mi ubicación',
              onPressed: _cargando
                  ? null
                  : _obtenerUbicacion,
              child: _cargando
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),

          // Confirmar la ubicación de la fuga.
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF156B85),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
              icon: const Icon(Icons.check),
              label: const Text('Confirmar ubicación'),
              onPressed: _cargando || punto == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EvidenciaScreen(
                            latitud: punto.latitude,
                            longitud: punto.longitude,
                          ),
                        ),
                      );
                    },
            ),
          ),
        ],
      ),
    );
  }
}
