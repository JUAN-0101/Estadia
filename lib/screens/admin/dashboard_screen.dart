import 'mapa_maestro_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/reporte_models.dart';
import '../../providers/reporte_provider.dart';
import 'detalle_reporte_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String busqueda = '';
  String filtro = 'Todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReporteProvider>().cargarReportes();
    });
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReporteProvider>();
    final reportes = provider.reportes;

    final reportesFiltrados = reportes.where((reporte) {
      final ubicacion =
          '${reporte.latitud.toStringAsFixed(4)}, ${reporte.longitud.toStringAsFixed(4)}';
      final coincideBusqueda =
          reporte.id.toLowerCase().contains(busqueda.toLowerCase()) ||
          reporte.descripcion.toLowerCase().contains(busqueda.toLowerCase()) ||
          ubicacion.toLowerCase().contains(busqueda.toLowerCase());

      final coincideEstado = filtro == 'Todos' || reporte.estado == filtro;

      return coincideBusqueda && coincideEstado;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF156B85),
        foregroundColor: Colors.white,
        title: const Text('AquaAlerta | Administración'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapaMaestroScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ReporteProvider>().cargarReportes(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<ReporteProvider>().logoutAdmin();
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Panel de control',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gestión de reportes de fugas de agua - Pénjamo',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 25),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  tarjetaResumen(
                    'Total de reportes',
                    reportes.length,
                    Colors.blue,
                    Icons.assignment,
                  ),
                  tarjetaResumen(
                    'Pendientes',
                    contarEstado(reportes, 'Pendiente'),
                    Colors.orange,
                    Icons.pending_actions,
                  ),
                  tarjetaResumen(
                    'En proceso',
                    contarEstado(reportes, 'En proceso'),
                    Colors.purple,
                    Icons.build,
                  ),
                  tarjetaResumen(
                    'Reparados',
                    contarEstado(reportes, 'Reparado'),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reportes registrados',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: 280,
                            child: TextField(
                              decoration: const InputDecoration(
                                labelText: 'Buscar reporte',
                                prefixIcon: Icon(Icons.search),
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (valor) =>
                                  setState(() => busqueda = valor),
                            ),
                          ),
                          DropdownButton<String>(
                            value: filtro,
                            items:
                                const [
                                      'Todos',
                                      'Pendiente',
                                      'En proceso',
                                      'Reparado',
                                    ]
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (valor) {
                              if (valor != null) setState(() => filtro = valor);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (provider.cargando && reportes.isEmpty)
                        const Center(child: CircularProgressIndicator())
                      else if (reportesFiltrados.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No se encontraron reportes.'),
                        )
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Folio')),
                              DataColumn(label: Text('Descripción')),
                              DataColumn(label: Text('Ubicación')),
                              DataColumn(label: Text('Fecha')),
                              DataColumn(label: Text('Estado')),
                              DataColumn(label: Text('Cambiar estado')),
                              DataColumn(label: Text('Detalles')),
                            ],
                            rows: reportesFiltrados.map((reporte) {
                              return DataRow(
                                cells: [
                                  DataCell(Text(reporte.id)),
                                  DataCell(Text(reporte.descripcion)),
                                  DataCell(
                                    Text(
                                      '${reporte.latitud.toStringAsFixed(4)}, ${reporte.longitud.toStringAsFixed(4)}',
                                    ),
                                  ),
                                  DataCell(
                                    Text(_formatearFecha(reporte.fecha)),
                                  ),
                                  DataCell(Chip(label: Text(reporte.estado))),
                                  DataCell(
                                    PopupMenuButton<String>(
                                      onSelected: (nuevo) async {
                                        if (nuevo == reporte.estado) return;

                                        final actualizado = await context
                                            .read<ReporteProvider>()
                                            .cambiarEstado(
                                              id: reporte.id,
                                              nuevoEstado: nuevo,
                                            );
                                        if (!context.mounted) return;

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            backgroundColor: actualizado
                                                ? Colors.green
                                                : Colors.red,
                                            content: Text(
                                              actualizado
                                                  ? 'Estado actualizado correctamnte'
                                                  : 'No se pudo actualizar el estado.',
                                            ),
                                          ),
                                        );
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'Pendiente',
                                          child: Text('Pendiente'),
                                        ),
                                        PopupMenuItem(
                                          value: 'En proceso',
                                          child: Text('En proceso'),
                                        ),
                                        PopupMenuItem(
                                          value: 'Reparado',
                                          child: Text('Reparado'),
                                        ),
                                      ],
                                      child: const Chip(label: Text('Editar')),
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(Icons.visibility),
                                      tooltip: 'Ver detalles',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DetalleReporteScreen(
                                                  reporte: reporte,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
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

  int contarEstado(List<ReporteModel> lista, String estado) =>
      lista.where((r) => r.estado == estado).length;

  Widget tarjetaResumen(
    String titulo,
    int cantidad,
    Color color,
    IconData icono,
  ) {
    return SizedBox(
      width: 225,
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, color: color, size: 30),
              const SizedBox(height: 12),
              Text(
                '$cantidad',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(titulo),
            ],
          ),
        ),
      ),
    );
  }
}
