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
  desuscribirLotes()
  pbInstance = null
}

export function suscribirLotes(onCambioLote) {
  desuscribirLotes()

  const suscripcion = { cancelada: false, promesa: null }
  suscripcionLotes = suscripcion

  suscripcion.promesa = obtenerPb()
    .collection('lotes')
    .subscribe('*', (evento) => {
      if (suscripcion.cancelada || !evento.record) return
      if (['create', 'update', 'delete'].includes(evento.action)) {
        onCambioLote(evento.action, evento.record)
      }
    })
    .catch((error) => {
      console.error('Error en sincronización de lotes:', error)
      return null
    })
}

export function desuscribirLotes() {
  if (!suscripcionLotes) return

  const suscripcion = suscripcionLotes
  suscripcionLotes = null
  suscripcion.cancelada = true

  suscripcion.promesa.then((cancelar) => {
    if (typeof cancelar === 'function') return cancelar()
  }).catch((error) => {
    console.error('Error al cerrar la suscripción:', error)
  })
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
