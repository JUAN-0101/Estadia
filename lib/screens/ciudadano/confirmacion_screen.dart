import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/reporte_models.dart';
import '../../widgets/paso_indicador.dart';

class ConfirmacionScreen extends StatelessWidget {
  final String folio;

  const ConfirmacionScreen({super.key, required this.folio});

  @override
  Widget build(BuildContext context) {
    final folioFormateado = ReporteModel.folioDe(folio);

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
                      padding: const EdgeInsets.all(28),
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
                              size: 68,
                            ),
                          ),
                          const SizedBox(height: 18),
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
                          const SizedBox(height: 26),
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
