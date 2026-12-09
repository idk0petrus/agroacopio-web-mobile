const FACTORES_CALIDAD = { A: 1, B: 0.7, C: 0.4 }

const TRANSICIONES = {
  anunciado: ["recibido", "cancelado"],
  recibido: ["en_control"],
  en_control: ["aceptado", "rechazado"],
  aceptado: [],
  rechazado: [],
  cancelado: [],
}

function dosDigitos(n) {
  return (n < 10 ? "0" : "") + n
}

function cuatroDigitos(n) {
  return ("000" + n).slice(-4)
}

function hoyISO() {
  const f = new Date()
  return f.getFullYear() + "-" + dosDigitos(f.getMonth() + 1) + "-" + dosDigitos(f.getDate())
}

function ahoraPB() {
  return new Date().toISOString().replace("T", " ")
}

function normalizarSoloFecha(valor) {
  if (!valor) return ""
  return String(valor).trim().slice(0, 10)
}

function sumarDiasISO(fechaIso, dias) {
  const limpio = normalizarSoloFecha(fechaIso)
  if (!limpio || limpio.length < 10) return ""
  const partes = limpio.split("-")
  const fecha = new Date(Date.UTC(Number(partes[0]), Number(partes[1]) - 1, Number(partes[2])))
  fecha.setUTCDate(fecha.getUTCDate() + Number(dias || 0))
  return (
    fecha.getUTCFullYear() +
    "-" +
    dosDigitos(fecha.getUTCMonth() + 1) +
    "-" +
    dosDigitos(fecha.getUTCDate())
  )
}

function diasEntreHoyY(fechaIso) {
  const hoy = hoyISO().split("-")
  const obj = normalizarSoloFecha(fechaIso).split("-")
  if (obj.length < 3) return null
  const msHoy = Date.UTC(Number(hoy[0]), Number(hoy[1]) - 1, Number(hoy[2]))
  const msObj = Date.UTC(Number(obj[0]), Number(obj[1]) - 1, Number(obj[2]))
  return Math.round((msObj - msHoy) / 86400000)
}

function redondearKilos(n) {
  return Math.round(Number(n || 0) * 1000) / 1000
}

function redondearMoneda(n) {
  return Math.round(Number(n || 0) * 100) / 100
}

function aGramos(n) {
  return Math.round(Number(n || 0) * 1000)
}

function aCentavos(n) {
  return Math.round(Number(n || 0) * 100)
}

function factorDeCalidad(calidad) {
  return FACTORES_CALIDAD[calidad] || 0
}

function calcularPesoNeto(lote) {
  const estado = lote.getString("estado")
  if (estado === "anunciado" || estado === "cancelado") return null
  const bruto = lote.getFloat("peso_bruto")
  const recipiente = lote.getFloat("peso_recipiente")
  if (bruto <= 0) return null
  return redondearKilos(bruto - recipiente)
}

function calcularValorLote(lote) {
  if (lote.getString("estado") !== "aceptado") return 0
  const neto = calcularPesoNeto(lote)
  if (neto === null || neto <= 0) return 0
  const precio = lote.getFloat("precio_kilo")
  const factor = factorDeCalidad(lote.getString("calidad"))
  return redondearMoneda(neto * precio * factor)
}

function calcularVencimientoLote(app, lote, cacheProductos) {
  const recepcion = normalizarSoloFecha(lote.getString("fecha_recepcion"))
  if (!recepcion) return ""
  const prodId = lote.getString("producto")
  let prod = cacheProductos && cacheProductos[prodId]
  if (!prod && prodId) {
    try {
      prod = app.findRecordById("productos", prodId)
      if (cacheProductos) cacheProductos[prodId] = prod
    } catch (_) {
      return ""
    }
  }
  if (!prod) return ""
  return sumarDiasISO(recepcion, prod.getInt("dias_vida_util"))
}

function totalDespachadoGramos(app, loteId) {
  const filas = app.findRecordsByFilter("despachos", "lote = {:id}", "", 0, 0, { id: loteId })
  let gramos = 0
  for (let i = 0; i < filas.length; i++) {
    gramos += aGramos(filas[i].getFloat("cantidad"))
  }
  return gramos
}

function calcularExistenciaLote(app, lote) {
  if (lote.getString("estado") !== "aceptado") return 0
  const neto = calcularPesoNeto(lote)
  if (neto === null || neto <= 0) return 0
  const disponibleGramos = aGramos(neto) - totalDespachadoGramos(app, lote.id)
  return Math.max(0, redondearKilos(disponibleGramos / 1000))
}

function calcularCuentaProductor(app, productorId) {
  const lotesAceptados = app.findRecordsByFilter(
    "lotes",
    "productor = {:id} && estado = 'aceptado'",
    "",
    0,
    0,
    { id: productorId }
  )
  let acreditadoCent = 0
  for (let i = 0; i < lotesAceptados.length; i++) {
    acreditadoCent += aCentavos(calcularValorLote(lotesAceptados[i]))
  }

  const pagos = app.findRecordsByFilter("pagos", "productor = {:id}", "", 0, 0, { id: productorId })
  let pagadoCent = 0
  for (let j = 0; j < pagos.length; j++) {
    pagadoCent += aCentavos(pagos[j].getFloat("monto"))
  }

  const saldoCent = acreditadoCent - pagadoCent
  return {
    total_acreditado: redondearMoneda(acreditadoCent / 100),
    total_pagado: redondearMoneda(pagadoCent / 100),
    saldo_pendiente: redondearMoneda(saldoCent / 100),
    saldo_centavos: saldoCent,
  }
}

function calcularExistenciaProducto(app, productoId) {
  const lotesAceptados = app.findRecordsByFilter(
    "lotes",
    "producto = {:id} && estado = 'aceptado'",
    "",
    0,
    0,
    { id: productoId }
  )
  let gramos = 0
  for (let i = 0; i < lotesAceptados.length; i++) {
    gramos += aGramos(calcularExistenciaLote(app, lotesAceptados[i]))
  }
  return redondearKilos(gramos / 1000)
}

function siguienteCodigoProductor(app) {
  const existentes = app.findAllRecords("productores")
  let mayor = 0
  for (let i = 0; i < existentes.length; i++) {
    const cod = existentes[i].getString("codigo")
    const m = /^PRD-(\d+)$/.exec(cod)
    if (m) {
      const n = parseInt(m[1], 10)
      if (n > mayor) mayor = n
    }
  }
  return "PRD-" + cuatroDigitos(mayor + 1)
}

function siguienteCodigoLote(app) {
  const anio = String(new Date().getFullYear())
  const prefijo = "LOT-" + anio + "-"
  const existentes = app.findRecordsByFilter("lotes", "codigo ~ {:p}", "", 0, 0, { p: prefijo })
  let mayor = 0
  for (let i = 0; i < existentes.length; i++) {
    const cod = existentes[i].getString("codigo")
    if (cod.indexOf(prefijo) === 0) {
      const n = parseInt(cod.slice(prefijo.length), 10)
      if (!isNaN(n) && n > mayor) mayor = n
    }
  }
  return prefijo + cuatroDigitos(mayor + 1)
}

function escribirEvento(app, loteId, anterior, nuevo, detalle) {
  const col = app.findCollectionByNameOrId("eventos")
  const ev = new Record(col)
  ev.set("lote", loteId)
  ev.set("estado_anterior", anterior || "")
  ev.set("estado_nuevo", nuevo)
  ev.set("fecha", ahoraPB())
  ev.set("detalle", detalle || "")
  app.save(ev)
}

function leerCuerpoEnviado(e) {
  try {
    const info = e.requestInfo()
    if (info && info.body) return info.body
  } catch (_) {}
  return {}
}

module.exports = {
  FACTORES_CALIDAD,
  TRANSICIONES,
  hoyISO,
  ahoraPB,
  normalizarSoloFecha,
  sumarDiasISO,
  diasEntreHoyY,
  redondearKilos,
  redondearMoneda,
  aGramos,
  aCentavos,
  factorDeCalidad,
  calcularPesoNeto,
  calcularValorLote,
  calcularVencimientoLote,
  totalDespachadoGramos,
  calcularExistenciaLote,
  calcularCuentaProductor,
  calcularExistenciaProducto,
  siguienteCodigoProductor,
  siguienteCodigoLote,
  escribirEvento,
  leerCuerpoEnviado,
}
