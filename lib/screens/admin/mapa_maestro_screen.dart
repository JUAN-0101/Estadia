import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../config/maps_config.dart';
import '../../providers/reporte_provider.dart';
import '../../widgets/custom_map_pin.dart';
import 'detalle_reporte_screen.dart';

class MapaMaestroScreen extends StatelessWidget {
  const MapaMaestroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reportes = context.watch<ReporteProvider>().reportes;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF156B85),
        foregroundColor: Colors.white,
        title: const Text('Mapa maestro de fugas'),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: MapsConfig.centroPenjamo,
          initialZoom: MapsConfig.zoomInicial,
        ),
        children: [
          MapsConfig.capaBase(),
          MarkerLayer(
            markers: reportes.map((reporte) {
              return Marker(
                point: LatLng(reporte.latitud, reporte.longitud),
                width: 44,
                height: 44,
                child: CustomMapPin(
                  estado: reporte.estado,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleReporteScreen(reporte: reporte),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
          MapsConfig.atribucion(),
        ],
      ),
    );
  }
}
