import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agroacopio/data/acopio_repository.dart';
import 'package:agroacopio/data/pocketbase_realtime.dart';
import 'package:agroacopio/data/app_database.dart';

// Ejecutar explícitamente contra una copia de prueba, nunca la base real.
const servidorPrueba = String.fromEnvironment('PB_INTEGRATION_URL');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'SDK móvil: identificar, sincronizar, anunciar con foto y cancelar',
    () async {
      final anterior = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = anterior);
      SharedPreferences.setMockInitialValues({
        'agroacopio_url_servidor': servidorPrueba,
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final repo = AcopioRepository(db: db, prefs: prefs);
      final pb = PocketBase(servidorPrueba);
      addTearDown(() async {
        PocketbaseRealtime.suspender();
        repo.cerrarCliente();
        pb.close();
        await db.close();
      });
      expect(await repo.comprobarServidor(), isTrue);
      expect(await repo.identificarProductor('PRD-0001'), 'PRD-0001');
      expect(await db.obtenerProductor('PRD-0001'), isNotNull);
      final productos = await pb.collection('productos').getFullList();
      expect(productos, isNotEmpty);
      final foto = XFile.fromData(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO5+pL8AAAAASUVORK5CYII=',
        ),
        name: 'prueba.png',
        mimeType: 'image/png',
      );
      final cambio = Completer<void>();
      PocketbaseRealtime.iniciar(servidorPrueba);
      await PocketbaseRealtime.suscribirLotes((_) {
        if (!cambio.isCompleted) cambio.complete();
      });
      final codigo = await repo.anunciarEntrega(
        codigoProductor: 'PRD-0001',
        productoId: productos.first.id,
        cantidadEstimada: 2,
        fechaPrevista: DateTime.now().add(const Duration(days: 1)),
        fotos: [foto],
      );
      await cambio.future.timeout(const Duration(seconds: 5));
      expect(codigo, startsWith('LOT-'));
      final lote = await pb
          .collection('lotes')
          .getFirstListItem(
            pb.filter('codigo = {:codigo}', {'codigo': codigo}),
          );
      expect(lote.getStringValue('estado'), 'anunciado');
      expect(lote.getListValue<String>('fotos'), isNotEmpty);
      await repo.cancelarAnuncio(codigoProductor: 'PRD-0001', loteId: lote.id);
      final cancelado = await pb.collection('lotes').getOne(lote.id);
      expect(cancelado.getStringValue('estado'), 'cancelado');
    },
    skip: servidorPrueba.isEmpty
        ? 'Requiere PB_INTEGRATION_URL de prueba'
        : false,
  );
}
