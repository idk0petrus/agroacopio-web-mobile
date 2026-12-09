import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/acopio_providers.dart';
import '../theme/app_theme.dart';

class CuentaScreen extends ConsumerWidget {
  const CuentaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productorAsync = ref.watch(productorActualProvider);
    final pagosAsync = ref.watch(pagosProductorProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(sesionProvider.notifier).refrescarAhora(),
        color: AppTheme.verdeCampo,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.verdeBosque.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.account_balance_wallet, color: Theme.of(context).colorScheme.primary, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Mi Cuenta',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estado de tus entregas y pagos',
                    style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                  ),
                ],
              ),
            ),
            productorAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.verdeCampo)),
              error: (e, _) => Text('Error: $e'),
              data: (prd) {
                if (prd == null) {
                  return Text('Sin datos de cuenta disponibles.');
                }
                final saldoPositivo = prd.saldoPendiente > 0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: AppTheme.verdeBosque.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo pendiente por cobrar',
                            style: TextStyle(fontSize: 14, color: Color(0xFFB0D8B5), fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppTheme.moneda(prd.saldoPendiente),
                            style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: saldoPositivo ? Colors.white.withOpacity(0.2) : Colors.greenAccent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              saldoPositivo ? 'Tienes saldo a cobrar' : 'Al día',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _tarjetaResumen(
                            context,
                            icono: Icons.attach_money,
                            titulo: 'Total acreditado',
                            valor: AppTheme.moneda(prd.totalAcreditado),
                            color: AppTheme.verdeCampo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _tarjetaResumen(
                            context,
                            icono: Icons.payment,
                            titulo: 'Total pagado',
                            valor: AppTheme.moneda(prd.totalPagado),
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Pagos recibidos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            pagosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.verdeCampo)),
              error: (e, _) => Text('Error cargando pagos: $e'),
              data: (pagos) {
                if (pagos.isEmpty) {
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.payments_outlined, size: 64, color: Color(0xFFCCCCCC)),
                          const SizedBox(height: 16),
                          Text('Sin pagos registrados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          Text(
                            'Todavía no registras pagos liquidados en tu cuenta.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final pg in pagos)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
                          border: Border.all(color: Colors.grey.withOpacity(0.08)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.amarilloTractor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.payments, color: AppTheme.amarilloTractor, size: 24),
                          ),
                          title: Text(
                            AppTheme.moneda(pg.monto),
                            style: TextStyle(fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface),
                          ),
                          subtitle: Text(
                            pg.referencia.isNotEmpty ? pg.referencia : 'Pago en caja del centro',
                            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                          trailing: Text(
                            AppTheme.fechaCorta(pg.fecha),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.verdeCampo, fontFamily: 'monospace'),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaResumen(BuildContext context, {required IconData icono, required String titulo, required String valor, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        border: Border.all(color: Colors.grey.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            valor,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color),
          ),
        ],
      ),
    );
  }
}
