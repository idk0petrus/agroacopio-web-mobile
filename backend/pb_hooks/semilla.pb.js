routerAdd("GET", "/api/acopio/verificar-semilla", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const productos = e.app.findAllRecords("productos")
  const productores = e.app.findAllRecords("productores")
  const puntos = e.app.findAllRecords("puntos_venta")
  const lotes = e.app.findAllRecords("lotes")
  const despachos = e.app.findAllRecords("despachos")
  const pagos = e.app.findAllRecords("pagos")

  const vidasUtiles = {}
  for (let i = 0; i < productos.length; i++) {
    vidasUtiles[productos[i].getInt("dias_vida_util")] = true
  }

  let productoresSinLotes = 0
  let productoresSaldoCero = 0
  let productoresConSaldo = 0
  for (let i = 0; i < productores.length; i++) {
    const p = productores[i]
    const cant = e.app.countRecords("lotes", $dbx.hashExp({ productor: p.id }))
    if (cant === 0) productoresSinLotes += 1
    const cta = reglas.calcularCuentaProductor(e.app, p.id)
    if (cant > 0 && cta.saldo_centavos === 0) productoresSaldoCero += 1
    if (cta.saldo_centavos > 0) productoresConSaldo += 1
  }

  const etapas = {}
  const calidades = {}
  let lotesVencidos = 0
  let lotesDespachoParcial = 0
  const cacheProductos = {}

  for (let i = 0; i < lotes.length; i++) {
    const l = lotes[i]
    const est = l.getString("estado")
    etapas[est] = (etapas[est] || 0) + 1
    const cal = l.getString("calidad")
    if (cal) calidades[cal] = (calidades[cal] || 0) + 1

    if (est === "aceptado") {
      const venc = reglas.calcularVencimientoLote(e.app, l, cacheProductos)
      const dias = reglas.diasEntreHoyY(venc)
      const stock = reglas.calcularExistenciaLote(e.app, l)
      const neto = reglas.calcularPesoNeto(l)
      if (dias !== null && dias < 0) lotesVencidos += 1
      if (stock > 0 && neto !== null && stock < neto) lotesDespachoParcial += 1
    }
  }

  const puntosConDespacho = {}
  for (let i = 0; i < despachos.length; i++) {
    puntosConDespacho[despachos[i].getString("punto_venta")] = true
  }

  const chequeos = {
    cuatro_productos_vidas_distintas: productos.length >= 4 && Object.keys(vidasUtiles).length >= 4,
    seis_productores_uno_sin_lotes: productores.length >= 6 && productoresSinLotes >= 1,
    tres_puntos_venta: puntos.length >= 3,
    doce_lotes_todas_etapas_y_calidades:
      lotes.length >= 12 &&
      etapas.anunciado >= 1 &&
      etapas.recibido >= 1 &&
      etapas.en_control >= 1 &&
      etapas.aceptado >= 1 &&
      etapas.rechazado >= 1 &&
      etapas.cancelado >= 1 &&
      calidades.A >= 1 &&
      calidades.B >= 1 &&
      calidades.C >= 1,
    lote_vencido_y_parcial: lotesVencidos >= 1 && lotesDespachoParcial >= 1,
    despachos_varios_puntos: Object.keys(puntosConDespacho).length >= 2,
    saldos_cero_y_pendiente: productoresSaldoCero >= 1 && productoresConSaldo >= 1,
    pagos_registrados: pagos.length >= 2,
  }

  let todoOk = true
  const claves = Object.keys(chequeos)
  for (let i = 0; i < claves.length; i++) {
    if (!chequeos[claves[i]]) todoOk = false
  }

  return e.json(200, {
    ok: todoOk,
    chequeos: chequeos,
  })
})
