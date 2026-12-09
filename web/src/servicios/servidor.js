import { obtenerPb } from './pocketbase-realtime.js'

const CLAVE_URL = 'agroacopio_pb_url'

export function obtenerUrlServidor() {
  const guardada = localStorage.getItem(CLAVE_URL)
  if (guardada && guardada.trim() !== '') {
    return guardada.trim().replace(/\/+$/, '')
  }
  return (import.meta.env.VITE_PB_URL || 'http://127.0.0.1:8090').replace(/\/+$/, '')
}

export function actualizarUrlServidor(nuevaUrl) {
  const limpia = String(nuevaUrl || '').trim().replace(/\/+$/, '')
  if (!limpia) return
  localStorage.setItem(CLAVE_URL, limpia)
}

export function urlFotoLote(lote, archivo, miniatura = '') {
  const base = `${obtenerUrlServidor()}/api/files/lotes/${lote.id}/${encodeURIComponent(archivo)}`
  return miniatura ? `${base}?thumb=${miniatura}` : base
}

export function extraerMensajeError(err) {
  if (!err) return 'Ocurrió un error inesperado.'
  if (err.response && typeof err.response === 'object') {
    const msg = err.response.message || ''
    const data = err.response.data
    if (data && typeof data === 'object' && !data.regla) {
      const detalles = Object.entries(data)
        .filter(([, v]) => v && v.message)
        .map(([campo, v]) => `${campo}: ${v.message}`)
      if (detalles.length > 0) {
        return `${msg || 'Datos inválidos'} (${detalles.join(' · ')})`
      }
    }
    if (msg) return msg
  }
  if (err.status === 0 || err.name === 'TypeError') {
    return 'No se pudo conectar con el servidor PocketBase.'
  }
  return err.message || String(err)
}

// Las operaciones de colección y las rutas propias usan el SDK oficial.
export const pb = {
  collection(nombre) {
    return obtenerPb().collection(nombre)
  },
}

async function enviar(ruta, datos) {
  try {
    return await obtenerPb().send(ruta, datos === undefined
      ? { method: 'GET' }
      : { method: 'POST', body: datos })
  } catch (error) {
    // Conserva la sugerencia de lote FIFO que muestra el formulario.
    error.datos = error.response?.data || {}
    throw error
  }
}

export const apiCentro = {
  salud: () => enviar('/api/acopio/salud'),
  resumen: () => enviar('/api/acopio/resumen'),
  inventario: () => enviar('/api/acopio/inventario'),
  recibirDirecto: (datos) => enviar('/api/acopio/recibir-directo', datos),
  despachar: (datos) => enviar('/api/acopio/despachar', datos),
  pagar: (datos) => enviar('/api/acopio/pagar', datos),
}
