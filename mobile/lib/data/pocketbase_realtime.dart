import 'dart:async';
import 'package:pocketbase/pocketbase.dart';

/// Mantiene una suscripción y reintenta si el servidor no estaba disponible.
class PocketbaseRealtime {
  PocketbaseRealtime._();

  static PocketBase? _pb;
  static Timer? _reintento;
  static bool _conectando = false;
  static final StreamController<Map<String, dynamic>> _lotesCambiosController =
      StreamController.broadcast();

  static Stream<Map<String, dynamic>> get lotesCambios =>
      _lotesCambiosController.stream;

  static void iniciar(String urlServidor) {
    if (_pb != null) return;
    _pb = PocketBase(urlServidor);
  }

  static Future<void> suscribirLotes(
    void Function(Map<String, dynamic>) onCambio,
  ) async {
    final cliente = _pb;
    if (cliente == null || _conectando) return;
    _conectando = true;
    try {
      final cancelar = await cliente.collection('lotes').subscribe('*', (
        evento,
      ) {
        if (!identical(_pb, cliente)) return;
        final datos = evento.record?.toJson() ?? const <String, dynamic>{};
        _lotesCambiosController.add(datos);
        onCambio(datos);
      });
      if (!identical(_pb, cliente)) await cancelar();
    } catch (_) {
      if (identical(_pb, cliente)) {
        try {
          await cliente.realtime.unsubscribe();
        } catch (_) {}
        if (!identical(_pb, cliente)) return;
        _reintento?.cancel();
        _reintento = Timer(const Duration(seconds: 10), () {
          suscribirLotes(onCambio);
        });
      }
    } finally {
      if (identical(_pb, cliente)) _conectando = false;
    }
  }

  static void suspender() {
    _reintento?.cancel();
    _reintento = null;
    final cliente = _pb;
    _pb = null;
    _conectando = false;
    if (cliente != null) {
      unawaited(cliente.realtime.unsubscribe().catchError((_) {}));
    }
  }
}
