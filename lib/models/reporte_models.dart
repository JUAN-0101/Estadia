import 'package:cloud_firestore/cloud_firestore.dart';

class EstadosReporte {
  static const String pendiente = 'Pendiente';
  static const String enProceso = 'En proceso';
  static const String reparado = 'Reparado';

  static const List<String> todos = [pendiente, enProceso, reparado];
}

class ReporteModel {
  final String id;
  final double latitud;
  final double longitud;
  final String? fotoUrl;
  final String descripcion;
  final String estado;
  final DateTime fecha;

  ReporteModel({
    required this.id,
    required this.latitud,
    required this.longitud,
    this.fotoUrl,
    required this.descripcion,
    required this.estado,
    required this.fecha,
  });

  /// Folio corto y legible a partir del id de Firestore.
  static String folioDe(String id) =>
      id.length >= 6 ? 'AA-${id.substring(0, 6).toUpperCase()}' : id;

  String get folio => folioDe(id);

  String get fechaTexto {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    return '$d/$m/${fecha.year}';
  }

  Map<String, dynamic> toMap() {
    return {
      'latitud': latitud,
      'longitud': longitud,
      'fotoUrl': fotoUrl,
      'descripcion': descripcion,
      'estado': estado,
      'fecha': Timestamp.fromDate(fecha),
    };
  }

  factory ReporteModel.fromMap(String id, Map<String, dynamic> map) {
    return ReporteModel(
      id: id,
      latitud: (map['latitud'] as num).toDouble(),
      longitud: (map['longitud'] as num).toDouble(),
      fotoUrl: map['fotoUrl'] as String?,
      descripcion: map['descripcion'] ?? '',
      estado: map['estado'] ?? EstadosReporte.pendiente,
      fecha: map['fecha'] is Timestamp
          ? (map['fecha'] as Timestamp).toDate()
          : DateTime.tryParse(map['fecha']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
