import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/reporte_provider.dart';
import 'confirmacion_screen.dart';

class EvidenciaScreen extends StatefulWidget {
  final double latitud;
  final double longitud;

  const EvidenciaScreen({
    super.key,
    this.latitud = 20.4316,
    this.longitud = -101.7204,
  });

  @override
  State<EvidenciaScreen> createState() => _EvidenciaScreenState();
}

class _EvidenciaScreenState extends State<EvidenciaScreen> {
  final TextEditingController _descripcionController = TextEditingController();

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final descripcion = _descripcionController.text.trim();
    if (descripcion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe una descripción de la fuga')),
      );
      return;
    }

    final provider = context.read<ReporteProvider>();
    final folio = await provider.enviarReporte(
      latitud: widget.latitud,
      longitud: widget.longitud,
      descripcion: descripcion,
      foto: null,
    );

    if (!mounted) return;

    if (folio != null) {
      _descripcionController.clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ConfirmacionScreen(folio: folio)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Error al enviar el reporte')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<ReporteProvider>().cargando;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF156B85),
        foregroundColor: Colors.white,
        title: const Text('AquaAlerta | Nuevo reporte'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Detalles de la fuga',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Coordenadas: ${widget.latitud.toStringAsFixed(4)}, ${widget.longitud.toStringAsFixed(4)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _descripcionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Descripción de la fuga',
                          hintText: 'Ej. Fuga en tubería sobre la calle...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF156B85),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: cargando ? null : _enviar,
                        child: cargando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Enviar reporte'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
