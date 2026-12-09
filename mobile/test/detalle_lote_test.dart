import 'package:agroacopio/data/app_database.dart';
import 'package:agroacopio/providers/acopio_providers.dart';
import 'package:agroacopio/screens/detalle_lote_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class SesionPrueba extends SesionNotifier {
  @override
  SesionEstado build() => const SesionEstado(codigoProductor: 'PRD-0001', enLinea: false);
}

class SesionEnLinea extends SesionNotifier {
  static bool cancelado = false;
  @override
  SesionEstado build() => const SesionEstado(codigoProductor: 'PRD-0001', enLinea: true);
  @override
  Future<void> cancelarAnuncio(String loteId) async { cancelado = loteId == 'uno'; }
  @override
  Future<void> refrescarAhora() async {}
}

void main() {
  testWidgets('Cancelar anuncio requiere confirmación', (tester) async {
    SesionEnLinea.cancelado = false;
    const lote = LotesLocalData(id: 'uno', codigo: 'LOT-1', productorCodigo: 'PRD-0001', productoId: 'p', productoNombre: 'Tomate', estado: 'anunciado', cantidadEstimada: 10, fechaPrevista: '2026-12-01', valor: 0, fotosCsv: '', creadoEn: '2026-12-01');
    await tester.pumpWidget(ProviderScope(overrides: [
      detalleLoteProvider('uno').overrideWith((ref) => Stream.value(lote)),
      eventosLoteProvider('uno').overrideWith((ref) => Stream.value([])),
      sesionProvider.overrideWith(SesionEnLinea.new),
    ], child: const MaterialApp(home: DetalleLoteScreen(loteId: 'uno'))));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cancelar anuncio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar anuncio'));
    await tester.pumpAndSettle();
    expect(SesionEnLinea.cancelado, isFalse);
    await tester.tap(find.text('Sí, cancelar'));
    await tester.pumpAndSettle();
    expect(SesionEnLinea.cancelado, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Detalle de lote rechazado muestra motivo sin afirmar stock incorrecto', (tester) async {
    const lote = LotesLocalData(id: 'uno', codigo: 'LOT-1', productorCodigo: 'PRD-0001', productoId: 'p', productoNombre: 'Tomate', estado: 'rechazado', cantidadEstimada: 10, fechaPrevista: '2026-12-01', motivoRechazo: 'Producto dañado', valor: 0, fotosCsv: '', creadoEn: '2026-12-01');
    await tester.pumpWidget(ProviderScope(overrides: [
      detalleLoteProvider('uno').overrideWith((ref) => Stream.value(lote)),
      eventosLoteProvider('uno').overrideWith((ref) => Stream.value([])),
      sesionProvider.overrideWith(SesionPrueba.new),
    ], child: const MaterialApp(home: DetalleLoteScreen(loteId: 'uno'))));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Producto dañado'), 300);
    expect(find.text('Producto dañado'), findsOneWidget);
    expect(find.text('Stock disponible'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
