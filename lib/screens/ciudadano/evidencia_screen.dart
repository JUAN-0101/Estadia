import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/reporte_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/paso_indicador.dart';
import 'confirmacion_screen.dart';

class EvidenciaScreen extends StatefulWidget {
  final double latitud;
  final double longitud;

  const EvidenciaScreen({
    super.key,
    required this.latitud,
    required this.longitud,
  });

  @override
  State<EvidenciaScreen> createState() => _EvidenciaScreenState();
}

class _EvidenciaScreenState extends State<EvidenciaScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descripcionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _fotoSeleccionada;

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto(ImageSource origen) async {
    try {
      final XFile? archivo = await _picker.pickImage(
        source: origen,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (archivo == null || !mounted) return;
      setState(() => _fotoSeleccionada = File(archivo.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo obtener la imagen: $e')),
      );
    }
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ReporteProvider>();
    final idCreado = await provider.enviarReporte(
      latitud: widget.latitud,
      longitud: widget.longitud,
      descripcion: _descripcionController.text.trim(),
      foto: _fotoSeleccionada,
    );

    if (!mounted) return;

    if (idCreado != null) {
      _descripcionController.clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ConfirmacionScreen(folio: idCreado)),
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
      appBar: AppBar(
        title: const Text('Evidencia de la fuga'),
      ),
      body: Column(
        children: [
          const PasoIndicador(pasoActual: 2),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Detalles de la fuga',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Ubicación: ${widget.latitud.toStringAsFixed(5)}, '
                                    '${widget.longitud.toStringAsFixed(5)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Fotografía (opcional, recomendada)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (_fotoSeleccionada != null) ...[
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        _fotoSeleccionada!,
                                        height: 210,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: CircleAvatar(
                                        backgroundColor: Colors.black54,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          tooltip: 'Quitar foto',
                                          onPressed: cargando
                                              ? null
                                              : () => setState(
                                                    () => _fotoSeleccionada = null,
                                                  ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ] else
                                Container(
                                  height: 130,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F7FA),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_a_photo_outlined,
                                        size: 36,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Agrega una foto para ubicar mejor la fuga',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.camera_alt_outlined),
                                      label: const Text('Tomar foto'),
                                      onPressed: cargando
                                          ? null
                                          : () => _seleccionarFoto(
                                                ImageSource.camera,
                                              ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(
                                        Icons.photo_library_outlined,
                                      ),
                                      label: const Text('Galería'),
                                      onPressed: cargando
                                          ? null
                                          : () => _seleccionarFoto(
                                                ImageSource.gallery,
                                              ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _descripcionController,
                                maxLines: 4,
                                validator: Validators.validarDescripcion,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: const InputDecoration(
                                  labelText: 'Descripción de la fuga',
                                  hintText:
                                      'Ej. Fuga en tubería principal frente al número 45, esquina con...',
                                  alignLabelWithHint: true,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: cargando ? null : _enviar,
                                icon: cargando
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.send),
                                label: Text(
                                  cargando ? 'Enviando...' : 'Enviar reporte',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
