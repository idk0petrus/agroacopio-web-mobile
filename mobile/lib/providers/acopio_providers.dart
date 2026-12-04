import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/acopio_repository.dart';
import '../data/app_database.dart';
import '../data/pocketbase_realtime.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Inicializado en main.dart');
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final acopioRepositoryProvider = Provider<AcopioRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final repo = AcopioRepository(db: db, prefs: prefs);
  ref.onDispose(repo.cerrarCliente);
  return repo;
});

class SesionEstado {
  const SesionEstado({
    this.codigoProductor,
    this.enLinea = false,
    this.sincronizando = false,
    this.urlServidor = '',
    this.ultimoMensajeError,
  });

  final String? codigoProductor;
  final bool enLinea;
  final bool sincronizando;
  final String urlServidor;
  final String? ultimoMensajeError;

  bool get identificado => codigoProductor != null && codigoProductor!.isNotEmpty;

  SesionEstado copyWith({
    String? codigoProductor,
    bool limpiarCodigo = false,
    bool? enLinea,
    bool? sincronizando,
    String? urlServidor,
    String? ultimoMensajeError,
    bool limpiarError = false,
  }) {
    return SesionEstado(
      codigoProductor: limpiarCodigo ? null : (codigoProductor ?? this.codigoProductor),
      enLinea: enLinea ?? this.enLinea,
      sincronizando: sincronizando ?? this.sincronizando,
      urlServidor: urlServidor ?? this.urlServidor,
      ultimoMensajeError: limpiarError ? null : (ultimoMensajeError ?? this.ultimoMensajeError),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SesionEstado &&
      other.codigoProductor == codigoProductor &&
      other.enLinea == enLinea &&
      other.sincronizando == sincronizando &&
      other.urlServidor == urlServidor &&
      other.ultimoMensajeError == ultimoMensajeError;

  @override
  int get hashCode =>
      Object.hash(codigoProductor, enLinea, sincronizando, urlServidor, ultimoMensajeError);
}

class SesionNotifier extends Notifier<SesionEstado> {
  Timer? _temporizador;

  @override
  SesionEstado build() {
    final repo = ref.watch(acopioRepositoryProvider);
    _temporizador?.cancel();
    _temporizador = Timer.periodic(
      const Duration(seconds: 30),
      (_) => verificarConexionYSincronizar(),
    );
    ref.onDispose(() {
      _temporizador?.cancel();
      PocketbaseRealtime.suspender();
    });

    final urlServidor = repo.urlServidor;
    if (urlServidor.isNotEmpty) {
      PocketbaseRealtime.iniciar(urlServidor);
      PocketbaseRealtime.suscribirLotes((_) {
        verificarConexionYSincronizar();
      });
    }

    Future.microtask(verificarConexionYSincronizar);

    return SesionEstado(
      codigoProductor: repo.codigoGuardado,
      urlServidor: repo.urlServidor,
      enLinea: false,
    );
  }

  Future<void> verificarConexionYSincronizar() async {
    final repo = ref.read(acopioRepositoryProvider);
    final disponible = await repo.comprobarServidor();
    if (!disponible) {
      if (state.enLinea) {
        state = state.copyWith(enLinea: false);
      }
      return;
    }

    final codigo = state.codigoProductor;
    if (codigo != null && codigo.isNotEmpty) {
      try {
        await repo.sincronizarDatos(codigo);
        state = state.copyWith(enLinea: true, limpiarError: true);
      } catch (e) {
        state = state.copyWith(
          enLinea: false,
          ultimoMensajeError: mensajeLegible(e),
        );
      }
    } else {
      state = state.copyWith(enLinea: true, limpiarError: true);
    }
  }

  Future<void> refrescarAhora() async {
    final codigo = state.codigoProductor;
    if (codigo == null || codigo.isEmpty) {
      await verificarConexionYSincronizar();
      return;
    }
    final repo = ref.read(acopioRepositoryProvider);
    state = state.copyWith(sincronizando: true, limpiarError: true);
    try {
      final hayRed = await repo.comprobarServidor();
      if (!hayRed) {
        state = state.copyWith(enLinea: false, sincronizando: false);
        return;
      }
      await repo.sincronizarDatos(codigo);
      state = state.copyWith(enLinea: true, sincronizando: false, limpiarError: true);
    } catch (e) {
      state = state.copyWith(
        enLinea: false,
        sincronizando: false,
        ultimoMensajeError: mensajeLegible(e),
      );
    }
  }

  Future<void> entrarConCodigo(String codigoIngresado) async {
    final repo = ref.read(acopioRepositoryProvider);
    state = state.copyWith(sincronizando: true, limpiarError: true);
    try {
      final codigo = await repo.identificarProductor(codigoIngresado);
      final hayRed = await repo.comprobarServidor();
      state = state.copyWith(
        codigoProductor: codigo,
        enLinea: hayRed,
        sincronizando: false,
        limpiarError: true,
      );
    } catch (e) {
      state = state.copyWith(
        sincronizando: false,
        ultimoMensajeError: mensajeLegible(e),
      );
      rethrow;
    }
  }

  Future<void> cambiarServidor(String nuevaUrl) async {
    final repo = ref.read(acopioRepositoryProvider);
    await repo.guardarUrlServidor(nuevaUrl);
    state = state.copyWith(urlServidor: repo.urlServidor, enLinea: false);
    PocketbaseRealtime.suspender();
    final urlServidor = repo.urlServidor;
    if (urlServidor.isNotEmpty) {
      PocketbaseRealtime.iniciar(urlServidor);
      PocketbaseRealtime.suscribirLotes((_) {
        verificarConexionYSincronizar();
      });
    }
    await verificarConexionYSincronizar();
  }

  Future<void> salir() async {
    final repo = ref.read(acopioRepositoryProvider);
    await repo.cerrarIdentificacion();
    state = state.copyWith(limpiarCodigo: true, limpiarError: true);
  }

  Future<String> anunciarLote({
    required String productoId,
    required double cantidadEstimada,
    required DateTime fechaPrevista,
    required List<XFile> fotos,
  }) async {
    final codigo = state.codigoProductor;
    if (!state.enLinea || codigo == null) {
      throw Exception('Se requiere conexión con el servidor para anunciar entregas.');
    }
    final repo = ref.read(acopioRepositoryProvider);
    return repo.anunciarEntrega(
      codigoProductor: codigo,
      productoId: productoId,
      cantidadEstimada: cantidadEstimada,
      fechaPrevista: fechaPrevista,
      fotos: fotos,
    );
  }

  Future<void> cancelarAnuncio(String loteId) async {
    final codigo = state.codigoProductor;
    if (!state.enLinea || codigo == null) {
      throw Exception('Se requiere conexión con el servidor para cancelar un anuncio.');
    }
    final repo = ref.read(acopioRepositoryProvider);
    await repo.cancelarAnuncio(codigoProductor: codigo, loteId: loteId);
  }
}

final sesionProvider = NotifierProvider<SesionNotifier, SesionEstado>(
  SesionNotifier.new,
);

class FiltroEtapaNotifier extends Notifier<String> {
  @override
  String build() => '';

  void seleccionar(String nuevaEtapa) {
    state = nuevaEtapa;
  }
}

final filtroEtapaProvider = NotifierProvider<FiltroEtapaNotifier, String>(
  FiltroEtapaNotifier.new,
);

final productorActualProvider = StreamProvider<ProductoresLocalData?>((ref) {
  final codigo = ref.watch(sesionProvider.select((s) => s.codigoProductor));
  if (codigo == null || codigo.isEmpty) {
    return Stream.value(null);
  }
  return ref.watch(databaseProvider).observarProductor(codigo);
});

final productosCatalogoProvider = StreamProvider<List<ProductosLocalData>>((ref) {
  return ref.watch(databaseProvider).observarProductos();
});

final lotesProductorProvider = StreamProvider<List<LotesLocalData>>((ref) {
  final codigo = ref.watch(sesionProvider.select((s) => s.codigoProductor));
  if (codigo == null || codigo.isEmpty) {
    return Stream.value(const []);
  }
  return ref.watch(databaseProvider).observarLotesDe(codigo);
});

final lotesFiltradosProvider = Provider<AsyncValue<List<LotesLocalData>>>((ref) {
  final etapa = ref.watch(filtroEtapaProvider);
  return ref.watch(lotesProductorProvider).whenData(
        (lista) => etapa.isEmpty
            ? lista
            : lista.where((l) => l.estado == etapa).toList(),
      );
});

final detalleLoteProvider =
    StreamProvider.family<LotesLocalData?, String>((ref, loteId) {
  return ref.watch(databaseProvider).observarLotePorId(loteId);
});

final eventosLoteProvider =
    StreamProvider.family<List<EventosLocalData>, String>((ref, loteId) {
  return ref.watch(databaseProvider).observarEventosDeLote(loteId);
});

final pagosProductorProvider = StreamProvider<List<PagosLocalData>>((ref) {
  final codigo = ref.watch(sesionProvider.select((s) => s.codigoProductor));
  if (codigo == null || codigo.isEmpty) {
    return Stream.value(const []);
  }
  return ref.watch(databaseProvider).observarPagosDe(codigo);
});
