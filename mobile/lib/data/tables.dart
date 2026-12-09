import 'package:drift/drift.dart';

class ProductoresLocal extends Table {
  TextColumn get id => text()();
  TextColumn get codigo => text()();
  TextColumn get nombre => text()();
  TextColumn get telefono => text()();
  TextColumn get finca => text().withDefault(const Constant(''))();
  RealColumn get totalAcreditado => real().withDefault(const Constant(0))();
  RealColumn get totalPagado => real().withDefault(const Constant(0))();
  RealColumn get saldoPendiente => real().withDefault(const Constant(0))();
  TextColumn get actualizadoEn => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ProductosLocal extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  RealColumn get precioKilo => real()();
  IntColumn get diasVidaUtil => integer()();
  RealColumn get existencia => real().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class LotesLocal extends Table {
  TextColumn get id => text()();
  TextColumn get codigo => text()();
  TextColumn get productorCodigo => text()();
  TextColumn get productoId => text()();
  TextColumn get productoNombre => text()();
  TextColumn get estado => text()();
  RealColumn get cantidadEstimada => real()();
  TextColumn get fechaPrevista => text()();
  TextColumn get fechaRecepcion => text().nullable()();
  RealColumn get pesoBruto => real().nullable()();
  RealColumn get pesoRecipiente => real().nullable()();
  RealColumn get pesoNeto => real().nullable()();
  TextColumn get calidad => text().nullable()();
  RealColumn get precioKilo => real().nullable()();
  RealColumn get valor => real().withDefault(const Constant(0))();
  TextColumn get fechaVencimiento => text().nullable()();
  TextColumn get motivoRechazo => text().nullable()();
  TextColumn get fotosCsv => text().withDefault(const Constant(''))();
  TextColumn get creadoEn => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class EventosLocal extends Table {
  TextColumn get id => text()();
  TextColumn get loteId => text()();
  TextColumn get estadoAnterior => text().withDefault(const Constant(''))();
  TextColumn get estadoNuevo => text()();
  TextColumn get fecha => text()();
  TextColumn get detalle => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PagosLocal extends Table {
  TextColumn get id => text()();
  TextColumn get productorCodigo => text()();
  RealColumn get monto => real()();
  TextColumn get fecha => text()();
  TextColumn get referencia => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
