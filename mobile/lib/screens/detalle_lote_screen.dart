import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/app_database.dart';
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
    final eventosAsync = ref.watch(eventosLoteProvider(widget.loteId));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.verdeBosque,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Detalle del lote', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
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
                          color: AppTheme.naranjaSol.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.agriculture, color: AppTheme.naranjaSol, size: 40),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'AGROACOPIO',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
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
                child: Center(child: CircularProgressIndicator(color: AppTheme.verdeTierra)),
              ),
              error: (err, _) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text('Error al cargar el lote', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.redAccent)),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Volver', style: TextStyle(fontWeight: FontWeight.w700)),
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
                          const Icon(Icons.help_outline, size: 64, color: Color(0xFF888888)),
                          const SizedBox(height: 16),
                          const Text('Lote no encontrado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF333333))),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.arrow_back, size: 18),
                            label: const Text('Volver', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(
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
                              decoration: BoxDecoration(color: AppTheme.colorEtapa(lote.estado), shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              lote.codigo,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, fontFamily: 'monospace', color: Color(0xFF222222)),
                            ),
                          ],
                        ),
                        EtiquetaEstadoWidget(estado: lote.estado),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      lote.productoNombre,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF222222)),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: Color(0xFF999999)),
                        const SizedBox(width: 8),
                        Text(
                          'Llegada prevista: ${AppTheme.fechaCorta(lote.fechaPrevista)}',
                          style: const TextStyle(fontSize: 14, color: Color(0xFF888888)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _seccionTitulo(context, 'PESOS Y VALOR'),
                    _filaDato(context, Icons.scale, 'Peso bruto', '${lote.pesoBruto ?? 0} kg'),
                    _filaDato(context, Icons.remove_circle_outline, 'Peso recipiente', '${lote.pesoRecipiente ?? 0} kg'),
                    _filaDato(context, Icons.check_circle, 'Peso neto', AppTheme.kilos(lote.pesoNeto), esResaltado: true),
                    if (lote.estado == 'aceptado') ...[
                      _filaDato(context, Icons.stars, 'Calidad', lote.calidad ?? '-'),
                      _filaDato(context, Icons.attach_money, 'Precio por kg', AppTheme.moneda(lote.precioKilo ?? 0)),
                      _filaDato(context, Icons.attach_money, 'Valor acreditado', AppTheme.moneda(lote.valor), esResaltado: true),
                    ],
                    const SizedBox(height: 22),
                    _seccionTitulo(context, 'VENCIMIENTO Y EXISTENCIA'),
                    _filaDato(context, Icons.schedule, 'Vencimiento estimado', lote.fechaVencimiento ?? '-'),
                    _filaDato(context, Icons.warning, 'Vencido', lote.fechaVencimiento != null ? 'No' : 'Sí'),
                    _filaDato(context, Icons.inventory, 'Stock disponible', '${AppTheme.kilos(lote.pesoNeto)}', esResaltado: true),
                    const SizedBox(height: 22),
                    _seccionTitulo(context, 'FOTOS DE LA ENTREGA'),
                    _galeriaFotos(context, lote),
                    const SizedBox(height: 22),
                    _seccionTitulo(context, 'HISTORIAL DE ETAPAS'),
                    _historialEventos(context, eventosAsync),
                    const SizedBox(height: 30),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/lotes'),
        icon: const Icon(Icons.arrow_back, size: 20),
        label: const Text('Volver', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: AppTheme.verdeTierra,
      ),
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
            color: AppTheme.naranjaSol,
          ),
          const SizedBox(width: 10),
          Text(
            titulo,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF333333), letterSpacing: 0.5),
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
        color: esResaltado ? AppTheme.naranjaSol.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: esResaltado ? AppTheme.naranjaSol.withOpacity(0.3) : Colors.grey.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: esResaltado ? AppTheme.naranjaSol.withOpacity(0.15) : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, size: 20, color: esResaltado ? AppTheme.naranjaSol : const Color(0xFF999999)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: TextStyle(fontSize: 13, color: const Color(0xFF999999), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: esResaltado ? AppTheme.naranjaSol : const Color(0xFF222222),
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
            const Icon(Icons.image_not_supported, size: 56, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 12),
            Text('Sin fotografías', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF888888))),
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
                  color: const Color(0xFFEEEEEE),
                  child: const Icon(Icons.broken_image, size: 32, color: Color(0xFF999999)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _historialEventos(BuildContext context, AsyncValue<List<EventosLocalData>> eventosAsync) {
    return eventosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.verdeTierra)),
      error: (_, __) => const SizedBox(),
      data: (eventos) {
        if (eventos.isEmpty) return const SizedBox();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final ev in eventos)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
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
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF222222)),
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
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF888888), fontFamily: 'monospace'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ev.detalle.isNotEmpty ? ev.detalle : 'Cambio de etapa registrado',
                            style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
