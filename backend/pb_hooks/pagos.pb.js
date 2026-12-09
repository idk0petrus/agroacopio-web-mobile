onRecordCreateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const reglas = require(`${__hooks}/lib/reglas.js`)

  const productorId = e.record.getString("productor")
  const monto = reglas.redondearMoneda(e.record.getFloat("monto"))
  const montoCentavos = reglas.aCentavos(monto)

  if (!productorId) {
    throw new BadRequestError("Debes seleccionar el productor que recibe el pago.")
  }
  if (!Number.isFinite(montoCentavos) || montoCentavos <= 0) {
    throw new BadRequestError("El monto del pago debe ser mayor que cero.")
  }

  let productor
  try {
    productor = e.app.findRecordById("productores", productorId)
  } catch (_) {
    throw new NotFoundError("El productor indicado no existe.")
  }

  const cuentaActual = reglas.calcularCuentaProductor(e.app, productor.id)
  if (cuentaActual.saldo_centavos <= 0) {
    throw new BadRequestError(
      "El productor " + productor.getString("codigo") + " no tiene saldo pendiente por cobrar."
    )
  }
  if (montoCentavos > cuentaActual.saldo_centavos) {
    throw new BadRequestError(
      "El monto ($" +
        monto.toFixed(2) +
        ") excede el saldo pendiente de " +
        productor.getString("codigo") +
        " ($" +
        cuentaActual.saldo_pendiente.toFixed(2) +
        ")."
    )
  }

  e.record.set("monto", monto)
  if (!e.record.getString("fecha")) {
    e.record.set("fecha", reglas.ahoraPB())
  }
  if (!String(e.record.getString("referencia") || "").trim()) {
    e.record.set("referencia", "Pago en caja del centro")
  }

  e.next()

  const postCuenta = reglas.calcularCuentaProductor(e.app, productor.id)
  if (postCuenta.saldo_centavos < 0) {
    try {
      e.app.delete(e.record)
    } catch (_) {}
    throw new BadRequestError("El monto excede el saldo pendiente ante pagos simultáneos.")
  }
}, "pagos")

routerAdd("POST", "/api/acopio/pagar", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const datos = reglas.leerCuerpoEnviado(e)

  if (!datos.productor) {
    throw new BadRequestError("Debes seleccionar el productor que recibe el pago.")
  }
  const monto = reglas.redondearMoneda(datos.monto)
  const montoCentavos = reglas.aCentavos(monto)
  if (!Number.isFinite(montoCentavos) || montoCentavos <= 0) {
    throw new BadRequestError("El monto del pago debe ser mayor que cero.")
  }

  let pagoCreado = null
  let cuentaNueva = null

  e.app.runInTransaction((txApp) => {
    let productor
    try {
      productor = txApp.findRecordById("productores", datos.productor)
    } catch (_) {
      throw new NotFoundError("El productor indicado no existe.")
    }

    const cuentaActual = reglas.calcularCuentaProductor(txApp, productor.id)
    if (cuentaActual.saldo_centavos <= 0) {
      throw new ApiError(
        409,
        "El productor " + productor.getString("codigo") + " no tiene saldo pendiente por cobrar.",
        { regla: "sin_saldo", saldo_pendiente: 0 }
      )
    }

    if (montoCentavos > cuentaActual.saldo_centavos) {
      throw new ApiError(
        409,
        "El pago ($" +
          monto.toFixed(2) +
          ") supera el saldo pendiente de " +
          productor.getString("codigo") +
          " ($" +
          cuentaActual.saldo_pendiente.toFixed(2) +
          ").",
        { regla: "excede_saldo", saldo_pendiente: cuentaActual.saldo_pendiente }
      )
    }

    const colPagos = txApp.findCollectionByNameOrId("pagos")
    const nuevo = new Record(colPagos)
    nuevo.set("productor", productor.id)
    nuevo.set("monto", monto)
    nuevo.set("fecha", reglas.ahoraPB())
    nuevo.set("referencia", String(datos.referencia || "").trim() || "Pago en caja del centro")
    txApp.save(nuevo)

    pagoCreado = nuevo
    cuentaNueva = reglas.calcularCuentaProductor(txApp, productor.id)
  })

  return e.json(200, {
    id: pagoCreado.id,
    productor: pagoCreado.getString("productor"),
    monto: pagoCreado.getFloat("monto"),
    fecha: pagoCreado.getString("fecha"),
    referencia: pagoCreado.getString("referencia"),
    saldo_pendiente: cuentaNueva.saldo_pendiente,
  })
})
