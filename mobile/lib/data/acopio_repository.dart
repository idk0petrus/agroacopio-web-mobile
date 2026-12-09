import 'dart:async';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utilidades/formato.dart';
import 'app_database.dart';

class ApiServidorException implements Exception {
  ApiServidorException({
    required this.statusCode,
    required this.mensaje,
    this.datos = const {},
  });

  final int statusCode;
  final String mensaje;
  final Map<String, dynamic> datos;

  @override
  String toString() => mensaje;
}

String mensajeLegible(Object error) {
  if (error is ApiServidorException) {
    if (error.statusCode == 0) {
      return 'Sin conexión con el servidor PocketBase. Revisa la dirección y tu red Wi-Fi.';
    }
    final data = error.datos;
    if (data.isNotEmpty && !data.containsKey('regla')) {
      final partes = <String>[];
      data.forEach((k, v) {
        if (v is Map && v['message'] != null) {
          partes.add('$k: ${v['message']}');
        }
      });
      if (partes.isNotEmpty) {
        final base = error.mensaje.isEmpty ? 'Datos inválidos' : error.mensaje;
        return '$base (${partes.join(' · ')})';
      }
    }
    if (error.mensaje.isNotEmpty) return error.mensaje;
  }
  if (error is TimeoutException) {
    return 'Tiempo de espera agotado al contactar con el servidor PocketBase.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

class AcopioRepository {
  AcopioRepository({
    required this.db,
    required this.prefs,
    http.Client? clienteHttp,
  }) : _cliente = clienteHttp ?? http.Client();

  static const String _claveUrl = 'agroacopio_url_servidor';
  static const String _claveCodigo = 'agroacopio_codigo_productor';
  static const String _urlPorDefecto = String.fromEnvironment(
    'PB_URL',
    defaultValue: 'http://10.0.2.2:8090',
  );

  final AppDatabase db;
  final SharedPreferences prefs;
  final http.Client _cliente;
  PocketBase? _instanciaPb;

  PocketBase get _pb {
    _instanciaPb ??= PocketBase(
      urlServidor,
      reuseHTTPClient: true,
      httpClientFactory: () => _cliente,
    );
    _instanciaPb!.baseURL = urlServidor;
    return _instanciaPb!;
  }

  String get urlServidor {
    final guardada = prefs.getString(_claveUrl);
    if (guardada != null && guardada.trim().isNotEmpty) {
      return guardada.trim().replaceAll(RegExp(r'/+$'), '');
    }
    return _urlPorDefecto.replaceAll(RegExp(r'/+$'), '');
  }

  String? get codigoGuardado {
    final c = prefs.getString(_claveCodigo);
    return (c == null || c.trim().isEmpty) ? null : c.trim().toUpperCase();
  }

  String urlFoto(String loteId, String archivo, {String? thumb}) {
    final base =
        '$urlServidor/api/files/lotes/$loteId/${Uri.encodeComponent(archivo)}';
    return thumb == null ? base : '$base?thumb=$thumb';
  }

  Future<void> guardarUrlServidor(String nuevaUrl) async {
    final limpia = nuevaUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (limpia.isEmpty) return;
    await prefs.setString(_claveUrl, limpia);
  }

  void cerrarCliente() {
    if (_instanciaPb == null) {
      _cliente.close();
    } else {
      _instanciaPb!.close();
    }
  }

  String _escaparFiltro(String valor) => valor.replaceAll("'", r"\'");

  Future<T> _ejecutar<T>(
    Future<T> Function() operacion, {
    Duration limite = const Duration(seconds: 8),
  }) async {
    try {
      return await operacion().timeout(limite);
    } on ClientException catch (error) {
      final datos = error.response['data'];
      throw ApiServidorException(
        statusCode: error.statusCode,
        mensaje:
            error.response['message']?.toString() ??
            'Error de conexión con PocketBase.',
        datos: datos is Map<String, dynamic> ? datos : const {},
      );
    } on TimeoutException {
      throw ApiServidorException(
        statusCode: 0,
        mensaje: 'Tiempo de espera agotado al contactar con PocketBase.',
      );
    }
  }

  Future<Map<String, dynamic>> _getJson(
    String ruta, {
    Map<String, String>? parametros,
    Duration limite = const Duration(seconds: 8),
  }) => _ejecutar(
    () => _pb.send<Map<String, dynamic>>(ruta, query: parametros ?? const {}),
    limite: limite,
  );

  Future<List<Map<String, dynamic>>> _obtenerListaCompleta(
    String coleccion, {
    String? filter,
    String? sort,
    String? expand,
  }) async {
    final registros = await _ejecutar(
      () => _pb
          .collection(coleccion)
          .getFullList(batch: 200, filter: filter, sort: sort, expand: expand),
    );
    return registros.map((registro) => registro.toJson()).toList();
  }

  Future<bool> comprobarServidor() async {
    try {
      await _getJson('/api/acopio/salud', limite: const Duration(seconds: 4));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> identificarProductor(String codigoCrudo) async {
    final codigo = codigoCrudo.trim().toUpperCase();
    if (codigo.isEmpty) {
      throw Exception('Ingresa tu código de productor (por ejemplo PRD-0001).');
    }

    final enLinea = await comprobarServidor();
    if (enLinea) {
      final resultado = await _getJson(
        '/api/collections/productores/records',
        parametros: {
          'page': '1',
          'perPage': '1',
          'filter': "codigo = '${_escaparFiltro(codigo)}'",
        },
      );
      final items = resultado['items'];
      if (items is! List || items.isEmpty) {
        throw Exception(
          'No existe un productor registrado con el código $codigo. Solicita tu registro en el centro.',
        );
      }
      await prefs.setString(_claveCodigo, codigo);
      await sincronizarDatos(codigo);
      return codigo;
    }

    final local = await db.obtenerProductor(codigo);
    if (local == null) {
      throw Exception(
        'Sin conexión con $urlServidor y este teléfono aún no tiene datos guardados para $codigo.',
      );
    }
    await prefs.setString(_claveCodigo, codigo);
    return codigo;
  }

  Future<void> cerrarIdentificacion() async {
    await prefs.remove(_claveCodigo);
  }

  String _texto(Map<String, dynamic> r, String campo) {
    final raw = r[campo];
    return raw == null ? '' : raw.toString();
  }

  int _entero(Map<String, dynamic> r, String campo) {
    final raw = r[campo];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }

  double? _numOpcional(Map<String, dynamic> r, String campo) {
    final raw = r[campo];
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString());
  }

  List<String> _listaTextos(Map<String, dynamic> r, String campo) {
    final raw = r[campo];
    if (raw is List) {
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  Future<void> sincronizarDatos(String codigoProductor) async {
    final resPrd = await _getJson(
      '/api/collections/productores/records',
      parametros: {
        'page': '1',
        'perPage': '1',
        'filter': "codigo = '${_escaparFiltro(codigoProductor)}'",
      },
    );
    final itemsPrd = resPrd['items'];
    if (itemsPrd is! List || itemsPrd.isEmpty) {
      throw Exception(
        'El código $codigoProductor ya no figura en el servidor.',
      );
    }

    final regPrd = Map<String, dynamic>.from(itemsPrd.first as Map);
    final idPrd = _texto(regPrd, 'id');
    final idSeguro = _escaparFiltro(idPrd);

    final respuestas = await Future.wait([
      _obtenerListaCompleta('productos', sort: 'nombre'),
      _obtenerListaCompleta(
        'lotes',
        filter: "productor = '$idSeguro'",
        sort: '-created',
        expand: 'producto',
      ),
      _obtenerListaCompleta(
        'eventos',
        filter: "lote.productor = '$idSeguro'",
        sort: 'fecha',
      ),
      _obtenerListaCompleta(
        'pagos',
        filter: "productor = '$idSeguro'",
        sort: '-fecha',
      ),
    ]);

    final listaProductos = respuestas[0];
    final listaLotes = respuestas[1];
    final listaEventos = respuestas[2];
    final listaPagos = respuestas[3];

    final nombresProductos = <String, String>{
      for (final p in listaProductos) _texto(p, 'id'): _texto(p, 'nombre'),
    };

    final ahoraTexto = Formato.fechaHora(DateTime.now().toIso8601String());

    final compProductor = ProductoresLocalCompanion.insert(
      id: idPrd,
      codigo: _texto(regPrd, 'codigo'),
      nombre: _texto(regPrd, 'nombre'),
      telefono: _texto(regPrd, 'telefono'),
      finca: Value(_texto(regPrd, 'finca')),
      totalAcreditado: Value(_numOpcional(regPrd, 'total_acreditado') ?? 0),
      totalPagado: Value(_numOpcional(regPrd, 'total_pagado') ?? 0),
      saldoPendiente: Value(_numOpcional(regPrd, 'saldo_pendiente') ?? 0),
      actualizadoEn: Value(ahoraTexto),
    );

    final compProductos = listaProductos
        .map(
          (p) => ProductosLocalCompanion.insert(
            id: _texto(p, 'id'),
            nombre: _texto(p, 'nombre'),
            precioKilo: _numOpcional(p, 'precio_kilo') ?? 0,
            diasVidaUtil: _entero(p, 'dias_vida_util'),
            existencia: Value(_numOpcional(p, 'existencia') ?? 0),
          ),
        )
        .toList();

    final compLotes = listaLotes.map((l) {
      final prodId = _texto(l, 'producto');
      String nombreProd = nombresProductos[prodId] ?? 'Producto';
      final expand = l['expand'];
      if (expand is Map && expand['producto'] is Map) {
        final expNombre = expand['producto']['nombre']?.toString() ?? '';
        if (expNombre.isNotEmpty) nombreProd = expNombre;
      }

      final fotos = _listaTextos(l, 'fotos');
      final pesoBruto = _numOpcional(l, 'peso_bruto');
      final fechaRec = _texto(l, 'fecha_recepcion');
      final calidad = _texto(l, 'calidad');
      final motivo = _texto(l, 'motivo_rechazo');
      final vencimiento = _texto(l, 'fecha_vencimiento');

      return LotesLocalCompanion.insert(
        id: _texto(l, 'id'),
        codigo: _texto(l, 'codigo'),
        productorCodigo: codigoProductor,
        productoId: prodId,
        productoNombre: nombreProd,
        estado: _texto(l, 'estado'),
        cantidadEstimada: _numOpcional(l, 'cantidad_estimada') ?? 0,
        fechaPrevista: _texto(l, 'fecha_prevista'),
        fechaRecepcion: Value(fechaRec.isEmpty ? null : fechaRec),
        pesoBruto: Value(
          (pesoBruto != null && pesoBruto > 0) ? pesoBruto : null,
        ),
        pesoRecipiente: Value(_numOpcional(l, 'peso_recipiente')),
        pesoNeto: Value(_numOpcional(l, 'peso_neto')),
        calidad: Value(calidad.isEmpty ? null : calidad),
        precioKilo: Value(_numOpcional(l, 'precio_kilo')),
        valor: Value(_numOpcional(l, 'valor') ?? 0),
        fechaVencimiento: Value(vencimiento.isEmpty ? null : vencimiento),
        motivoRechazo: Value(motivo.isEmpty ? null : motivo),
        fotosCsv: Value(fotos.join('|')),
        creadoEn: _texto(l, 'created'),
      );
    }).toList();

    final compEventos = listaEventos
        .map(
          (ev) => EventosLocalCompanion.insert(
            id: _texto(ev, 'id'),
            loteId: _texto(ev, 'lote'),
            estadoAnterior: Value(_texto(ev, 'estado_anterior')),
            estadoNuevo: _texto(ev, 'estado_nuevo'),
            fecha: _texto(ev, 'fecha'),
            detalle: Value(_texto(ev, 'detalle')),
          ),
        )
        .toList();

    final compPagos = listaPagos
        .map(
          (pg) => PagosLocalCompanion.insert(
            id: _texto(pg, 'id'),
            productorCodigo: codigoProductor,
            monto: _numOpcional(pg, 'monto') ?? 0,
            fecha: _texto(pg, 'fecha'),
            referencia: Value(_texto(pg, 'referencia')),
          ),
        )
        .toList();

    await db.guardarInstantaneaProductor(
      productor: compProductor,
      productos: compProductos,
      lotes: compLotes,
      eventos: compEventos,
      pagos: compPagos,
      codigoProductor: codigoProductor,
    );
  }

  Future<String> anunciarEntrega({
    required String codigoProductor,
    required String productoId,
    required double cantidadEstimada,
    required DateTime fechaPrevista,
    required List<XFile> fotos,
  }) async {
    if (fotos.length > 3) {
      throw Exception('Solo se pueden adjuntar hasta 3 fotografías por lote.');
    }

    final productorLocal = await db.obtenerProductor(codigoProductor);
    if (productorLocal == null) {
      throw Exception('Productor no identificado.');
    }

    final archivos = <http.MultipartFile>[];
    for (final foto in fotos) {
      archivos.add(
        http.MultipartFile.fromBytes(
          'fotos',
          await foto.readAsBytes(),
          filename: foto.name.isEmpty ? 'cosecha.jpg' : foto.name,
        ),
      );
    }
    final creado = await _ejecutar(
      () => _pb
          .collection('lotes')
          .create(
            body: {
              'productor': productorLocal.id,
              'producto': productoId,
              'cantidad_estimada': cantidadEstimada,
              'fecha_prevista': Formato.isoSoloFecha(fechaPrevista),
            },
            files: archivos,
          ),
      limite: const Duration(seconds: 20),
    );

    await sincronizarDatos(codigoProductor);
    return _texto(creado.toJson(), 'codigo');
  }

  Future<void> cancelarAnuncio({
    required String codigoProductor,
    required String loteId,
  }) async {
    await _ejecutar(
      () =>
          _pb.collection('lotes').update(loteId, body: {'estado': 'cancelado'}),
      limite: const Duration(seconds: 10),
    );
    await sincronizarDatos(codigoProductor);
  }
}
