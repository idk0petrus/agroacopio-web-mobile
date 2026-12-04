import 'package:flutter/material.dart';

class AppTheme {
  static const Color verdeTierra = Color(0xFF2E7D32);
  static const Color verdeBosque = Color(0xFF1B5E20);
  static const Color naranjaSol = Color(0xFFF57C00);
  static const Color cremaAmanecer = Color(0xFFFEF9E7);
  static const Color pizarraNoche = Color(0xFF121212);

  static ThemeData get claro {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: verdeTierra,
        brightness: Brightness.light,
        surface: const Color(0xFFFFFFFF),
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F5F0),
      appBarTheme: const AppBarTheme(
        backgroundColor: verdeBosque,
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: verdeTierra, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: verdeTierra,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: naranjaSol,
        foregroundColor: Colors.white,
        elevation: 8,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: verdeBosque,
        unselectedItemColor: Color(0xFF888888),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: verdeBosque),
        headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: verdeBosque),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF333333)),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF444444)),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF666666)),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    );
  }

  static ThemeData get oscuro {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: verdeTierra,
        brightness: Brightness.dark,
        surface: const Color(0xFF1E2D1E),
      ),
      scaffoldBackgroundColor: pizarraNoche,
      appBarTheme: const AppBarTheme(
        backgroundColor: pizarraNoche,
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF253525),
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF253525),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF444444)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF555555)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: verdeTierra, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: verdeTierra,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: naranjaSol,
        foregroundColor: Colors.white,
        elevation: 8,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E2D1E),
        selectedItemColor: naranjaSol,
        unselectedItemColor: Color(0xFF888888),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF81C784)),
        headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF81C784)),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFFDDDDDD)),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFFAAAAAA)),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    );
  }

  static String etiquetaDe(String estado) {
    switch (estado) {
      case 'anunciado': return 'Anunciado';
      case 'recibido': return 'Recibido';
      case 'en_control': return 'En Control';
      case 'aceptado': return 'Aceptado';
      case 'rechazado': return 'Rechazado';
      case 'cancelado': return 'Cancelado';
      default: return estado;
    }
  }

  static Color colorEtapa(String estado) {
    switch (estado) {
      case 'anunciado': return naranjaSol;
      case 'recibido': return Colors.blue;
      case 'en_control': return Colors.amber;
      case 'aceptado': return verdeTierra;
      case 'rechazado': return Colors.red;
      case 'cancelado': return Colors.grey;
      default: return Colors.grey;
    }
  }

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

  static String isoSoloFecha(DateTime fecha) =>
      '${fecha.year.toString().padLeft(4, '0')}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';

  static String fechaHora(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final limpio = raw.length >= 16 ? raw.substring(0, 16) : raw;
    final p = limpio.split('T');
    if (p.length < 2) return limpio;
    return '${p[0]} ${p[1]}';
  }
}
