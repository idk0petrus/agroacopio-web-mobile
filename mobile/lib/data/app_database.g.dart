part of 'app_database.dart';

class $ProductoresLocalTable extends ProductoresLocal
    with TableInfo<$ProductoresLocalTable, ProductoresLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoresLocalTable(this.attachedDatabase, [this._alias]);

  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
      'codigo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _telefonoMeta =
      const VerificationMeta('telefono');
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
      'telefono', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fincaMeta = const VerificationMeta('finca');
  @override
  late final GeneratedColumn<String> finca = GeneratedColumn<String>(
      'finca', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _totalAcreditadoMeta =
      const VerificationMeta('totalAcreditado');
  @override
  late final GeneratedColumn<double> totalAcreditado = GeneratedColumn<double>(
      'total_acreditado', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalPagadoMeta =
      const VerificationMeta('totalPagado');
  @override
  late final GeneratedColumn<double> totalPagado = GeneratedColumn<double>(
      'total_pagado', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _saldoPendienteMeta =
      const VerificationMeta('saldoPendiente');
  @override
  late final GeneratedColumn<double> saldoPendiente = GeneratedColumn<double>(
      'saldo_pendiente', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _actualizadoEnMeta =
      const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<String> actualizadoEn = GeneratedColumn<String>(
      'actualizado_en', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));

  @override
  List<GeneratedColumn> get $columns => [
        id,
        codigo,
        nombre,
        telefono,
        finca,
        totalAcreditado,
        totalPagado,
        saldoPendiente,
        actualizadoEn
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productores_local';
  @override
  VerificationContext validateIntegrity(
      Insertable<ProductoresLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('codigo')) {
      context.handle(_codigoMeta,
          codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta));
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(_telefonoMeta,
          telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta));
    } else if (isInserting) {
      context.missing(_telefonoMeta);
    }
    if (data.containsKey('finca')) {
      context.handle(
          _fincaMeta, finca.isAcceptableOrUnknown(data['finca']!, _fincaMeta));
    }
    if (data.containsKey('total_acreditado')) {
      context.handle(
          _totalAcreditadoMeta,
          totalAcreditado.isAcceptableOrUnknown(
              data['total_acreditado']!, _totalAcreditadoMeta));
    }
    if (data.containsKey('total_pagado')) {
      context.handle(
          _totalPagadoMeta,
          totalPagado.isAcceptableOrUnknown(
              data['total_pagado']!, _totalPagadoMeta));
    }
    if (data.containsKey('saldo_pendiente')) {
      context.handle(
          _saldoPendienteMeta,
          saldoPendiente.isAcceptableOrUnknown(
              data['saldo_pendiente']!, _saldoPendienteMeta));
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
          _actualizadoEnMeta,
          actualizadoEn.isAcceptableOrUnknown(
              data['actualizado_en']!, _actualizadoEnMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductoresLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductoresLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      codigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}codigo'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      telefono: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}telefono'])!,
      finca: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}finca'])!,
      totalAcreditado: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}total_acreditado'])!,
      totalPagado: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_pagado'])!,
      saldoPendiente: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}saldo_pendiente'])!,
      actualizadoEn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}actualizado_en'])!,
    );
  }

  @override
  $ProductoresLocalTable createAlias(String alias) {
    return $ProductoresLocalTable(attachedDatabase, alias);
  }
}

class ProductoresLocalData extends DataClass
    implements Insertable<ProductoresLocalData> {
  final String id;
  final String codigo;
  final String nombre;
  final String telefono;
  final String finca;
  final double totalAcreditado;
  final double totalPagado;
  final double saldoPendiente;
  final String actualizadoEn;
  const ProductoresLocalData(
      {required this.id,
      required this.codigo,
      required this.nombre,
      required this.telefono,
      required this.finca,
      required this.totalAcreditado,
      required this.totalPagado,
      required this.saldoPendiente,
      required this.actualizadoEn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['codigo'] = Variable<String>(codigo);
    map['nombre'] = Variable<String>(nombre);
    map['telefono'] = Variable<String>(telefono);
    map['finca'] = Variable<String>(finca);
    map['total_acreditado'] = Variable<double>(totalAcreditado);
    map['total_pagado'] = Variable<double>(totalPagado);
    map['saldo_pendiente'] = Variable<double>(saldoPendiente);
    map['actualizado_en'] = Variable<String>(actualizadoEn);
    return map;
  }

  ProductoresLocalCompanion toCompanion(bool nullToAbsent) {
    return ProductoresLocalCompanion(
      id: Value(id),
      codigo: Value(codigo),
      nombre: Value(nombre),
      telefono: Value(telefono),
      finca: Value(finca),
      totalAcreditado: Value(totalAcreditado),
      totalPagado: Value(totalPagado),
      saldoPendiente: Value(saldoPendiente),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory ProductoresLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductoresLocalData(
      id: serializer.fromJson<String>(json['id']),
      codigo: serializer.fromJson<String>(json['codigo']),
      nombre: serializer.fromJson<String>(json['nombre']),
      telefono: serializer.fromJson<String>(json['telefono']),
      finca: serializer.fromJson<String>(json['finca']),
      totalAcreditado: serializer.fromJson<double>(json['totalAcreditado']),
      totalPagado: serializer.fromJson<double>(json['totalPagado']),
      saldoPendiente: serializer.fromJson<double>(json['saldoPendiente']),
      actualizadoEn: serializer.fromJson<String>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'codigo': serializer.toJson<String>(codigo),
      'nombre': serializer.toJson<String>(nombre),
      'telefono': serializer.toJson<String>(telefono),
      'finca': serializer.toJson<String>(finca),
      'totalAcreditado': serializer.toJson<double>(totalAcreditado),
      'totalPagado': serializer.toJson<double>(totalPagado),
      'saldoPendiente': serializer.toJson<double>(saldoPendiente),
      'actualizadoEn': serializer.toJson<String>(actualizadoEn),
    };
  }

  ProductoresLocalData copyWith(
          {String? id,
          String? codigo,
          String? nombre,
          String? telefono,
          String? finca,
          double? totalAcreditado,
          double? totalPagado,
          double? saldoPendiente,
          String? actualizadoEn}) =>
      ProductoresLocalData(
        id: id ?? this.id,
        codigo: codigo ?? this.codigo,
        nombre: nombre ?? this.nombre,
        telefono: telefono ?? this.telefono,
        finca: finca ?? this.finca,
        totalAcreditado: totalAcreditado ?? this.totalAcreditado,
        totalPagado: totalPagado ?? this.totalPagado,
        saldoPendiente: saldoPendiente ?? this.saldoPendiente,
        actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      );
  @override
  String toString() =>
      'ProductoresLocalData(id: $id, codigo: $codigo, nombre: $nombre)';
  @override
  int get hashCode => Object.hash(id, codigo, nombre, telefono, finca,
      totalAcreditado, totalPagado, saldoPendiente, actualizadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductoresLocalData &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.nombre == this.nombre &&
          other.telefono == this.telefono &&
          other.finca == this.finca &&
          other.totalAcreditado == this.totalAcreditado &&
          other.totalPagado == this.totalPagado &&
          other.saldoPendiente == this.saldoPendiente &&
          other.actualizadoEn == this.actualizadoEn);
}

class ProductoresLocalCompanion extends UpdateCompanion<ProductoresLocalData> {
  final Value<String> id;
  final Value<String> codigo;
  final Value<String> nombre;
  final Value<String> telefono;
  final Value<String> finca;
  final Value<double> totalAcreditado;
  final Value<double> totalPagado;
  final Value<double> saldoPendiente;
  final Value<String> actualizadoEn;
  const ProductoresLocalCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.nombre = const Value.absent(),
    this.telefono = const Value.absent(),
    this.finca = const Value.absent(),
    this.totalAcreditado = const Value.absent(),
    this.totalPagado = const Value.absent(),
    this.saldoPendiente = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  });
  ProductoresLocalCompanion.insert({
    required String id,
    required String codigo,
    required String nombre,
    required String telefono,
    this.finca = const Value.absent(),
    this.totalAcreditado = const Value.absent(),
    this.totalPagado = const Value.absent(),
    this.saldoPendiente = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  })  : id = Value(id),
        codigo = Value(codigo),
        nombre = Value(nombre),
        telefono = Value(telefono);

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) map['id'] = Variable<String>(id.value);
    if (codigo.present) map['codigo'] = Variable<String>(codigo.value);
    if (nombre.present) map['nombre'] = Variable<String>(nombre.value);
    if (telefono.present) map['telefono'] = Variable<String>(telefono.value);
    if (finca.present) map['finca'] = Variable<String>(finca.value);
    if (totalAcreditado.present)
      map['total_acreditado'] = Variable<double>(totalAcreditado.value);
    if (totalPagado.present)
      map['total_pagado'] = Variable<double>(totalPagado.value);
    if (saldoPendiente.present)
      map['saldo_pendiente'] = Variable<double>(saldoPendiente.value);
    if (actualizadoEn.present)
      map['actualizado_en'] = Variable<String>(actualizadoEn.value);
    return map;
  }
}

class $ProductosLocalTable extends ProductosLocal
    with TableInfo<$ProductosLocalTable, ProductosLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductosLocalTable(this.attachedDatabase, [this._alias]);

  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _precioKiloMeta =
      const VerificationMeta('precioKilo');
  @override
  late final GeneratedColumn<double> precioKilo = GeneratedColumn<double>(
      'precio_kilo', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _diasVidaUtilMeta =
      const VerificationMeta('diasVidaUtil');
  @override
  late final GeneratedColumn<int> diasVidaUtil = GeneratedColumn<int>(
      'dias_vida_util', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _existenciaMeta =
      const VerificationMeta('existencia');
  @override
  late final GeneratedColumn<double> existencia = GeneratedColumn<double>(
      'existencia', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));

  @override
  List<GeneratedColumn> get $columns =>
      [id, nombre, precioKilo, diasVidaUtil, existencia];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos_local';

  @override
  VerificationContext validateIntegrity(Insertable<ProductosLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('precio_kilo')) {
      context.handle(
          _precioKiloMeta,
          precioKilo.isAcceptableOrUnknown(
              data['precio_kilo']!, _precioKiloMeta));
    } else if (isInserting) {
      context.missing(_precioKiloMeta);
    }
    if (data.containsKey('dias_vida_util')) {
      context.handle(
          _diasVidaUtilMeta,
          diasVidaUtil.isAcceptableOrUnknown(
              data['dias_vida_util']!, _diasVidaUtilMeta));
    } else if (isInserting) {
      context.missing(_diasVidaUtilMeta);
    }
    if (data.containsKey('existencia')) {
      context.handle(_existenciaMeta,
          existencia.isAcceptableOrUnknown(data['existencia']!, _existenciaMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductosLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductosLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      precioKilo: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}precio_kilo'])!,
      diasVidaUtil: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dias_vida_util'])!,
      existencia: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}existencia'])!,
    );
  }

  @override
  $ProductosLocalTable createAlias(String alias) {
    return $ProductosLocalTable(attachedDatabase, alias);
  }
}

class ProductosLocalData extends DataClass
    implements Insertable<ProductosLocalData> {
  final String id;
  final String nombre;
  final double precioKilo;
  final int diasVidaUtil;
  final double existencia;
  const ProductosLocalData(
      {required this.id,
      required this.nombre,
      required this.precioKilo,
      required this.diasVidaUtil,
      required this.existencia});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return <String, Expression>{
      'id': Variable<String>(id),
      'nombre': Variable<String>(nombre),
      'precio_kilo': Variable<double>(precioKilo),
      'dias_vida_util': Variable<int>(diasVidaUtil),
      'existencia': Variable<double>(existencia),
    };
  }

  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) => {
        'id': id,
        'nombre': nombre,
        'precioKilo': precioKilo,
        'diasVidaUtil': diasVidaUtil,
        'existencia': existencia,
      };

  @override
  int get hashCode =>
      Object.hash(id, nombre, precioKilo, diasVidaUtil, existencia);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductosLocalData &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.precioKilo == this.precioKilo &&
          other.diasVidaUtil == this.diasVidaUtil &&
          other.existencia == this.existencia);
}

class ProductosLocalCompanion extends UpdateCompanion<ProductosLocalData> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<double> precioKilo;
  final Value<int> diasVidaUtil;
  final Value<double> existencia;
  const ProductosLocalCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.precioKilo = const Value.absent(),
    this.diasVidaUtil = const Value.absent(),
    this.existencia = const Value.absent(),
  });
  ProductosLocalCompanion.insert({
    required String id,
    required String nombre,
    required double precioKilo,
    required int diasVidaUtil,
    this.existencia = const Value.absent(),
  })  : id = Value(id),
        nombre = Value(nombre),
        precioKilo = Value(precioKilo),
        diasVidaUtil = Value(diasVidaUtil);

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) map['id'] = Variable<String>(id.value);
    if (nombre.present) map['nombre'] = Variable<String>(nombre.value);
    if (precioKilo.present)
      map['precio_kilo'] = Variable<double>(precioKilo.value);
    if (diasVidaUtil.present)
      map['dias_vida_util'] = Variable<int>(diasVidaUtil.value);
    if (existencia.present)
      map['existencia'] = Variable<double>(existencia.value);
    return map;
  }
}

class $LotesLocalTable extends LotesLocal
    with TableInfo<$LotesLocalTable, LotesLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotesLocalTable(this.attachedDatabase, [this._alias]);

  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
      'codigo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> productorCodigo = GeneratedColumn<String>(
      'productor_codigo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
      'producto_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> productoNombre = GeneratedColumn<String>(
      'producto_nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
      'estado', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<double> cantidadEstimada = GeneratedColumn<double>(
      'cantidad_estimada', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> fechaPrevista = GeneratedColumn<String>(
      'fecha_prevista', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> fechaRecepcion = GeneratedColumn<String>(
      'fecha_recepcion', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<double> pesoBruto = GeneratedColumn<double>(
      'peso_bruto', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<double> pesoRecipiente = GeneratedColumn<double>(
      'peso_recipiente', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<double> pesoNeto = GeneratedColumn<double>(
      'peso_neto', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<String> calidad = GeneratedColumn<String>(
      'calidad', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<double> precioKilo = GeneratedColumn<double>(
      'precio_kilo', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<double> valor = GeneratedColumn<double>(
      'valor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  late final GeneratedColumn<String> fechaVencimiento = GeneratedColumn<String>(
      'fecha_vencimiento', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<String> motivoRechazo = GeneratedColumn<String>(
      'motivo_rechazo', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumn<String> fotosCsv = GeneratedColumn<String>(
      'fotos_csv', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  late final GeneratedColumn<String> creadoEn = GeneratedColumn<String>(
      'creado_en', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);

  @override
  List<GeneratedColumn> get $columns => [
        id,
        codigo,
        productorCodigo,
        productoId,
        productoNombre,
        estado,
        cantidadEstimada,
        fechaPrevista,
        fechaRecepcion,
        pesoBruto,
        pesoRecipiente,
        pesoNeto,
        calidad,
        precioKilo,
        valor,
        fechaVencimiento,
        motivoRechazo,
        fotosCsv,
        creadoEn
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lotes_local';

  @override
  VerificationContext validateIntegrity(Insertable<LotesLocalData> instance,
      {bool isInserting = false}) =>
      VerificationContext();

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LotesLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final p = tablePrefix != null ? '$tablePrefix.' : '';
    return LotesLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}id'])!,
      codigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}codigo'])!,
      productorCodigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}productor_codigo'])!,
      productoId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}producto_id'])!,
      productoNombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}producto_nombre'])!,
      estado: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}estado'])!,
      cantidadEstimada: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}cantidad_estimada'])!,
      fechaPrevista: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}fecha_prevista'])!,
      fechaRecepcion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}fecha_recepcion']),
      pesoBruto: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}peso_bruto']),
      pesoRecipiente: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}peso_recipiente']),
      pesoNeto: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}peso_neto']),
      calidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}calidad']),
      precioKilo: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}precio_kilo']),
      valor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}valor'])!,
      fechaVencimiento: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}fecha_vencimiento']),
      motivoRechazo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}motivo_rechazo']),
      fotosCsv: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}fotos_csv'])!,
      creadoEn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}creado_en'])!,
    );
  }

  @override
  $LotesLocalTable createAlias(String alias) =>
      $LotesLocalTable(attachedDatabase, alias);
}

class LotesLocalData extends DataClass implements Insertable<LotesLocalData> {
  final String id;
  final String codigo;
  final String productorCodigo;
  final String productoId;
  final String productoNombre;
  final String estado;
  final double cantidadEstimada;
  final String fechaPrevista;
  final String? fechaRecepcion;
  final double? pesoBruto;
  final double? pesoRecipiente;
  final double? pesoNeto;
  final String? calidad;
  final double? precioKilo;
  final double valor;
  final String? fechaVencimiento;
  final String? motivoRechazo;
  final String fotosCsv;
  final String creadoEn;

  const LotesLocalData({
    required this.id,
    required this.codigo,
    required this.productorCodigo,
    required this.productoId,
    required this.productoNombre,
    required this.estado,
    required this.cantidadEstimada,
    required this.fechaPrevista,
    this.fechaRecepcion,
    this.pesoBruto,
    this.pesoRecipiente,
    this.pesoNeto,
    this.calidad,
    this.precioKilo,
    required this.valor,
    this.fechaVencimiento,
    this.motivoRechazo,
    required this.fotosCsv,
    required this.creadoEn,
  });

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{
      'id': Variable<String>(id),
      'codigo': Variable<String>(codigo),
      'productor_codigo': Variable<String>(productorCodigo),
      'producto_id': Variable<String>(productoId),
      'producto_nombre': Variable<String>(productoNombre),
      'estado': Variable<String>(estado),
      'cantidad_estimada': Variable<double>(cantidadEstimada),
      'fecha_prevista': Variable<String>(fechaPrevista),
      'valor': Variable<double>(valor),
      'fotos_csv': Variable<String>(fotosCsv),
      'creado_en': Variable<String>(creadoEn),
    };
    if (!nullToAbsent || fechaRecepcion != null) {
      map['fecha_recepcion'] = Variable<String>(fechaRecepcion);
    }
    if (!nullToAbsent || pesoBruto != null) {
      map['peso_bruto'] = Variable<double>(pesoBruto);
    }
    if (!nullToAbsent || pesoRecipiente != null) {
      map['peso_recipiente'] = Variable<double>(pesoRecipiente);
    }
    if (!nullToAbsent || pesoNeto != null) {
      map['peso_neto'] = Variable<double>(pesoNeto);
    }
    if (!nullToAbsent || calidad != null) {
      map['calidad'] = Variable<String>(calidad);
    }
    if (!nullToAbsent || precioKilo != null) {
      map['precio_kilo'] = Variable<double>(precioKilo);
    }
    if (!nullToAbsent || fechaVencimiento != null) {
      map['fecha_vencimiento'] = Variable<String>(fechaVencimiento);
    }
    if (!nullToAbsent || motivoRechazo != null) {
      map['motivo_rechazo'] = Variable<String>(motivoRechazo);
    }
    return map;
  }

  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) => {'id': id, 'codigo': codigo};

  @override
  int get hashCode => Object.hash(
      id, codigo, estado, pesoNeto, calidad, valor, motivoRechazo, fotosCsv);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LotesLocalData &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.estado == this.estado &&
          other.pesoNeto == this.pesoNeto &&
          other.calidad == this.calidad &&
          other.valor == this.valor &&
          other.motivoRechazo == this.motivoRechazo &&
          other.fotosCsv == this.fotosCsv);
}

class LotesLocalCompanion extends UpdateCompanion<LotesLocalData> {
  final Value<String> id;
  final Value<String> codigo;
  final Value<String> productorCodigo;
  final Value<String> productoId;
  final Value<String> productoNombre;
  final Value<String> estado;
  final Value<double> cantidadEstimada;
  final Value<String> fechaPrevista;
  final Value<String?> fechaRecepcion;
  final Value<double?> pesoBruto;
  final Value<double?> pesoRecipiente;
  final Value<double?> pesoNeto;
  final Value<String?> calidad;
  final Value<double?> precioKilo;
  final Value<double> valor;
  final Value<String?> fechaVencimiento;
  final Value<String?> motivoRechazo;
  final Value<String> fotosCsv;
  final Value<String> creadoEn;

  const LotesLocalCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.productorCodigo = const Value.absent(),
    this.productoId = const Value.absent(),
    this.productoNombre = const Value.absent(),
    this.estado = const Value.absent(),
    this.cantidadEstimada = const Value.absent(),
    this.fechaPrevista = const Value.absent(),
    this.fechaRecepcion = const Value.absent(),
    this.pesoBruto = const Value.absent(),
    this.pesoRecipiente = const Value.absent(),
    this.pesoNeto = const Value.absent(),
    this.calidad = const Value.absent(),
    this.precioKilo = const Value.absent(),
    this.valor = const Value.absent(),
    this.fechaVencimiento = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
    this.fotosCsv = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });

  LotesLocalCompanion.insert({
    required String id,
    required String codigo,
    required String productorCodigo,
    required String productoId,
    required String productoNombre,
    required String estado,
    required double cantidadEstimada,
    required String fechaPrevista,
    this.fechaRecepcion = const Value.absent(),
    this.pesoBruto = const Value.absent(),
    this.pesoRecipiente = const Value.absent(),
    this.pesoNeto = const Value.absent(),
    this.calidad = const Value.absent(),
    this.precioKilo = const Value.absent(),
    this.valor = const Value.absent(),
    this.fechaVencimiento = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
    this.fotosCsv = const Value.absent(),
    required String creadoEn,
  })  : id = Value(id),
        codigo = Value(codigo),
        productorCodigo = Value(productorCodigo),
        productoId = Value(productoId),
        productoNombre = Value(productoNombre),
        estado = Value(estado),
        cantidadEstimada = Value(cantidadEstimada),
        fechaPrevista = Value(fechaPrevista),
        creadoEn = Value(creadoEn);

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final m = <String, Expression>{};
    if (id.present) m['id'] = Variable<String>(id.value);
    if (codigo.present) m['codigo'] = Variable<String>(codigo.value);
    if (productorCodigo.present)
      m['productor_codigo'] = Variable<String>(productorCodigo.value);
    if (productoId.present) m['producto_id'] = Variable<String>(productoId.value);
    if (productoNombre.present)
      m['producto_nombre'] = Variable<String>(productoNombre.value);
    if (estado.present) m['estado'] = Variable<String>(estado.value);
    if (cantidadEstimada.present)
      m['cantidad_estimada'] = Variable<double>(cantidadEstimada.value);
    if (fechaPrevista.present)
      m['fecha_prevista'] = Variable<String>(fechaPrevista.value);
    if (fechaRecepcion.present)
      m['fecha_recepcion'] = Variable<String>(fechaRecepcion.value);
    if (pesoBruto.present) m['peso_bruto'] = Variable<double>(pesoBruto.value);
    if (pesoRecipiente.present)
      m['peso_recipiente'] = Variable<double>(pesoRecipiente.value);
    if (pesoNeto.present) m['peso_neto'] = Variable<double>(pesoNeto.value);
    if (calidad.present) m['calidad'] = Variable<String>(calidad.value);
    if (precioKilo.present)
      m['precio_kilo'] = Variable<double>(precioKilo.value);
    if (valor.present) m['valor'] = Variable<double>(valor.value);
    if (fechaVencimiento.present)
      m['fecha_vencimiento'] = Variable<String>(fechaVencimiento.value);
    if (motivoRechazo.present)
      m['motivo_rechazo'] = Variable<String>(motivoRechazo.value);
    if (fotosCsv.present) m['fotos_csv'] = Variable<String>(fotosCsv.value);
    if (creadoEn.present) m['creado_en'] = Variable<String>(creadoEn.value);
    return m;
  }
}

class $EventosLocalTable extends EventosLocal
    with TableInfo<$EventosLocalTable, EventosLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosLocalTable(this.attachedDatabase, [this._alias]);

  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> loteId = GeneratedColumn<String>(
      'lote_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> estadoAnterior = GeneratedColumn<String>(
      'estado_anterior', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  late final GeneratedColumn<String> estadoNuevo = GeneratedColumn<String>(
      'estado_nuevo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
      'fecha', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> detalle = GeneratedColumn<String>(
      'detalle', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));

  @override
  List<GeneratedColumn> get $columns =>
      [id, loteId, estadoAnterior, estadoNuevo, fecha, detalle];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_local';

  @override
  VerificationContext validateIntegrity(Insertable<EventosLocalData> instance,
          {bool isInserting = false}) =>
      VerificationContext();

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventosLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final p = tablePrefix != null ? '$tablePrefix.' : '';
    return EventosLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}id'])!,
      loteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}lote_id'])!,
      estadoAnterior: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}estado_anterior'])!,
      estadoNuevo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}estado_nuevo'])!,
      fecha: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}fecha'])!,
      detalle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}detalle'])!,
    );
  }

  @override
  $EventosLocalTable createAlias(String alias) =>
      $EventosLocalTable(attachedDatabase, alias);
}

class EventosLocalData extends DataClass
    implements Insertable<EventosLocalData> {
  final String id;
  final String loteId;
  final String estadoAnterior;
  final String estadoNuevo;
  final String fecha;
  final String detalle;

  const EventosLocalData({
    required this.id,
    required this.loteId,
    required this.estadoAnterior,
    required this.estadoNuevo,
    required this.fecha,
    required this.detalle,
  });

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) => {
        'id': Variable<String>(id),
        'lote_id': Variable<String>(loteId),
        'estado_anterior': Variable<String>(estadoAnterior),
        'estado_nuevo': Variable<String>(estadoNuevo),
        'fecha': Variable<String>(fecha),
        'detalle': Variable<String>(detalle),
      };

  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) => {'id': id};

  @override
  int get hashCode =>
      Object.hash(id, loteId, estadoAnterior, estadoNuevo, fecha, detalle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventosLocalData &&
          other.id == this.id &&
          other.loteId == this.loteId &&
          other.estadoAnterior == this.estadoAnterior &&
          other.estadoNuevo == this.estadoNuevo &&
          other.fecha == this.fecha &&
          other.detalle == this.detalle);
}

class EventosLocalCompanion extends UpdateCompanion<EventosLocalData> {
  final Value<String> id;
  final Value<String> loteId;
  final Value<String> estadoAnterior;
  final Value<String> estadoNuevo;
  final Value<String> fecha;
  final Value<String> detalle;

  const EventosLocalCompanion({
    this.id = const Value.absent(),
    this.loteId = const Value.absent(),
    this.estadoAnterior = const Value.absent(),
    this.estadoNuevo = const Value.absent(),
    this.fecha = const Value.absent(),
    this.detalle = const Value.absent(),
  });

  EventosLocalCompanion.insert({
    required String id,
    required String loteId,
    this.estadoAnterior = const Value.absent(),
    required String estadoNuevo,
    required String fecha,
    this.detalle = const Value.absent(),
  })  : id = Value(id),
        loteId = Value(loteId),
        estadoNuevo = Value(estadoNuevo),
        fecha = Value(fecha);

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final m = <String, Expression>{};
    if (id.present) m['id'] = Variable<String>(id.value);
    if (loteId.present) m['lote_id'] = Variable<String>(loteId.value);
    if (estadoAnterior.present)
      m['estado_anterior'] = Variable<String>(estadoAnterior.value);
    if (estadoNuevo.present)
      m['estado_nuevo'] = Variable<String>(estadoNuevo.value);
    if (fecha.present) m['fecha'] = Variable<String>(fecha.value);
    if (detalle.present) m['detalle'] = Variable<String>(detalle.value);
    return m;
  }
}

class $PagosLocalTable extends PagosLocal
    with TableInfo<$PagosLocalTable, PagosLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagosLocalTable(this.attachedDatabase, [this._alias]);

  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> productorCodigo = GeneratedColumn<String>(
      'productor_codigo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
      'monto', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
      'fecha', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumn<String> referencia = GeneratedColumn<String>(
      'referencia', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));

  @override
  List<GeneratedColumn> get $columns =>
      [id, productorCodigo, monto, fecha, referencia];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagos_local';

  @override
  VerificationContext validateIntegrity(Insertable<PagosLocalData> instance,
          {bool isInserting = false}) =>
      VerificationContext();

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagosLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final p = tablePrefix != null ? '$tablePrefix.' : '';
    return PagosLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}id'])!,
      productorCodigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}productor_codigo'])!,
      monto: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${p}monto'])!,
      fecha: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}fecha'])!,
      referencia: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${p}referencia'])!,
    );
  }

  @override
  $PagosLocalTable createAlias(String alias) =>
      $PagosLocalTable(attachedDatabase, alias);
}

class PagosLocalData extends DataClass implements Insertable<PagosLocalData> {
  final String id;
  final String productorCodigo;
  final double monto;
  final String fecha;
  final String referencia;

  const PagosLocalData({
    required this.id,
    required this.productorCodigo,
    required this.monto,
    required this.fecha,
    required this.referencia,
  });

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) => {
        'id': Variable<String>(id),
        'productor_codigo': Variable<String>(productorCodigo),
        'monto': Variable<double>(monto),
        'fecha': Variable<String>(fecha),
        'referencia': Variable<String>(referencia),
      };

  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) => {'id': id};

  @override
  int get hashCode => Object.hash(id, productorCodigo, monto, fecha, referencia);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagosLocalData &&
          other.id == this.id &&
          other.productorCodigo == this.productorCodigo &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.referencia == this.referencia);
}

class PagosLocalCompanion extends UpdateCompanion<PagosLocalData> {
  final Value<String> id;
  final Value<String> productorCodigo;
  final Value<double> monto;
  final Value<String> fecha;
  final Value<String> referencia;

  const PagosLocalCompanion({
    this.id = const Value.absent(),
    this.productorCodigo = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.referencia = const Value.absent(),
  });

  PagosLocalCompanion.insert({
    required String id,
    required String productorCodigo,
    required double monto,
    required String fecha,
    this.referencia = const Value.absent(),
  })  : id = Value(id),
        productorCodigo = Value(productorCodigo),
        monto = Value(monto),
        fecha = Value(fecha);

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final m = <String, Expression>{};
    if (id.present) m['id'] = Variable<String>(id.value);
    if (productorCodigo.present)
      m['productor_codigo'] = Variable<String>(productorCodigo.value);
    if (monto.present) m['monto'] = Variable<double>(monto.value);
    if (fecha.present) m['fecha'] = Variable<String>(fecha.value);
    if (referencia.present)
      m['referencia'] = Variable<String>(referencia.value);
    return m;
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $ProductoresLocalTable productoresLocal =
      $ProductoresLocalTable(this);
  late final $ProductosLocalTable productosLocal = $ProductosLocalTable(this);
  late final $LotesLocalTable lotesLocal = $LotesLocalTable(this);
  late final $EventosLocalTable eventosLocal = $EventosLocalTable(this);
  late final $PagosLocalTable pagosLocal = $PagosLocalTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [productoresLocal, productosLocal, lotesLocal, eventosLocal, pagosLocal];
}
