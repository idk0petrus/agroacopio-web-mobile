import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/acopio_providers.dart';
import '../theme/app_theme.dart';

class MarcoPrincipal extends ConsumerWidget {
  const MarcoPrincipal({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  Future<void> _cambiarServidorDialog(
    BuildContext context,
    WidgetRef ref,
    String urlActual,
  ) async {
    final ctrl = TextEditingController(text: urlActual);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Servidor PocketBase', style: TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Dirección del servidor',
            hintText: 'http://192.168.1.45:8090',
            prefixIcon: Icon(Icons.web),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF888888))),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Aplicar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (res != null && res.isNotEmpty) {
      await ref.read(sesionProvider.notifier).cambiarServidor(res);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final productorAsync = ref.watch(productorActualProvider);
    final prd = productorAsync.valueOrNull;
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AgroAcopio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 2),
            Text(
              prd != null ? '${prd.nombre}  ·  ${prd.codigo}' : (sesion.codigoProductor ?? 'Productor'),
              style: TextStyle(fontSize: 13, color: Theme.of(context).brightness == Brightness.light ? const Color(0xFFB0D8B5) : const Color(0xFF81C784), fontWeight: FontWeight.w600),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: sesion.sincronizando ? null : () => ref.read(sesionProvider.notifier).refrescarAhora(),
            icon: sesion.sincronizando
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Servidor',
            onPressed: () => _cambiarServidorDialog(context, ref, sesion.urlServidor),
            icon: Icon(sesion.enLinea ? Icons.wifi : Icons.wifi_off, color: sesion.enLinea ? AppTheme.verdeTierra : Colors.redAccent),
          ),
          IconButton(
            tooltip: 'Salir',
            onPressed: () async {
              await ref.read(sesionProvider.notifier).salir();
              if (context.mounted) context.go('/acceso');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!sesion.enLinea)
            Container(
              width: double.infinity,
              color: Colors.amber.withOpacity(0.15),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, color: Colors.amber, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Sin conexión al servidor · Modo offline activo', style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.amber, fontSize: 13)),
                  ),
                  TextButton(
                    onPressed: () => ref.read(sesionProvider.notifier).refrescarAhora(),
                    child: const Text('Reintentar', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))],
        ),
        child: NavigationBar(
          height: 70,
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (indice) {
            navigationShell.goBranch(
              indice,
              initialLocation: indice == navigationShell.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.agriculture_outlined),
              selectedIcon: Icon(Icons.agriculture),
              label: 'Mis Lotes',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label: 'Mi Cuenta',
            ),
            NavigationDestination(
              icon: Icon(Icons.attach_money_outlined),
              selectedIcon: Icon(Icons.attach_money),
              label: 'Precios',
            ),
          ],
        ),
      ),
    );
  }
}
