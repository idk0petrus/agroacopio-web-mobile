import 'dart:async';
import 'package:pocketbase/pocketbase.dart';

class PocketbaseRealtime {
  PocketbaseRealtime._();

  static PocketBase? _pb;
  static final StreamController<Map<String, dynamic>> _lotesCambiosController =
      StreamController.broadcast();

  static Stream<Map<String, dynamic>> get lotesCambios =>
      _lotesCambiosController.stream;

  static void iniciar(String urlServidor) {
    if (_pb != null) return;
    _pb = PocketBase(urlServidor);
  }

  static void suscribirLotes(void Function(Map<String, dynamic>) onCambio) {
    if (_pb == null) return;
    _pb!.collection('lotes').subscribe('*', (evento) {
      final datos = evento.record?.toJson();
      onCambio(datos ?? const {});
    });
  }

  static void suspender() {
    _pb = null;
  }
}
