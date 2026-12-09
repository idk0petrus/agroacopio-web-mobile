import assert from 'node:assert/strict'
import PocketBase from 'pocketbase'

const url = process.env.PB_TEST_URL
if (!url || !/^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?$/.test(url)) {
  throw new Error('Usa PB_TEST_URL con localhost y una COPIA de la base. La prueba crea datos.')
}
const pb = new PocketBase(url)
pb.autoCancellation(false)
async function debeRechazar(fn, label) {
  let error
  try { await fn() } catch (e) { error = e }
  assert.ok(error && error.status >= 400, `${label}: esperaba rechazo HTTP`)
  console.log(`✓ ${label} (${error.status})`)
}
const productor = await pb.collection('productores').getFirstListItem('codigo = "PRD-0006"')
const producto = await pb.collection('productos').create({
  nombre: `Producto prueba ${Date.now()}`, precio_kilo: 70.5, dias_vida_util: 30,
})
const puntos = await pb.collection('puntos_venta').getFullList()
const hoy = new Date().toISOString().slice(0, 10)
const lote = await pb.collection('lotes').create({productor: productor.id, producto: producto.id, cantidad_estimada: 5, fecha_prevista: hoy})
console.log('✓ Lote anunciado', lote.codigo)
await debeRechazar(() => pb.collection('lotes').update(lote.id, {estado:'aceptado',calidad:'A'}), 'No saltar etapas')
await debeRechazar(() => pb.collection('lotes').update(lote.id, {estado:'recibido',peso_bruto:5,peso_recipiente:5}), 'Peso neto positivo')
await pb.collection('lotes').update(lote.id, {estado:'recibido',peso_bruto:5,peso_recipiente:1})
await pb.collection('lotes').update(lote.id, {estado:'en_control'})
const aceptado = await pb.collection('lotes').update(lote.id, {estado:'aceptado',calidad:'B'})
assert.equal(aceptado.peso_neto, 4)
assert.equal(aceptado.valor, Math.round(4 * producto.precio_kilo * 0.7 * 100) / 100)
console.log('✓ Calidad B, peso neto y valor')
await debeRechazar(() => pb.collection('lotes').update(lote.id, {estado:'cancelado'}), 'Lote aceptado no cambia')
await debeRechazar(() => pb.collection('eventos').create({lote:lote.id,estado_nuevo:'aceptado'}), 'Historial protegido')
const eventos = await pb.collection('eventos').getFullList({filter:`lote="${lote.id}"`})
assert.equal(eventos.length, 4)
console.log('✓ Historial de cuatro etapas')
await debeRechazar(() => pb.send('/api/acopio/pagar', {method:'POST', body:{productor:productor.id,monto:999999}}), 'Pago excesivo')
await debeRechazar(() => pb.send('/api/acopio/despachar', {method:'POST', body:{lote:lote.id,punto_venta:puntos[0].id,cantidad:999999}}), 'Despacho excesivo')
const recibido = await pb.send('/api/acopio/recibir-directo', {method:'POST', body:{productor:productor.id,producto:producto.id,peso_bruto:2.5,peso_recipiente:0.25}})
assert.equal(recibido.peso_neto, 2.25)
const pago = await pb.send('/api/acopio/pagar', {method:'POST', body:{productor:productor.id,monto:0.5}})
assert.equal(pago.monto, 0.5)
const despacho = await pb.send('/api/acopio/despachar', {method:'POST', body:{lote:lote.id,punto_venta:puntos[0].id,cantidad:0.5}})
assert.equal(despacho.cantidad, 0.5)
console.log('✓ Recepción, pago y despacho con decimales')
const requests = [1,2].map(() => pb.send('/api/acopio/despachar', {method:'POST', body:{lote:lote.id,punto_venta:puntos[0].id,cantidad:2}}))
const resultados = await Promise.allSettled(requests)
assert.equal(resultados.filter(r=>r.status==='fulfilled').length, 1, 'Dos despachos simultáneos no deben sobrepasar la existencia')
assert.ok((await pb.collection('lotes').getOne(lote.id)).existencia >= 0)
const cuenta = await pb.collection('productores').getOne(productor.id)
const monto = Math.floor(cuenta.saldo_pendiente * 60) / 100
const pagos = await Promise.allSettled([1,2].map(() => pb.send('/api/acopio/pagar',{method:'POST', body:{productor:productor.id,monto}})))
assert.equal(pagos.filter(r=>r.status==='fulfilled').length, 1, 'Dos pagos simultáneos no deben superar el saldo')
assert.ok((await pb.collection('productores').getOne(productor.id)).saldo_pendiente >= 0)
console.log('✓ Despachos y pagos simultáneos mantienen saldo/existencia')
console.log('Pruebas de API completas (en copia de prueba).')
