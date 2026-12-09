import 'package:flutter/material.dart';

/// Ilustraciones incluidas en la aplicación: no necesitan conexión.
class IconoProducto extends StatelessWidget {
  const IconoProducto({super.key, required this.nombre, this.tamano = 46});
  final String nombre;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final n = nombre.toLowerCase();
    final producto = n.contains('tomate') ? 'tomate'
        : (n.contains('plátano') || n.contains('platano') || n.contains('banana')) ? 'platano'
        : n.contains('yuca') ? 'yuca'
        : n.contains('mango') ? 'mango'
        : n.contains('calabaza') ? 'calabaza'
        : (n.contains('maíz') || n.contains('maiz')) ? 'maiz' : null;
    return Container(
      width: tamano,
      height: tamano,
      padding: EdgeInsets.all(tamano * .12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: producto == null
          ? Icon(Icons.eco_outlined, color: Theme.of(context).colorScheme.primary)
          : Image.asset('assets/productos/$producto.png', semanticLabel: nombre),
    );
  }
}
