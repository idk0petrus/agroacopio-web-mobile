onRecordCreateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const cuerpo = reglas.leerCuerpoEnviado(e)

  if (Object.prototype.hasOwnProperty.call(cuerpo, "codigo") && String(cuerpo.codigo || "").trim() !== "") {
    throw new BadRequestError("El código del lote lo asigna automáticamente el servidor.")
  }

  if (Object.prototype.hasOwnProperty.call(cuerpo, "estado") && String(cuerpo.estado || "") !== "" && cuerpo.estado !== "anunciado") {
    throw new BadRequestError("Todo lote debe nacer obligatoriamente en la etapa 'anunciado'.")
  }

  const camposCongelados = ["peso_bruto", "peso_recipiente", "calidad", "precio_kilo", "motivo_rechazo", "fecha_recepcion"]
  for (let i = 0; i < camposCongelados.length; i++) {
    const c = camposCongelados[i]
    if (Object.prototype.hasOwnProperty.call(cuerpo, c) && cuerpo[c] !== null && cuerpo[c] !== "" && cuerpo[c] !== 0) {
      throw new BadRequestError("Al anunciar un lote no se pueden enviar datos de pesaje, calidad ni rechazo.")
    }
  }

  const estimada = e.record.getFloat("cantidad_estimada")
  if (!(estimada > 0)) {
    throw new BadRequestError("La cantidad estimada debe ser mayor que cero.")
  }

  const fechaPrevista = reglas.normalizarSoloFecha(e.record.getString("fecha_prevista"))
  const hoy = reglas.hoyISO()
  if (!fechaPrevista || fechaPrevista < hoy) {
    throw new BadRequestError("La fecha prevista de llegada no puede ser anterior a hoy (" + hoy + ").")
  }

  try {
    e.app.findRecordById("productores", e.record.getString("productor"))
  } catch (_) {
    throw new BadRequestError("El productor indicado no existe.")
  }
  try {
    e.app.findRecordById("productos", e.record.getString("producto"))
  } catch (_) {
    throw new BadRequestError("El producto indicado no existe.")
  }

  e.record.set("estado", "anunciado")
  e.record.set("fecha_prevista", fechaPrevista + " 00:00:00.000Z")
  e.record.set("peso_bruto", 0)
  e.record.set("peso_recipiente", 0)
  e.record.set("calidad", "")
  e.record.set("precio_kilo", 0)
  e.record.set("motivo_rechazo", "")
  e.record.set("fecha_recepcion", "")

  let guardado = false
  let intentos = 0
  while (!guardado && intentos < 5) {
    intentos += 1
    e.record.set("codigo", reglas.siguienteCodigoLote(e.app))
    try {
      e.next()
      guardado = true
    } catch (err) {
      if (intentos >= 5) throw err
    }
  }

  reglas.escribirEvento(
    e.app,
    e.record.id,
    "",
    "anunciado",
    "Lote anunciado (" + reglas.redondearKilos(estimada) + " kg estimados para " + fechaPrevista + ")"
  )
}, "lotes")

onRecordUpdateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const cuerpo = reglas.leerCuerpoEnviado(e)
  const original = e.record.original()

  const estadoActual = original.getString("estado")
  const estadoNuevo = e.record.getString("estado")

  if (
    Object.prototype.hasOwnProperty.call(cuerpo, "codigo") &&
    String(cuerpo.codigo || "").trim() !== original.getString("codigo")
  ) {
    throw new BadRequestError("El código del lote es permanente y no se puede cambiar.")
  }
  e.record.set("codigo", original.getString("codigo"))
  e.record.set("productor", original.getString("productor"))
  e.record.set("producto", original.getString("producto"))
  e.record.set("cantidad_estimada", original.getFloat("cantidad_estimada"))
  e.record.set("fecha_prevista", original.getString("fecha_prevista"))

  if (estadoActual === "aceptado" || estadoActual === "rechazado" || estadoActual === "cancelado") {
    throw new BadRequestError("Un lote en etapa '" + estadoActual + "' ya alcanzó un estado final y no puede modificarse.")
  }

  if (estadoNuevo === estadoActual) {
    throw new BadRequestError("Debes indicar una nueva etapa válida para actualizar el lote.")
  }

  const permitidos = reglas.TRANSICIONES[estadoActual] || []
  if (permitidos.indexOf(estadoNuevo) === -1) {
    throw new BadRequestError(
      "Transición no permitida: un lote en '" + estadoActual + "' no puede pasar a '" + estadoNuevo + "'."
    )
  }

  let detalleEvento = ""

  if (estadoActual === "anunciado" && estadoNuevo === "recibido") {
    const bruto = Number(cuerpo.peso_bruto !== undefined ? cuerpo.peso_bruto : e.record.getFloat("peso_bruto"))
    const recipiente = Number(
      cuerpo.peso_recipiente !== undefined ? cuerpo.peso_recipiente : e.record.getFloat("peso_recipiente")
    )
    if (!(bruto > 0)) {
      throw new BadRequestError("Para recibir el lote es obligatorio indicar un peso bruto mayor que cero.")
    }
    if (isNaN(recipiente) || recipiente < 0) {
      throw new BadRequestError("El peso del recipiente no puede ser negativo.")
    }
    if (recipiente >= bruto) {
      throw new BadRequestError("El peso del recipiente no puede ser mayor ni igual que el peso bruto; el peso neto debe ser mayor que cero.")
    }

    const brutoFijo = reglas.redondearKilos(bruto)
    const recipienteFijo = reglas.redondearKilos(recipiente)
    const neto = reglas.redondearKilos(brutoFijo - recipienteFijo)

    e.record.set("peso_bruto", brutoFijo)
    e.record.set("peso_recipiente", recipienteFijo)
    e.record.set("fecha_recepcion", reglas.hoyISO() + " 00:00:00.000Z")
    e.record.set("calidad", "")
    e.record.set("precio_kilo", 0)
    e.record.set("motivo_rechazo", "")

    detalleEvento =
      "Recepción y pesaje: bruto " + brutoFijo + " kg, recipiente " + recipienteFijo + " kg (neto " + neto + " kg)"
  } else if (estadoActual === "anunciado" && estadoNuevo === "cancelado") {
    e.record.set("peso_bruto", 0)
    e.record.set("peso_recipiente", 0)
    e.record.set("fecha_recepcion", "")
    e.record.set("calidad", "")
    e.record.set("precio_kilo", 0)
    e.record.set("motivo_rechazo", "")
    detalleEvento = "Anuncio cancelado antes de su llegada al centro"
  } else if (estadoActual === "recibido" && estadoNuevo === "en_control") {
    e.record.set("peso_bruto", original.getFloat("peso_bruto"))
    e.record.set("peso_recipiente", original.getFloat("peso_recipiente"))
    e.record.set("fecha_recepcion", original.getString("fecha_recepcion"))
    e.record.set("calidad", "")
    e.record.set("precio_kilo", 0)
    e.record.set("motivo_rechazo", "")
    detalleEvento = "Lote trasladado a revisión de calidad"
  } else if (estadoActual === "en_control" && estadoNuevo === "aceptado") {
    const calidad = String(cuerpo.calidad !== undefined ? cuerpo.calidad : e.record.getString("calidad")).trim()
    if (calidad !== "A" && calidad !== "B" && calidad !== "C") {
      throw new BadRequestError("Para aceptar el lote debes asignar una calidad válida: A, B o C.")
    }
    if (
      Object.prototype.hasOwnProperty.call(cuerpo, "precio_kilo") &&
      cuerpo.precio_kilo !== null &&
      cuerpo.precio_kilo !== ""
    ) {
      throw new BadRequestError("El precio por kilo lo fija automáticamente el servidor tomando el catálogo vigente.")
    }

    const producto = e.app.findRecordById("productos", original.getString("producto"))
    const precioVigente = reglas.redondearMoneda(producto.getFloat("precio_kilo"))

    e.record.set("peso_bruto", original.getFloat("peso_bruto"))
    e.record.set("peso_recipiente", original.getFloat("peso_recipiente"))
    e.record.set("fecha_recepcion", original.getString("fecha_recepcion"))
    e.record.set("calidad", calidad)
    e.record.set("precio_kilo", precioVigente)
    e.record.set("motivo_rechazo", "")

    detalleEvento = "Lote aceptado con calidad " + calidad + " y precio fijado en $" + precioVigente.toFixed(2) + "/kg"
  } else if (estadoActual === "en_control" && estadoNuevo === "rechazado") {
    const motivo = String(
      cuerpo.motivo_rechazo !== undefined ? cuerpo.motivo_rechazo : e.record.getString("motivo_rechazo")
    ).trim()
    if (motivo.length < 3) {
      throw new BadRequestError("Para rechazar un lote es obligatorio registrar el motivo del rechazo.")
    }

    e.record.set("peso_bruto", original.getFloat("peso_bruto"))
    e.record.set("peso_recipiente", original.getFloat("peso_recipiente"))
    e.record.set("fecha_recepcion", original.getString("fecha_recepcion"))
    e.record.set("calidad", "")
    e.record.set("precio_kilo", 0)
    e.record.set("motivo_rechazo", motivo)

    detalleEvento = "Lote rechazado: " + motivo
  }

  e.next()
  reglas.escribirEvento(e.app, e.record.id, estadoActual, estadoNuevo, detalleEvento)
}, "lotes")

routerAdd("POST", "/api/acopio/recibir-directo", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const datos = new DynamicModel({
    productor: "",
    producto: "",
    peso_bruto: 0,
    peso_recipiente: 0,
  })
  e.bindBody(datos)

  if (!datos.productor || !datos.producto) {
    throw new BadRequestError("Debes seleccionar el productor y el producto del lote.")
  }
  const bruto = reglas.redondearKilos(datos.peso_bruto)
  const recipiente = reglas.redondearKilos(datos.peso_recipiente)
  if (!(bruto > 0)) {
    throw new BadRequestError("El peso bruto debe ser mayor que cero.")
  }
  if (recipiente < 0 || recipiente >= bruto) {
    throw new BadRequestError("El peso del recipiente debe ser menor que el peso bruto y dejar un peso neto positivo.")
  }

  try {
    e.app.findRecordById("productores", datos.productor)
  } catch (_) {
    throw new BadRequestError("El productor seleccionado no existe.")
  }
  try {
    e.app.findRecordById("productos", datos.producto)
  } catch (_) {
    throw new BadRequestError("El producto seleccionado no existe.")
  }

  const neto = reglas.redondearKilos(bruto - recipiente)
  const hoy = reglas.hoyISO()
  let creado = null

  e.app.runInTransaction((txApp) => {
    const colLotes = txApp.findCollectionByNameOrId("lotes")
    const lote = new Record(colLotes)
    lote.set("codigo", reglas.siguienteCodigoLote(txApp))
    lote.set("productor", datos.productor)
    lote.set("producto", datos.producto)
    lote.set("estado", "anunciado")
    lote.set("cantidad_estimada", neto)
    lote.set("fecha_prevista", hoy + " 00:00:00.000Z")
    txApp.save(lote)

    reglas.escribirEvento(
      txApp,
      lote.id,
      "",
      "anunciado",
      "Ingreso directo sin aviso previo en andén (" + neto + " kg)"
    )

    lote.set("estado", "recibido")
    lote.set("peso_bruto", bruto)
    lote.set("peso_recipiente", recipiente)
    lote.set("fecha_recepcion", hoy + " 00:00:00.000Z")
    txApp.save(lote)

    reglas.escribirEvento(
      txApp,
      lote.id,
      "anunciado",
      "recibido",
      "Recepción directa: bruto " + bruto + " kg, recipiente " + recipiente + " kg (neto " + neto + " kg)"
    )

    creado = lote
  })

  return e.json(200, {
    id: creado.id,
    codigo: creado.getString("codigo"),
    estado: "recibido",
    peso_neto: neto,
  })
})
