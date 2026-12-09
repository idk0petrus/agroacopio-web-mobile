import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/acopio_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/etiqueta_estado.dart';
import '../widgets/icono_producto.dart';

class LotesScreen extends ConsumerWidget {
  const LotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final etapaActiva = ref.watch(filtroEtapaProvider);
    final lotesAsync = ref.watch(lotesFiltradosProvider);
    final productorAsync = ref.watch(productorActualProvider);
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF103D25), Color(0xFF21663C)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.verdeBosque.withOpacity(.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hola, productor',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.8),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                sesion.codigoProductor ?? 'AgroAcopio',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Saldo pendiente',
                                style: TextStyle(
                                  color: Color(0xFFCFDFCA),
                                  fontSize: 12,
                                ),
                              ),
                              productorAsync.when(
                                data: (productor) => Text(
                                  productor == null
                                      ? '—'
                                      : AppTheme.moneda(
                                          productor.saldoPendiente,
                                        ),
                                  style: const TextStyle(
                                    color: Color(0xFFFFD65A),
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                loading: () => const Text(
                                  'Consultando...',
                                  style: TextStyle(color: Colors.white),
                                ),
                                error: (_, _) => const Text(
                                  'No disponible',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.agriculture,
                          size: 62,
                          color: Color(0xFFD0B149),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: sesion.enLinea
                          ? () => context.push('/lotes/anunciar')
                          : null,
                      icon: const Icon(Icons.add_box_outlined),
                      label: Text(
                        sesion.enLinea
                            ? 'Anunciar entrega'
                            : 'Sin conexión · anuncio no disponible',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppTheme.verdeBosque.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.agriculture,
                          color: AppTheme.verdeBosque,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mis Lotes',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Gestiona tus entregas de cosecha',
                              style: TextStyle(
                                fontSize: 14,
                                color: color.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: SizedBox(
                    height: 46,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: _filtroChip(
                            context,
                            'Todas',
                            etapaActiva.isEmpty,
                            () => ref
                                .read(filtroEtapaProvider.notifier)
                                .seleccionar(''),
                          ),
                        ),
                        for (final est in [
                          'anunciado',
                          'recibido',
                          'en_control',
                          'aceptado',
                          'rechazado',
                          'cancelado',
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: _filtroChip(
                              context,
                              AppTheme.etiquetaDe(est),
                              etapaActiva == est,
                              () => ref
                                  .read(filtroEtapaProvider.notifier)
                                  .seleccionar(est),
                              colorEtapa: AppTheme.colorEtapa(est),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: lotesAsync.when(
              loading: () => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppTheme.verdeCampo),
                      const SizedBox(height: 16),
                      Text(
                        'Sincronizando lotes...',
                        style: TextStyle(
                          color: color.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              error: (err, _) => SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error al cargar lotes',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          err.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF888888),
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () =>
                              ref.invalidate(lotesProductorProvider),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text(
                            'Reintentar',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (lista) {
                if (lista.isEmpty) {
                  final acciones = <Widget>[];
                  if (sesion.enLinea) {
                    acciones.add(
                      FilledButton.icon(
                        onPressed: () => context.push('/lotes/anunciar'),
                        icon: const Icon(Icons.add_box, size: 20),
                        label: const Text(
                          'Anunciar entrega',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    );
                  }
                  return SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppTheme.verdeCampo.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.agriculture_outlined,
                                size: 64,
                                color: AppTheme.verdeCampo,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Sin lotes registrados',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF212121),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Aún no tienes entregas en esta etapa. Anuncia tu primera cosecha.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: color.onSurface.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 26),
                            ...acciones,
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.only(bottom: 100),
                  sliver: SliverList.builder(
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final lote = lista[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GestureDetector(
                          onTap: () =>
                              context.push('/lotes/detalle/${lote.id}'),
                          child: _tarjetaLote(context, lote),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: sesion.enLinea
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/lotes/anunciar'),
              icon: const Icon(Icons.add_box_outlined, size: 22),
              label: const Text(
                'Anunciar entrega',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              backgroundColor: AppTheme.amarilloTractor,
            )
          : FloatingActionButton.extended(
              onPressed: null,
              icon: const Icon(Icons.add_box_outlined, size: 22),
              label: const Text(
                'Sin conexión',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              backgroundColor: Colors.grey,
            ),
    );
  }

  Widget _filtroChip(
    BuildContext context,
    String label,
    bool seleccionado,
    VoidCallback onTap, {
    Color? colorEtapa,
  }) {
    final colorSeleccionado = colorEtapa ?? AppTheme.verdeCampo;
    return FilterChip(
      selected: seleccionado,
      onSelected: (_) => onTap(),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      backgroundColor: seleccionado
          ? colorSeleccionado.withOpacity(0.15)
          : Colors.grey.withOpacity(0.08),
      selectedColor: colorSeleccionado.withOpacity(0.2),
      checkmarkColor: colorSeleccionado,
      labelStyle: TextStyle(
        color: seleccionado ? colorSeleccionado : const Color(0xFF666666),
        fontWeight: FontWeight.w800,
      ),
      side: BorderSide(
        color: seleccionado ? colorSeleccionado : Colors.transparent,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    );
  }

  Widget _tarjetaLote(BuildContext context, dynamic lote) {
    final colorEtapa = AppTheme.colorEtapa(lote.estado);
    final esAceptado = lote.estado == 'aceptado';

    final valorWidget = esAceptado
        ? Text(
            AppTheme.moneda(lote.valor),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.verdeCampo,
            ),
          )
        : const Text(
            '-',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF888888),
            ),
          );

    final pesoTexto = lote.pesoNeto != null
        ? AppTheme.kilos(lote.pesoNeto)
        : 'Est. ${AppTheme.kilos(lote.cantidadEstimada)}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colorEtapa,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      lote.codigo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        fontFamily: 'monospace',
                        color: Color(0xFF212121),
                      ),
                    ),
                  ],
                ),
                EtiquetaEstadoWidget(estado: lote.estado),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconoProducto(nombre: lote.productoNombre),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lote.productoNombre,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF212121),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 14,
                            color: Color(0xFF999999),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Previsto: ${AppTheme.fechaCorta(lote.fechaPrevista)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF888888),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: esAceptado
                        ? AppTheme.verdeCampo.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    esAceptado ? 'Aceptado' : AppTheme.etiquetaDe(lote.estado),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: esAceptado ? AppTheme.verdeCampo : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withOpacity(0.06)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Peso',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pesoTexto,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF212121),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Valor',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      valorWidget,
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
