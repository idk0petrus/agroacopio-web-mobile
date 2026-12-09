class Formato {
  Formato._();

  static String moneda(double valor) => '\$${valor.toStringAsFixed(2)}';

  static String kilos(double? valor) {
    if (valor == null) return '-';
    final entero = valor.truncateToDouble() == valor;
    return '${entero ? valor.toInt() : valor.toStringAsFixed(2)} kg';
  }

  static String fechaCorta(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final limpio = raw.length >= 10 ? raw.substring(0, 10) : raw;
    final p = limpio.split('-');
    if (p.length < 3) return limpio;
    return '${p[2]}/${p[1]}/${p[0]}';
  }

  static String fechaHora(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final limpio = raw.length >= 16 ? raw.substring(0, 16) : raw;
    final p = limpio.split('T');
    if (p.length < 2) return limpio;
    return '${p[0]} ${p[1]}';
  }

  static String isoSoloFecha(DateTime fecha) =>
      '${fecha.year.toString().padLeft(4, '0')}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';

  static String etiquetaDe(String estado) {
    switch (estado) {
      case 'anunciado': return 'Anunciado';
      case 'recibido': return 'Recibido';
      case 'en_control': return 'En control';
      case 'aceptado': return 'Aceptado';
      case 'rechazado': return 'Rechazado';
      case 'cancelado': return 'Cancelado';
      default: return estado;
    }
  }
}
