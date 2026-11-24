import 'package:flutter/material.dart';
import '../models/reporte_models.dart';

class EstadoBadge extends StatelessWidget {
  final String estado;

  const EstadoBadge({super.key, required this.estado});

  Color _colorEstado() {
    switch (estado) {
      case EstadosReporte.enProceso:
        return Colors.purple;
      case EstadosReporte.reparado:
        return Colors.green;
      case EstadosReporte.pendiente:
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorEstado();
    return Chip(
      label: Text(
        estado,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
    );
  }
}
