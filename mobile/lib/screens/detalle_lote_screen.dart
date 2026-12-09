import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/app_database.dart';
import '../data/acopio_repository.dart';
import '../providers/acopio_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/etiqueta_estado.dart';

class DetalleLoteScreen extends ConsumerStatefulWidget {
  const DetalleLoteScreen({super.key, required this.loteId});

  final String loteId;

  @override
  ConsumerState<DetalleLoteScreen> createState() => _DetalleLoteScreenState();
}

class _DetalleLoteScreenState extends ConsumerState<DetalleLoteScreen> {
  @override
  Widget build(BuildContext context) {
    final loteAsync = ref.watch(detalleLoteProvider(widget.loteId));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.verdeBosque,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Detalle del lote', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
              background: Container(
                color: AppTheme.verdeBosque,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: AppTheme.amarilloTractor.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.agriculture, color: AppTheme.amarilloTractor, size: 40),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'AGROACOPIO',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: loteAsync.when(
              loading: () => SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: AppTheme.verdeCampo)),
              ),
              error: (err, _) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text('Error al cargar el lote', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.redAccent)),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => context.pop(),
                        icon: Icon(Icons.arrow_back, size: 18),
                        label: Text('Volver', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
              data: (lote) {
                if (lote == null) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.help_outline, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          const SizedBox(height: 16),
                          Text('Lote no encontrado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: () => context.pop(),
                            icon: Icon(Icons.arrow_back, size: 18),
                            label: Text('Volver', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return SliverToBoxAdapter(child: _construirContenido(context, lote));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/lotes'),
        icon: Icon(Icons.arrow_back, size: 20),
        label: Text('Volver', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: AppTheme.verdeCampo,
      ),
    );
  }

  Future<void> _confirmarCancelacion(LotesLocalData lote) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancelar anuncio'),
        content: Text('¿Deseas cancelar el anuncio ${lote.codigo}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Volver')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    try {
      await ref.read(sesionProvider.notifier).cancelarAnuncio(lote.id);
      await ref.read(sesionProvider.notifier).refrescarAhora();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anuncio cancelado.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensajeLegible(e))));
    }
  }

  Widget _construirContenido(BuildContext context, LotesLocalData lote) {
    final hijos = <Widget>[];

    hijos.add(
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: AppTheme.colorEtapa(lote.estado), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Text(
                lote.codigo,
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, fontFamily: 'monospace', color: Theme.of(context).colorScheme.onSurface),
              ),
            ],
          ),
          EtiquetaEstadoWidget(estado: lote.estado),
        ],
      ),
    );

    hijos.add(const SizedBox(height: 12));
    hijos.add(
      Text(
        lote.productoNombre,
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface),
      ),
    );
    hijos.add(const SizedBox(height: 6));
    hijos.add(
      Row(
        children: [
          Icon(Icons.calendar_today, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(
            'Llegada prevista: ${AppTheme.fechaCorta(lote.fechaPrevista)}',
            style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
    hijos.add(const SizedBox(height: 22));
    hijos.add(_seccionTitulo(context, 'PESOS Y VALOR'));
    hijos.add(_filaDato(context, Icons.scale, 'Peso bruto', '${lote.pesoBruto ?? 0} kg'));
    hijos.add(_filaDato(context, Icons.remove_circle_outline, 'Peso recipiente', '${lote.pesoRecipiente ?? 0} kg'));
    hijos.add(_filaDato(context, Icons.check_circle, 'Peso neto', AppTheme.kilos(lote.pesoNeto), esResaltado: true));
    if (lote.estado == 'aceptado') {
      hijos.add(_filaDato(context, Icons.stars, 'Calidad', lote.calidad ?? '-'));
      hijos.add(_filaDato(context, Icons.attach_money, 'Precio por kg', AppTheme.moneda(lote.precioKilo ?? 0)));
      hijos.add(_filaDato(context, Icons.attach_money, 'Valor acreditado', AppTheme.moneda(lote.valor), esResaltado: true));
    }
    if (lote.estado == 'rechazado') {
      hijos.add(_filaDato(context, Icons.info_outline, 'Motivo del rechazo', lote.motivoRechazo ?? '-'));
    }
    if (lote.fechaVencimiento != null && lote.fechaVencimiento!.isNotEmpty) {
      hijos.add(const SizedBox(height: 22));
      hijos.add(_seccionTitulo(context, 'VENCIMIENTO'));
      hijos.add(_filaDato(context, Icons.schedule, 'Vencimiento estimado', AppTheme.fechaCorta(lote.fechaVencimiento)));
    }
    if (lote.estado == 'anunciado') {
      hijos.add(const SizedBox(height: 16));
      hijos.add(OutlinedButton.icon(
        onPressed: ref.watch(sesionProvider).enLinea ? () => _confirmarCancelacion(lote) : null,
        icon: const Icon(Icons.cancel_outlined),
        label: const Text('Cancelar anuncio'),
      ));
    }
    hijos.add(const SizedBox(height: 22));
    hijos.add(_seccionTitulo(context, 'FOTOS DE LA ENTREGA'));
    hijos.add(_galeriaFotos(context, lote));
    hijos.add(const SizedBox(height: 22));
    hijos.add(_seccionTitulo(context, 'HISTORIAL DE ETAPAS'));
    hijos.add(_historialEventos(context));
    hijos.add(const SizedBox(height: 30));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: hijos,
    );
  }

  Widget _seccionTitulo(BuildContext context, String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            color: AppTheme.amarilloTractor,
          ),
          const SizedBox(width: 10),
          Text(
            titulo,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _filaDato(BuildContext context, IconData icono, String etiqueta, String valor, {bool esResaltado = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: esResaltado ? AppTheme.amarilloTractor.withOpacity(0.08) : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: esResaltado ? AppTheme.amarilloTractor.withOpacity(0.3) : Colors.grey.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: esResaltado ? AppTheme.amarilloTractor.withOpacity(0.15) : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, size: 20, color: esResaltado ? AppTheme.amarilloTractor : Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: esResaltado ? AppTheme.amarilloTractor : Theme.of(context).colorScheme.onSurface,
                    fontFamily: esResaltado ? 'monospace' : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _galeriaFotos(BuildContext context, LotesLocalData lote) {
    final fotos = lote.listaFotos;
    if (fotos.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.image_not_supported, size: 56, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 12),
            Text('Sin fotografías', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: fotos.length,
        itemBuilder: (context, index) {
          return Container(
            width: 110,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                '${ref.read(acopioRepositoryProvider).urlServidor}/api/files/lotes/${lote.id}/${Uri.encodeComponent(fotos[index])}?thumb=480x0',
                fit: BoxFit.cover,
                width: 110,
                height: 110,
                errorBuilder: (_, __, ___) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Icon(Icons.broken_image, size: 32, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _historialEventos(BuildContext context) {
    final eventosAsync = ref.watch(eventosLoteProvider(widget.loteId));
    return eventosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.verdeCampo)),
      error: (_, __) => const SizedBox(),
      data: (eventos) {
        if (eventos.isEmpty) return const SizedBox();
        final eventosHijos = <Widget>[];
        for (final ev in eventos) {
          eventosHijos.add(
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.withOpacity(0.06)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppTheme.colorEtapa(ev.estadoNuevo).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      ev.estadoNuevo == 'aceptado' ? Icons.check_circle : Icons.info,
                      size: 18,
                      color: AppTheme.colorEtapa(ev.estadoNuevo),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppTheme.etiquetaDe(ev.estadoNuevo),
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                AppTheme.fechaCorta(ev.fecha),
                                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontFamily: 'monospace'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ev.detalle.isNotEmpty ? ev.detalle : 'Cambio de etapa registrado',
                          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: eventosHijos,
        );
      },
    );
  }
}
