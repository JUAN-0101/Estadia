import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/reporte_models.dart';
import '../../widgets/paso_indicador.dart';

class ConfirmacionScreen extends StatelessWidget {
  final String folio;
  final double? latitud;
  final double? longitud;
  final bool tieneFoto;

  const ConfirmacionScreen({
    super.key,
    required this.folio,
    this.latitud,
    this.longitud,
    this.tieneFoto = false,
  });

  @override
  Widget build(BuildContext context) {
    final folioFormateado = ReporteModel.folioDe(folio);
    final ahora = DateTime.now();
    final fechaTexto =
        '${ahora.day.toString().padLeft(2, '0')}/'
        '${ahora.month.toString().padLeft(2, '0')}/${ahora.year} '
        '${ahora.hour.toString().padLeft(2, '0')}:'
        '${ahora.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmación'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const PasoIndicador(pasoActual: 3),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 64,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '¡Reporte enviado!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Gracias por ayudar a cuidar el agua en Pénjamo. Tu reporte quedó registrado con el folio:',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F7FA),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF156B85)
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SelectableText(
                                  folioFormateado,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                    color: Color(0xFF156B85),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(
                                    Icons.copy,
                                    size: 20,
                                    color: Color(0xFF156B85),
                                  ),
                                  tooltip: 'Copiar folio',
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: folioFormateado),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Folio copiado al portapapeles',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FBFD),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              children: [
                                _DatoResumen(
                                  icono: Icons.schedule,
                                  etiqueta: 'Fecha y hora',
                                  valor: fechaTexto,
                                ),
                                if (latitud != null && longitud != null) ...[
                                  const SizedBox(height: 8),
                                  _DatoResumen(
                                    icono: Icons.location_on_outlined,
                                    etiqueta: 'Coordenadas',
                                    valor:
                                        '${latitud!.toStringAsFixed(4)}, '
                                        '${longitud!.toStringAsFixed(4)}',
                                  ),
                                ],
                                const SizedBox(height: 8),
                                _DatoResumen(
                                  icono: Icons.photo_outlined,
                                  etiqueta: 'Evidencia',
                                  valor: tieneFoto
                                      ? 'Con fotografía adjunta'
                                      : 'Solo descripción',
                                ),
                                const SizedBox(height: 8),
                                const _DatoResumen(
                                  icono: Icons.flag_outlined,
                                  etiqueta: 'Estado',
                                  valor: 'Pendiente de revisión',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.home_outlined),
                              label: const Text('Volver al inicio'),
                              onPressed: () {
                                Navigator.of(
                                  context,
                                ).popUntil((route) => route.isFirst);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatoResumen extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;

  const _DatoResumen({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 17, color: const Color(0xFF156B85)),
        const SizedBox(width: 8),
        Text(
          '$etiqueta: ',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
