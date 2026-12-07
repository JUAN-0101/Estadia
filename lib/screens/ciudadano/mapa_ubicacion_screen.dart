import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../config/maps_config.dart';
import '../../services/ubicacion_service.dart';
import '../../utils/app_routes.dart';
import '../../widgets/custom_map_pin.dart';
import '../../widgets/paso_indicador.dart';
import 'evidencia_screen.dart';

class MapaUbicacionScreen extends StatefulWidget {
  const MapaUbicacionScreen({super.key});

  @override
  State<MapaUbicacionScreen> createState() => _MapaUbicacionScreenState();
}

class _MapaUbicacionScreenState extends State<MapaUbicacionScreen> {
  final MapController _mapController = MapController();
  final UbicacionService _ubicacionService = UbicacionService();

  LatLng? _puntoSeleccionado;
  bool _cargando = false;

  Future<void> _obtenerUbicacion() async {
    if (!mounted || _cargando) return;

    setState(() => _cargando = true);

    try {
      final posicion = await _ubicacionService.obtenerUbicacion();
      if (!mounted) return;

      final punto = LatLng(posicion.latitude, posicion.longitude);
      setState(() => _puntoSeleccionado = punto);
      _mapController.move(punto, 17);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${e.toString().replaceFirst("Exception: ", "")}\n'
            'También puedes tocar el mapa para elegir la ubicación manualmente.',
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
        title: const Text('Selecciona la ubicación'),
      ),
      body: Column(
        children: [
          const PasoIndicador(pasoActual: 1),
          Expanded(
            child: Stack(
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
                    onTap: (_, puntoTap) {
                      if (_cargando) return;
                      setState(() => _puntoSeleccionado = puntoTap);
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
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _cargando
                                ? Icons.gps_not_fixed
                                : punto == null
                                    ? Icons.touch_app_outlined
                                    : Icons.location_on,
                            color: const Color(0xFF156B85),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _cargando
                                      ? 'Obteniendo ubicación GPS...'
                                      : punto == null
                                          ? 'Toca el mapa para marcar la fuga'
                                          : 'Toca el mapa si deseas mover el pin',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (punto != null && !_cargando)
                                  Text(
                                    'Lat: ${punto.latitude.toStringAsFixed(5)}, '
                                    'Lng: ${punto.longitude.toStringAsFixed(5)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 92,
                  right: 20,
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF156B85),
                    tooltip: 'Mi ubicación',
                    onPressed: _cargando ? null : _obtenerUbicacion,
                    child: _cargando
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Confirmar ubicación'),
                    onPressed: _cargando || punto == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              AppRoutes.suave(
                                EvidenciaScreen(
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
          ),
        ],
      ),
    );
  }
}
