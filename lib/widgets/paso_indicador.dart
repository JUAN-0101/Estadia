import 'package:flutter/material.dart';

class PasoIndicador extends StatelessWidget {
  final int pasoActual;

  const PasoIndicador({super.key, required this.pasoActual});

  static const _pasos = ['Ubicación', 'Evidencia', 'Confirmación'];
  static const _colorPrimario = Color(0xFF156B85);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: List.generate(_pasos.length * 2 - 1, (index) {
          if (index.isOdd) {
            final pasoPrevio = (index ~/ 2) + 1;
            final completado = pasoPrevio < pasoActual;
            return Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: completado ? _colorPrimario : Colors.grey.shade300,
              ),
            );
          }

          final numeroPaso = (index ~/ 2) + 1;
          final completado = numeroPaso < pasoActual;
          final activo = numeroPaso == pasoActual;

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: completado || activo
                    ? _colorPrimario
                    : Colors.grey.shade300,
                child: completado
                    ? const Icon(Icons.check, size: 15, color: Colors.white)
                    : Text(
                        '$numeroPaso',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: activo ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
              ),
              const SizedBox(width: 6),
              Text(
                _pasos[numeroPaso - 1],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: activo ? FontWeight.bold : FontWeight.w500,
                  color: activo || completado
                      ? _colorPrimario
                      : Colors.grey.shade600,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
