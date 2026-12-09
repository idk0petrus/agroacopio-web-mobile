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

async function solicitarHttp(ruta, opciones = {}) {
  const esFormData = typeof FormData !== 'undefined' && opciones.body instanceof FormData
  const cabeceras = esFormData
    ? { ...(opciones.headers || {}) }
    : { 'Content-Type': 'application/json', ...(opciones.headers || {}) }

  let respuesta
  try {
    respuesta = await fetch(`${obtenerUrlServidor()}${ruta}`, {
      ...opciones,
      headers: cabeceras,
    })
  } catch (_) {
    const errorRed = new Error('No se pudo conectar con el servidor PocketBase.')
    errorRed.status = 0
    throw errorRed
  }

  const cuerpo = respuesta.status === 204 ? null : await respuesta.json().catch(() => ({}))
  if (!respuesta.ok) {
    const error = new Error(cuerpo?.message || `Error HTTP ${respuesta.status}`)
    error.status = respuesta.status
    error.response = cuerpo || {}
    error.datos = cuerpo?.data || {}
    throw error
  }
  return cuerpo
}

function construirColeccion(nombre) {
  const baseRuta = `/api/collections/${encodeURIComponent(nombre)}/records`

  return {
    async getList(page = 1, perPage = 50, params = {}) {
      const qs = new URLSearchParams()
      qs.set('page', String(page))
      qs.set('perPage', String(perPage))
      if (params.sort) qs.set('sort', params.sort)
      if (params.filter) qs.set('filter', params.filter)
      if (params.expand) qs.set('expand', params.expand)
      if (params.fields) qs.set('fields', params.fields)
      return solicitarHttp(`${baseRuta}?${qs.toString()}`)
    },

    async getFullList(params = {}) {
      const acumulado = []
      const porPagina = params.batch || 200
      let pagina = 1
      while (true) {
        const res = await this.getList(pagina, porPagina, params)
        const items = Array.isArray(res?.items) ? res.items : []
        acumulado.push(...items)
        if (!res?.totalPages || pagina >= res.totalPages || items.length === 0) {
          break
        }
        pagina += 1
      }
      return acumulado
    },

    async getOne(id, params = {}) {
      const qs = new URLSearchParams()
      if (params.expand) qs.set('expand', params.expand)
      const sufijo = qs.toString() ? `?${qs.toString()}` : ''
      return solicitarHttp(`${baseRuta}/${encodeURIComponent(id)}${sufijo}`)
    },

    async create(datos) {
      const cuerpo = datos instanceof FormData ? datos : JSON.stringify(datos)
      return solicitarHttp(baseRuta, { method: 'POST', body: cuerpo })
    },

    async update(id, datos) {
      const cuerpo = datos instanceof FormData ? datos : JSON.stringify(datos)
      return solicitarHttp(`${baseRuta}/${encodeURIComponent(id)}`, {
        method: 'PATCH',
        body: cuerpo,
      })
    },

    async delete(id) {
      return solicitarHttp(`${baseRuta}/${encodeURIComponent(id)}`, { method: 'DELETE' })
    },
  }
}

export const pb = {
  collection(nombre) {
    return construirColeccion(nombre)
  },
}

export const apiCentro = {
  salud: () => solicitarHttp('/api/acopio/salud'),
  resumen: () => solicitarHttp('/api/acopio/resumen'),
  inventario: () => solicitarHttp('/api/acopio/inventario'),
  recibirDirecto: (datos) =>
    solicitarHttp('/api/acopio/recibir-directo', {
      method: 'POST',
      body: JSON.stringify(datos),
    }),
  despachar: (datos) =>
    solicitarHttp('/api/acopio/despachar', {
      method: 'POST',
      body: JSON.stringify(datos),
    }),
  pagar: (datos) =>
    solicitarHttp('/api/acopio/pagar', {
      method: 'POST',
      body: JSON.stringify(datos),
    }),
}
