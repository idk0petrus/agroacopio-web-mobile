import PocketBase from 'pocketbase'
import { obtenerUrlServidor } from './servidor.js'

let pbInstance = null
let suscripcionLotes = null

export function obtenerPb() {
  if (!pbInstance) {
    pbInstance = new PocketBase(obtenerUrlServidor())
    pbInstance.autoCancellation(false)
  }
  return pbInstance
}

export function suspenderPb() {
  if (suscripcionLotes) {
    suscripcionLotes.unsubscribe()
    suscripcionLotes = null
  }
  pbInstance = null
}

export function suscribirLotes(onCambioLote) {
  const pb = obtenerPb()
  suscripcionLotes = pb.collection('lotes').subscribe('*', (evento) => {
    const accion = evento.action
    const registro = evento.record
    if (!registro) return
    if (accion === 'create' || accion === 'update' || accion === 'delete') {
      onCambioLote(accion, registro)
    }
  })
}

export function desuscribirLotes() {
  if (suscripcionLotes) {
    suscripcionLotes.unsubscribe()
    suscripcionLotes = null
  }
}

export async function saludServidor() {
  const pb = obtenerPb()
  try {
    await pb.send('/api/acopio/salud', { method: 'GET' })
    return true
  } catch (_) {
    return false
  }
}
