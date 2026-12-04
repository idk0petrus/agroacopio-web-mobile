import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';

part 'app_database.g.dart';

extension LoteLocalFotosX on LotesLocalData {
  List<String> get listaFotos => fotosCsv.isEmpty
      ? const []
      : fotosCsv.split('|').where((s) => s.isNotEmpty).toList();
}

@DriftDatabase(
  tables: [
    ProductoresLocal,
    ProductosLocal,
    LotesLocal,
    EventosLocal,
    PagosLocal,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'agroacopio_local'));

  @override
  int get schemaVersion => 1;

  Stream<ProductoresLocalData?> observarProductor(String codigoProductor) {
    return (select(productoresLocal)
          ..where((t) => t.codigo.equals(codigoProductor))
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<ProductoresLocalData?> obtenerProductor(String codigoProductor) {
    return (select(productoresLocal)
          ..where((t) => t.codigo.equals(codigoProductor))
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<List<ProductosLocalData>> observarProductos() {
    return (select(productosLocal)
          ..orderBy([(t) => OrderingTerm.asc(t.nombre)]))
        .watch();
  }

  Stream<List<LotesLocalData>> observarLotesDe(String codigoProductor) {
    return (select(lotesLocal)
          ..where((t) => t.productorCodigo.equals(codigoProductor))
          ..orderBy([(t) => OrderingTerm.desc(t.creadoEn)]))
        .watch();
  }

  Stream<LotesLocalData?> observarLotePorId(String loteId) {
    return (select(lotesLocal)
          ..where((t) => t.id.equals(loteId))
          ..limit(1))
        .watchSingleOrNull();
  }

  Stream<List<EventosLocalData>> observarEventosDeLote(String loteId) {
    return (select(eventosLocal)
          ..where((t) => t.loteId.equals(loteId))
          ..orderBy([(t) => OrderingTerm.asc(t.fecha)]))
        .watch();
  }

  Stream<List<PagosLocalData>> observarPagosDe(String codigoProductor) {
    return (select(pagosLocal)
          ..where((t) => t.productorCodigo.equals(codigoProductor))
          ..orderBy([(t) => OrderingTerm.desc(t.fecha)]))
        .watch();
  }

  Future<void> guardarInstantaneaProductor({
    required ProductoresLocalCompanion productor,
    required List<ProductosLocalCompanion> productos,
    required List<LotesLocalCompanion> lotes,
    required List<EventosLocalCompanion> eventos,
    required List<PagosLocalCompanion> pagos,
    required String codigoProductor,
  }) async {
    await transaction(() async {
      await into(productoresLocal).insertOnConflictUpdate(productor);

      await delete(productosLocal).go();
      for (final p in productos) {
        await into(productosLocal).insertOnConflictUpdate(p);
      }

      final lotesPrevios = await (select(lotesLocal)
            ..where((t) => t.productorCodigo.equals(codigoProductor)))
          .get();
      for (final viejo in lotesPrevios) {
        await (delete(eventosLocal)..where((e) => e.loteId.equals(viejo.id))).go();
      }
      await (delete(lotesLocal)
            ..where((t) => t.productorCodigo.equals(codigoProductor)))
          .go();

      for (final l in lotes) {
        await into(lotesLocal).insertOnConflictUpdate(l);
      }
      for (final ev in eventos) {
        await into(eventosLocal).insertOnConflictUpdate(ev);
      }

      await (delete(pagosLocal)
            ..where((t) => t.productorCodigo.equals(codigoProductor)))
          .go();
      for (final pg in pagos) {
        await into(pagosLocal).insertOnConflictUpdate(pg);
      }
    });
  }
}
