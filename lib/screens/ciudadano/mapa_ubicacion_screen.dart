import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../config/maps_config.dart';
import '../../widgets/custom_map_pin.dart';
import 'evidencia_screen.dart';

class MapaUbicacionScreen extends StatefulWidget {
  const MapaUbicacionScreen({super.key});

  @override
  State<MapaUbicacionScreen> createState() => _MapaUbicacionScreenState();
}

class _MapaUbicacionScreenState extends State<MapaUbicacionScreen> {
  LatLng _puntoSeleccionado = MapsConfig.centroPenjamo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF156B85),
        foregroundColor: Colors.white,
        title: const Text('Selecciona la ubicación'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _puntoSeleccionado,
              initialZoom: MapsConfig.zoomInicial,
              onTap: (_, punto) {
                setState(() => _puntoSeleccionado = punto);
              },
            ),
            children: [
              MapsConfig.capaBase(),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _puntoSeleccionado,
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
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Toca el mapa para mover el pin\nLat: ${_puntoSeleccionado.latitude.toStringAsFixed(5)}, Lng: ${_puntoSeleccionado.longitude.toStringAsFixed(5)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF156B85),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.check),
              label: const Text('Confirmar ubicación'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EvidenciaScreen(
                      latitud: _puntoSeleccionado.latitude,
                      longitud: _puntoSeleccionado.longitude,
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
