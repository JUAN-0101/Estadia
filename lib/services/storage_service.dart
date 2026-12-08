import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class StorageService {
  static const String _cloudName = 'lqy0vfjm';
  static const String _uploadPreset = 'aqua_alerta';

  Future<String> subirFoto({
    required File archivo,
    required String reporteId,
  }) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = 'aqua_alerta/reportes'
      ..fields['public_id'] = 'reporte_$reporteId'
      ..files.add(await http.MultipartFile.fromPath('file', archivo.path));

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode == 200 ||
        streamedResponse.statusCode == 201) {
      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      final url = data['secure_url'] as String?;
      if (url == null || url.isEmpty) {
        throw Exception('Cloudinary no devolvió secure_url.');
      }
      return url;
    }

    throw Exception(
      'Error al subir imagen (${streamedResponse.statusCode}): $responseBody',
    );
  }
}
