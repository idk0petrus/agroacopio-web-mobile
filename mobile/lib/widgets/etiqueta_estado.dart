import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EtiquetaEstadoWidget extends StatelessWidget {
  const EtiquetaEstadoWidget({super.key, required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final (Color fondo, Color texto) = switch (estado) {
      'anunciado' =>
        oscuro
            ? (const Color(0xFF1B2F42), const Color(0xFF7BB4E3))
            : (const Color(0xFFDDEAF6), const Color(0xFF26547C)),
      'recibido' =>
        oscuro
            ? (const Color(0xFF3A2B17), const Color(0xFFE9A24C))
            : (const Color(0xFFF7E6D4), const Color(0xFFB5651D)),
      'en_control' =>
        oscuro
            ? (const Color(0xFF3B2D14), const Color(0xFFF0B85A))
            : (const Color(0xFFFCF0D5), const Color(0xFF9A5B13)),
      'aceptado' =>
        oscuro
            ? (const Color(0xFF193826), const Color(0xFF67CA91))
            : (const Color(0xFFDFF2E6), const Color(0xFF256D45)),
      'rechazado' =>
        oscuro
            ? (const Color(0xFF3C1E1A), const Color(0xFFEF7D6C))
            : (const Color(0xFFF9E1DC), const Color(0xFFA63A2A)),
      _ =>
        oscuro
            ? (const Color(0xFF27322B), const Color(0xFFA9BAB0))
            : (const Color(0xFFE6E3DC), const Color(0xFF526157)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            switch (estado) {
              'anunciado' => Icons.campaign_outlined,
              'recibido' => Icons.inventory_2_outlined,
              'en_control' => Icons.fact_check_outlined,
              'aceptado' => Icons.check_circle_outline,
              'rechazado' => Icons.cancel_outlined,
              'cancelado' => Icons.block,
              _ => Icons.info_outline,
            },
            color: texto,
            size: 15,
          ),
          const SizedBox(width: 4),
          Text(
            AppTheme.etiquetaDe(estado),
            style: TextStyle(
              color: texto,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class FranjaSinConexion extends StatelessWidget {
  const FranjaSinConexion({
    super.key,
    required this.actualizadoEn,
    required this.onReintentar,
  });

  final String actualizadoEn;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final fondo = oscuro ? const Color(0xFF3B2D14) : const Color(0xFFFCF0D5);
    final texto = oscuro ? const Color(0xFFF0B85A) : const Color(0xFF7D480C);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: fondo,
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 20, color: texto),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              actualizadoEn.isEmpty
                  ? 'Modo sin conexión: viendo los últimos datos guardados (pueden estar desactualizados).'
                  : 'Sin conexión · Último dato conocido: $actualizadoEn. Las acciones de servidor están deshabilitadas.',
              style: TextStyle(
                color: texto,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(onPressed: onReintentar, child: const Text('Conectar')),
        ],
      ),
    );
  }
}
