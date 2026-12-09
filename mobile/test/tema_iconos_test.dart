import 'package:agroacopio/main.dart';
import 'package:agroacopio/router.dart';
import 'package:agroacopio/widgets/icono_producto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('La aplicación sigue el tema del sistema al cambiar', (tester) async {
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('Prueba')))]);
    addTearDown(router.dispose);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(ProviderScope(overrides: [routerProvider.overrideWithValue(router)], child: const AgroAcopioApp()));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Prueba'))).brightness, Brightness.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Prueba'))).brightness, Brightness.dark);
  });

  testWidgets('Los productos usan sus ilustraciones correspondientes', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Column(children: [
      IconoProducto(nombre: 'Tomate Vivero'), IconoProducto(nombre: 'Plátano Vianda'),
      IconoProducto(nombre: 'Mango Bizcochuelo'), IconoProducto(nombre: 'Calabaza Criolla'),
    ]))));
    await tester.pumpAndSettle();
    final images = tester.widgetList<Image>(find.byType(Image)).map((i) => (i.image as AssetImage).assetName).toList();
    expect(images, ['assets/productos/tomate.png', 'assets/productos/platano.png', 'assets/productos/mango.png', 'assets/productos/calabaza.png']);
    expect(tester.takeException(), isNull);
  });
}
