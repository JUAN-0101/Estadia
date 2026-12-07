import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/reporte_models.dart';
import '../../providers/reporte_provider.dart';
import '../../widgets/estado_badge.dart';

class DetalleReporteScreen extends StatefulWidget {
  final ReporteModel reporte;

  const DetalleReporteScreen({super.key, required this.reporte});

  @override
  State<DetalleReporteScreen> createState() => _DetalleReporteScreenState();
}

class _DetalleReporteScreenState extends State<DetalleReporteScreen> {
  late String _estadoActual;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _estadoActual = widget.reporte.estado;
  }

  
Future<void> _guardarEstado(String nuevoEstado) async {
  if (_guardando || nuevoEstado == _estadoActual) return;

  setState(() => _guardando = true);

  final provider = context.read<ReporteProvider>();

  final actualizado = await provider.cambiarEstado(
    id: widget.reporte.id,
    nuevoEstado: nuevoEstado,
  );

  if (!mounted) return;

  setState(() {
    _guardando = false;

    if (actualizado) {
      _estadoActual = nuevoEstado;
    }
  });

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: actualizado
          ? Colors.green
          : Colors.red,
      content: Text(
        actualizado
            ? 'Estado actualizado a "$nuevoEstado"'
            : 'No se pudo actualizar el estado.',
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    final r = widget.reporte;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF156B85),
        foregroundColor: Colors.white,
        title: Text('Reporte ${r.folio}'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            r.folio,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          EstadoBadge(estado: _estadoActual),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Fecha: ${r.fechaTexto}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Text(
                        'Coordenadas: ${r.latitud.toStringAsFixed(5)}, ${r.longitud.toStringAsFixed(5)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const Divider(height: 28),
                      const Text(
                        'Descripción',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(r.descripcion),
                      const SizedBox(height: 20),
                      if (r.fotoUrl != null && r.fotoUrl!.isNotEmpty) ...[
                        const Text(
                          'Evidencia fotográfica',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            r.fotoUrl!,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Text(
                              'No se pudo cargar la imagen adjunta.',
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      const Text(
                        'Actualizar estado',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        children: EstadosReporte.todos.map((estado) {
                          final seleccionado = _estadoActual == estado;
                          return ChoiceChip(
                            label: Text(estado),
                            selected: seleccionado,
                            onSelected: _guardando
                                ? null
                                : (_) => _guardarEstado(estado),
                          );
                        }).toList(),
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
