export const ETIQUETAS_ETAPA = {
  anunciado: 'Anunciado',
  recibido: 'Recibido',
  en_control: 'En control',
  aceptado: 'Aceptado',
  rechazado: 'Rechazado',
  cancelado: 'Cancelado',
}

export const LISTA_ETAPAS = [
  'anunciado',
  'recibido',
  'en_control',
  'aceptado',
  'rechazado',
  'cancelado',
]

export const FACTORES_CALIDAD = {
  A: '100 %',
  B: '70 %',
  C: '40 %',
}

export function formatoMoneda(valor) {
  const numero = Number(valor || 0)
  return '$' + numero.toLocaleString('es-CU', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}

export function formatoKilos(valor) {
  if (valor === null || valor === undefined || valor === '') return '—'
  const numero = Number(valor)
  return numero.toLocaleString('es-CU', { minimumFractionDigits: 0, maximumFractionDigits: 2 }) + ' kg'
}

export function formatoFechaCorta(texto) {
  if (!texto) return '—'
  const limpia = String(texto).slice(0, 10)
  const partes = limpia.split('-')
  if (partes.length < 3) return limpia
  return `${partes[2]}/${partes[1]}/${partes[0]}`
}

export function formatoFechaHora(texto) {
  if (!texto) return '—'
  const fecha = new Date(String(texto).replace(' ', 'T'))
  if (Number.isNaN(fecha.getTime())) return formatoFechaCorta(texto)
  return fecha.toLocaleString('es-ES', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  })
}

export function fechaHoyIso() {
  const d = new Date()
  const mes = String(d.getMonth() + 1).padStart(2, '0')
  const dia = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${mes}-${dia}`
}
