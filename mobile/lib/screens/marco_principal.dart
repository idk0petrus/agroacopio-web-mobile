import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/acopio_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/etiqueta_estado.dart';

class MarcoPrincipal extends ConsumerStatefulWidget {
  const MarcoPrincipal({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MarcoPrincipal> createState() => _MarcoPrincipalState();
}

class _MarcoPrincipalState extends ConsumerState<MarcoPrincipal> {
  @override
  Widget build(BuildContext context) {
    final sesion = ref.watch(sesionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AgroAcopio',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            Text(
              sesion.codigoProductor ?? 'Productor',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFFB0D8B5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Servidor',
            onPressed: () => _mostrarServidorDialog(context, ref),
            icon: Icon(
              sesion.enLinea ? Icons.wifi : Icons.wifi_off,
              color: sesion.enLinea ? AppTheme.amarilloSol : Colors.redAccent,
            ),
          ),
          IconButton(
            tooltip: 'Salir',
            onPressed: () async {
              await ref.read(sesionProvider.notifier).salir();
              if (context.mounted) context.go('/acceso');
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      drawer: _dibujarDrawer(context, ref, sesion),
      body: Column(
        children: [
          if (!sesion.enLinea)
            FranjaSinConexion(
              actualizadoEn: '',
              onReintentar: () => ref.read(sesionProvider.notifier).refrescarAhora(),
            ),
          Expanded(child: widget.navigationShell),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          height: 70,
          selectedIndex: widget.navigationShell.currentIndex,
          onDestinationSelected: (indice) {
            widget.navigationShell.goBranch(
              indice,
              initialLocation: indice == widget.navigationShell.currentIndex,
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

  Widget _dibujarDrawer(BuildContext context, WidgetRef ref, dynamic sesion) {
    return Drawer(
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: AppTheme.verdeBosque),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.amarilloTractor,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        'assets/marca_campo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'AgroAcopio',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sesion.codigoProductor ?? 'Productor',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFB0D8B5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.agriculture,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'Mis Lotes',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              selected: widget.navigationShell.currentIndex == 0,
              onTap: () {
                Navigator.pop(context);
                widget.navigationShell.goBranch(0);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.account_balance_wallet,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'Mi Cuenta',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              selected: widget.navigationShell.currentIndex == 1,
              onTap: () {
                Navigator.pop(context);
                widget.navigationShell.goBranch(1);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.attach_money,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'Precios',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              selected: widget.navigationShell.currentIndex == 2,
              onTap: () {
                Navigator.pop(context);
                widget.navigationShell.goBranch(2);
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.refresh,
                color: AppTheme.amarilloTractor,
              ),
              title: Text(
                'Sincronizar Ahora',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.pop(context);
                ref.read(sesionProvider.notifier).refrescarAhora();
              },
            ),
            ListTile(
              leading: Icon(Icons.settings, color: Theme.of(context).colorScheme.onSurfaceVariant),
              title: Text(
                'Configurar Servidor',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.pop(context);
                _mostrarServidorDialog(context, ref);
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.redAccent),
              title: Text(
                'Cambiar productor',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.redAccent,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(sesionProvider.notifier).salir();
                if (context.mounted) context.go('/acceso');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarServidorDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController(
      text: ref.read(sesionProvider).urlServidor,
    );
    showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Servidor PocketBase',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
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
            child: Text(
              'Cancelar',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          FilledButton(
            onPressed: () {
              final nueva = ctrl.text.trim();
              if (nueva.isNotEmpty) {
                ref.read(sesionProvider.notifier).cambiarServidor(nueva);
                Navigator.pop(ctx);
              }
            },
            child: Text(
              'Aplicar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
