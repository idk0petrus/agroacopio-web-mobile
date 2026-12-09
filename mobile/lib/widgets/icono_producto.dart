import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Símbolos locales: funcionan también cuando el teléfono está sin conexión.
class IconoProducto extends StatelessWidget {
  const IconoProducto({super.key, required this.nombre, this.tamano = 46});
  final String nombre;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final n = nombre.toLowerCase();
    IconData icono = Icons.eco_outlined;
    Color color = AppTheme.verdeBosque;
    if (n.contains('tomate')) {
      icono = Icons.spa_outlined;
      color = const Color(0xFFB74E35);
    } else if (n.contains('plátano') || n.contains('platano')) {
      icono = Icons.energy_savings_leaf_outlined;
      color = const Color(0xFF9A7917);
    } else if (n.contains('yuca')) {
      icono = Icons.grass;
      color = const Color(0xFF85733F);
    } else if (n.contains('mango')) {
      icono = Icons.local_florist_outlined;
      color = const Color(0xFFC48A18);
    } else if (n.contains('calabaza')) {
      icono = Icons.yard_outlined;
      color = const Color(0xFFBC6D22);
    } else if (n.contains('maíz') || n.contains('maiz')) {
      icono = Icons.grain;
      color = const Color(0xFFA87D12);
    }
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F2DF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icono, color: color, size: tamano * .56),
    );
  }
}
