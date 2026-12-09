import 'package:flutter_test/flutter_test.dart';
import 'package:agroacopio/utilidades/formato.dart';

void main() {
  test('Formateo de moneda, kilos y fechas de AgroAcopio', () {
    expect(Formato.moneda(1250.5), '\$1250.50');
    expect(Formato.kilos(80), '80 kg');
    expect(Formato.kilos(12.75), '12.75 kg');
    expect(Formato.fechaCorta('2026-12-02 00:00:00.000Z'), '02/12/2026');
    expect(Formato.etiquetaDe('en_control'), 'En control');
  });
}
