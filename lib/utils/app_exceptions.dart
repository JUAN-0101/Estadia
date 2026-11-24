import 'package:firebase_auth/firebase_auth.dart';

class AppException implements Exception {
  final String mensaje;
  const AppException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Convierte cualquier error en un mensaje entendible para el usuario.
String mensajeDeError(Object e) {
  if (e is AppException) return e.mensaje;
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Correo o contraseña incorrectos.';
      case 'invalid-email':
        return 'El correo no es válido.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde.';
      case 'network-request-failed':
        return 'Sin conexión a internet.';
      default:
        return 'No se pudo iniciar sesión (${e.code}).';
    }
  }
  return 'Ocurrió un error inesperado: $e';
}
