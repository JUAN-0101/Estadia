
import 'package:geolocator/geolocator.dart';

class UbicacionService {
  Future<Position> obtenerUbicacion() async {
    // Verificar que el GPS esté activado.
    final servicioActivo =
        await Geolocator.isLocationServiceEnabled();

    if (!servicioActivo) {
      throw Exception(
        'El GPS está desactivado. Actívalo para continuar.',
      );
    }

    // Verificar permisos de ubicación.
    LocationPermission permiso =
        await Geolocator.checkPermission();

    // Solicitar permiso si todavía no se ha concedido.
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();

      if (permiso == LocationPermission.denied) {
        throw Exception(
          'El permiso de ubicación fue denegado.',
        );
      }
    }

    // Verificar si el permiso fue bloqueado permanentemente.
    if (permiso == LocationPermission.deniedForever) {
      throw Exception(
        'Habilita el permiso de ubicación desde los ajustes.',
      );
    }

    // Obtener las coordenadas actuales del dispositivo.
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }
}
