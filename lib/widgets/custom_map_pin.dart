import 'package:flutter/material.dart';
import '../models/reporte_models.dart';

class CustomMapPin extends StatelessWidget {
  final String estado;
  final VoidCallback? onTap;

  const CustomMapPin({
    super.key,
    this.estado = EstadosReporte.pendiente,
    this.onTap,
  });

  Color _colorPorEstado() {
    switch (estado) {
      case EstadosReporte.enProceso:
        return Colors.purple;
      case EstadosReporte.reparado:
        return Colors.green;
      case EstadosReporte.pendiente:
      default:
        return const Color(0xFFD93025);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorPorEstado();
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.water_drop, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}
