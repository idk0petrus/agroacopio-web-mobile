import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../data/acopio_repository.dart';
import '../providers/acopio_providers.dart';
import '../theme/app_theme.dart';

class AnunciarEntregaScreen extends ConsumerStatefulWidget {
  const AnunciarEntregaScreen({super.key});

  @override
  ConsumerState<AnunciarEntregaScreen> createState() => _AnunciarEntregaScreenState();
}

class _AnunciarEntregaScreenState extends ConsumerState<AnunciarEntregaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadCtrl = TextEditingController();
  final _picker = ImagePicker();

  String? _productoId;
  DateTime _fechaPrevista = DateTime.now();
  final List<XFile> _fotos = [];
  bool _guardando = false;

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final soloHoy = DateTime(hoy.year, hoy.month, hoy.day);
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fechaPrevista.isBefore(soloHoy) ? soloHoy : _fechaPrevista,
      firstDate: soloHoy,
      lastDate: soloHoy.add(const Duration(days: 90)),
    );
    if (elegida != null) {
      setState(() => _fechaPrevista = elegida);
    }
  }

  Future<void> _agregarFoto(ImageSource origen) async {
    if (_fotos.length >= 3) return;
    final archivo = await _picker.pickImage(
      source: origen,
      imageQuality: 80,
      maxWidth: 1400,
    );
    if (archivo != null) {
      setState(() => _fotos.add(archivo));
    }
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_productoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona el producto a entregar.')),
      );
      return;
    }
    setState(() => _guardando = true);
    try {
      final kilos = double.parse(_cantidadCtrl.text.replaceAll(',', '.'));
      final codigoAsignado = await ref.read(sesionProvider.notifier).anunciarLote(
            productoId: _productoId!,
            cantidadEstimada: kilos,
            fechaPrevista: _fechaPrevista,
            fotos: _fotos,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Entrega anunciada con código $codigoAsignado', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: AppTheme.verdeCampo,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensajeLegible(e)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productosAsync = ref.watch(productosCatalogoProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Nuevo anuncio', style: TextStyle(fontWeight: FontWeight.w900)),
        leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: productosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.verdeCampo)),
        error: (e, _) => Center(child: Text('Error cargando productos: $e')),
        data: (productos) {
          if (_productoId == null && productos.isNotEmpty) {
            _productoId = productos.first.id;
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppTheme.verdeBosque.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(Icons.eco_outlined, color: Theme.of(context).colorScheme.primary, size: 40),
                  ),
                  const SizedBox(height: 16),
                  Text('Anunciar cosecha', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
                  const SizedBox(height: 8),
                  Text(
                    'Registra tu entrega antes de llegar al centro de acopio',
                    style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shadowColor: Colors.black.withOpacity(0.06),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String>(
                            value: _productoId,
                            decoration: InputDecoration(
                              labelText: 'Producto de la cosecha',
                              prefixIcon: Icon(Icons.eco_outlined, color: Theme.of(context).colorScheme.primary),
                              labelStyle: TextStyle(fontWeight: FontWeight.w700),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: AppTheme.verdeCampo, width: 2),
                              ),
                            ),
                            items: [
                              for (final p in productos)
                                DropdownMenuItem(
                                  value: p.id,
                                  child: Text(
                                    '${p.nombre}  ·  ${AppTheme.moneda(p.precioKilo)}/kg',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                            ],
                            onChanged: (val) => setState(() => _productoId = val),
                            validator: (v) => v == null ? 'Selecciona un producto' : null,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _cantidadCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Cantidad estimada (kilos)',
                              hintText: 'Ej. 85',
                              prefixIcon: Icon(Icons.scale_outlined, color: Theme.of(context).colorScheme.primary),
                              labelStyle: TextStyle(fontWeight: FontWeight.w700),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: AppTheme.verdeCampo, width: 2),
                              ),
                            ),
                            validator: (valor) {
                              final numVal = double.tryParse((valor ?? '').trim().replaceAll(',', '.'));
                              if (numVal == null || numVal <= 0) {
                                return 'Ingresa una cantidad mayor que cero';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          InkWell(
                            onTap: _elegirFecha,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Fecha prevista de llegada',
                                prefixIcon: Icon(Icons.event_outlined, color: Theme.of(context).colorScheme.primary),
                                labelStyle: TextStyle(fontWeight: FontWeight.w700),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: AppTheme.verdeCampo, width: 2),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(AppTheme.fechaCorta(AppTheme.isoSoloFecha(_fechaPrevista)), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                  Icon(Icons.keyboard_arrow_right, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    elevation: 4,
                    shadowColor: Colors.black.withOpacity(0.06),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Fotografías',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                '${_fotos.length}/3',
                                style: TextStyle(fontSize: 12, color: _fotos.length == 3 ? Colors.redAccent : Colors.grey, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _fotos.length < 3 ? () => _agregarFoto(ImageSource.camera) : null,
                                  icon: Icon(Icons.photo_camera_outlined, color: Theme.of(context).colorScheme.primary),
                                  label: Text('Cámara', style: TextStyle(fontWeight: FontWeight.w700)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Theme.of(context).colorScheme.primary),
                                    foregroundColor: Theme.of(context).colorScheme.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _fotos.length < 3 ? () => _agregarFoto(ImageSource.gallery) : null,
                                  icon: Icon(Icons.photo_library_outlined, color: Theme.of(context).colorScheme.primary),
                                  label: Text('Galería', style: TextStyle(fontWeight: FontWeight.w700)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Theme.of(context).colorScheme.primary),
                                    foregroundColor: Theme.of(context).colorScheme.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_fotos.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (int i = 0; i < _fotos.length; i++)
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(
                                          File(_fotos[i].path),
                                          width: 92,
                                          height: 92,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: GestureDetector(
                                          onTap: () => setState(() => _fotos.removeAt(i)),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                                            child: Icon(Icons.close, size: 16, color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _enviar,
                    icon: _guardando
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Icon(Icons.send_outlined, size: 20),
                    label: Text(_guardando ? 'Registrando anuncio...' : 'Confirmar anuncio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
