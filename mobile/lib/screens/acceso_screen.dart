import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/acopio_repository.dart';
import '../providers/acopio_providers.dart';

class AccesoScreen extends ConsumerStatefulWidget {
  const AccesoScreen({super.key});

  @override
  ConsumerState<AccesoScreen> createState() => _AccesoScreenState();
}

class _AccesoScreenState extends ConsumerState<AccesoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoCtrl = TextEditingController();
  final _focoCodigo = FocusNode();
  bool _enviando = false;

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _focoCodigo.dispose();
    super.dispose();
  }

  Future<void> _ingresar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(sesionProvider.notifier).entrarConCodigo(_codigoCtrl.text);
      if (!mounted) return;
      context.go('/lotes');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeLegible(e))),
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _configurarServidor(String urlActual) async {
    final ctrl = TextEditingController(text: urlActual);
    final nueva = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dirección del servidor'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'URL de PocketBase',
            hintText: 'http://192.168.1.45:8090',
            helperText: 'En emulador Android usa http://10.0.2.2:8090',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (nueva != null && nueva.isNotEmpty) {
      await ref.read(sesionProvider.notifier).cambiarServidor(nueva);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sesion = ref.watch(sesionProvider);
    final esquema = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: esquema.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'AA',
                          style: TextStyle(
                            color: esquema.onPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AgroAcopio',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Aplicación para productores de la cooperativa',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Identificación del productor',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Escribe el código que te entregó el centro de acopio. Quedará guardado en este teléfono.',
                            ),
                            const SizedBox(height: 18),
                            TextFormField(
                              controller: _codigoCtrl,
                              focusNode: _focoCodigo,
                              textCapitalization: TextCapitalization.characters,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              decoration: const InputDecoration(
                                labelText: 'Código de productor',
                                hintText: 'PRD-0001',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              validator: (valor) {
                                final limpio = (valor ?? '').trim().toUpperCase();
                                if (limpio.isEmpty) {
                                  return 'Ingresa tu código de productor';
                                }
                                if (!RegExp(r'^PRD-\d{4,}$').hasMatch(limpio)) {
                                  return 'Formato esperado: PRD-0001';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _ingresar(),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: _enviando ? null : _ingresar,
                              icon: _enviando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.login),
                              label: Text(_enviando ? 'Verificando...' : 'Entrar a mis entregas'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _configurarServidor(sesion.urlServidor),
                    icon: Icon(
                      sesion.enLinea ? Icons.cloud_done_outlined : Icons.settings_ethernet,
                    ),
                    label: Text('Servidor: ${sesion.urlServidor}'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
