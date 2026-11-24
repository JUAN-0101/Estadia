class Validators {
  static String? validarDescripcion(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return 'Escribe una descripción de la fuga.';
    }
    if (texto.length < 8) {
      return 'La descripción debe tener al menos 8 caracteres.';
    }
    return null;
  }

  static String? validarCorreo(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return 'Ingresa tu correo.';
    }
    if (!texto.contains('@') || !texto.contains('.')) {
      return 'Ingresa un correo válido.';
    }
    return null;
  }

  static String? validarPassword(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) {
      return 'Ingresa tu contraseña.';
    }
    if (texto.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    return null;
  }
}
