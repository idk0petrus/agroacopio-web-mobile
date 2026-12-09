onRecordCreateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const reglas = require(`${__hooks}/lib/reglas.js`)

  const loteId = e.record.getString("lote")
  const puntoId = e.record.getString("punto_venta")
  const cantidad = reglas.redondearKilos(e.record.getFloat("cantidad"))
  const gramosSolicitados = reglas.aGramos(cantidad)

  if (!loteId || !puntoId) {
    throw new BadRequestError("Debes indicar el lote y el punto de venta de destino.")
  }
  if (!Number.isFinite(gramosSolicitados) || gramosSolicitados <= 0) {
    throw new BadRequestError("La cantidad a despachar debe ser mayor que cero.")
  }

  let lote
  try {
    lote = e.app.findRecordById("lotes", loteId)
  } catch (_) {
    throw new NotFoundError("El lote indicado no existe.")
  }
  try {
    e.app.findRecordById("puntos_venta", puntoId)
  } catch (_) {
    throw new NotFoundError("El punto de venta indicado no existe.")
  }

  if (lote.getString("estado") !== "aceptado") {
    throw new BadRequestError("Solo se pueden despachar lotes que estén en la etapa 'aceptado'.")
  }

  const cacheProductos = {}
  const vencimientoLote = reglas.calcularVencimientoLote(e.app, lote, cacheProductos)
  const diasLote = reglas.diasEntreHoyY(vencimientoLote)
  if (diasLote !== null && diasLote < 0) {
    throw new BadRequestError(
      "No se puede despachar el lote " + lote.getString("codigo") + " porque venció el " + vencimientoLote + "."
    )
  }

  const existenciaActual = reglas.calcularExistenciaLote(e.app, lote)
  const gramosDisponibles = reglas.aGramos(existenciaActual)
  if (gramosSolicitados > gramosDisponibles) {
    throw new BadRequestError(
      "Cantidad insuficiente en " +
        lote.getString("codigo") +
        ": quedan " +
        existenciaActual +
        " kg y se intentaron despachar " +
        cantidad +
        " kg."
    )
  }

  const hermanos = e.app.findRecordsByFilter(
    "lotes",
    "producto = {:prod} && estado = 'aceptado' && id != {:id}",
    "",
    0,
    0,
    { prod: lote.getString("producto"), id: lote.id }
  )

  let loteAnterior = null
  let vencimientoAnterior = ""

  for (let i = 0; i < hermanos.length; i++) {
    const h = hermanos[i]
    const stockHermano = reglas.calcularExistenciaLote(e.app, h)
    if (reglas.aGramos(stockHermano) <= 0) continue

    const vencHermano = reglas.calcularVencimientoLote(e.app, h, cacheProductos)
    const diasHermano = reglas.diasEntreHoyY(vencHermano)
    if (diasHermano !== null && diasHermano < 0) continue

    if (vencHermano < vencimientoLote) {
      if (!loteAnterior || vencHermano < vencimientoAnterior) {
        loteAnterior = h
        vencimientoAnterior = vencHermano
      }
    }
  }

  if (loteAnterior) {
    const stockUrgente = reglas.calcularExistenciaLote(e.app, loteAnterior)
    throw new BadRequestError(
      "Primero vence, primero sale: debes despachar antes el lote " +
        loteAnterior.getString("codigo") +
        " (" +
        stockUrgente +
        " kg disponibles, vence el " +
        vencimientoAnterior +
        ")."
    )
  }

  e.record.set("cantidad", cantidad)
  if (!e.record.getString("fecha")) {
    e.record.set("fecha", reglas.ahoraPB())
  }

  e.next()

  const postExistencia = reglas.calcularExistenciaLote(e.app, lote)
  if (reglas.aGramos(postExistencia) < 0) {
    try {
      e.app.delete(e.record)
    } catch (_) {}
    throw new BadRequestError("Cantidad insuficiente ante despacho concurrente.")
  }
}, "despachos")

routerAdd("POST", "/api/acopio/despachar", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const datos = reglas.leerCuerpoEnviado(e)

  if (!datos.lote || !datos.punto_venta) {
    throw new BadRequestError("Debes indicar el lote y el punto de venta de destino.")
  }
  const cantidad = reglas.redondearKilos(datos.cantidad)
  const gramosSolicitados = reglas.aGramos(cantidad)
  if (!Number.isFinite(gramosSolicitados) || gramosSolicitados <= 0) {
    throw new BadRequestError("La cantidad a despachar debe ser mayor que cero.")
  }

  let despachoCreado = null
  let restanteKilos = 0

  e.app.runInTransaction((txApp) => {
    let lote
    try {
      lote = txApp.findRecordById("lotes", datos.lote)
    } catch (_) {
      throw new NotFoundError("El lote indicado no existe.")
    }

    try {
      txApp.findRecordById("puntos_venta", datos.punto_venta)
    } catch (_) {
      throw new NotFoundError("El punto de venta indicado no existe.")
    }

    if (lote.getString("estado") !== "aceptado") {
      throw new BadRequestError("Solo se pueden despachar lotes que estén en la etapa 'aceptado'.")
    }

    const cacheProductos = {}
    const vencimientoLote = reglas.calcularVencimientoLote(txApp, lote, cacheProductos)
    const diasLote = reglas.diasEntreHoyY(vencimientoLote)
    if (diasLote !== null && diasLote < 0) {
      throw new ApiError(
        409,
        "No se puede despachar el lote " + lote.getString("codigo") + " porque venció el " + vencimientoLote + ".",
        { regla: "lote_vencido", fecha_vencimiento: vencimientoLote }
      )
    }

    const existenciaActual = reglas.calcularExistenciaLote(txApp, lote)
    const gramosDisponibles = reglas.aGramos(existenciaActual)
    if (gramosSolicitados > gramosDisponibles) {
      throw new ApiError(
        409,
        "Existencia insuficiente en " +
          lote.getString("codigo") +
          ": quedan " +
          existenciaActual +
          " kg y se intentaron despachar " +
          cantidad +
          " kg.",
        { regla: "existencia_insuficiente", disponible: existenciaActual }
      )
    }

    const hermanos = txApp.findRecordsByFilter(
      "lotes",
      "producto = {:prod} && estado = 'aceptado' && id != {:id}",
      "",
      0,
      0,
      { prod: lote.getString("producto"), id: lote.id }
    )

    let loteAnterior = null
    let vencimientoAnterior = ""

    for (let i = 0; i < hermanos.length; i++) {
      const h = hermanos[i]
      const stockHermano = reglas.calcularExistenciaLote(txApp, h)
      if (reglas.aGramos(stockHermano) <= 0) continue

      const vencHermano = reglas.calcularVencimientoLote(txApp, h, cacheProductos)
      const diasHermano = reglas.diasEntreHoyY(vencHermano)
      if (diasHermano !== null && diasHermano < 0) continue

      if (vencHermano < vencimientoLote) {
        if (!loteAnterior || vencHermano < vencimientoAnterior) {
          loteAnterior = h
          vencimientoAnterior = vencHermano
        }
      }
    }

    if (loteAnterior) {
      const stockUrgente = reglas.calcularExistenciaLote(txApp, loteAnterior)
      throw new ApiError(
        409,
        "Regla primero vence, primero sale: debes despachar antes el lote " +
          loteAnterior.getString("codigo") +
          " (" +
          stockUrgente +
          " kg disponibles, vence el " +
          vencimientoAnterior +
          ").",
        {
          regla: "fifo",
          lote_sugerido_id: loteAnterior.id,
          lote_sugerido_codigo: loteAnterior.getString("codigo"),
          lote_sugerido_vencimiento: vencimientoAnterior,
          lote_sugerido_existencia: stockUrgente,
        }
      )
    }

    const colDespachos = txApp.findCollectionByNameOrId("despachos")
    const nuevo = new Record(colDespachos)
    nuevo.set("lote", lote.id)
    nuevo.set("punto_venta", datos.punto_venta)
    nuevo.set("cantidad", cantidad)
    nuevo.set("fecha", reglas.ahoraPB())
    txApp.save(nuevo)

    despachoCreado = nuevo
    restanteKilos = reglas.redondearKilos((gramosDisponibles - gramosSolicitados) / 1000)
  })

  return e.json(200, {
    id: despachoCreado.id,
    lote: despachoCreado.getString("lote"),
    punto_venta: despachoCreado.getString("punto_venta"),
    cantidad: despachoCreado.getFloat("cantidad"),
    fecha: despachoCreado.getString("fecha"),
    existencia_restante: restanteKilos,
  })
})
