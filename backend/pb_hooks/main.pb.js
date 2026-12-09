onRecordEnrich((e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const coleccion = e.record.collection().name

  if (coleccion === "lotes") {
    const pesoNeto = reglas.calcularPesoNeto(e.record)
    const vencimiento = reglas.calcularVencimientoLote(e.app, e.record, null)
    const existencia = reglas.calcularExistenciaLote(e.app, e.record)
    const valor = reglas.calcularValorLote(e.record)
    const diasRestantes = vencimiento ? reglas.diasEntreHoyY(vencimiento) : null

    e.record.withCustomData(true)
    e.record.set("peso_neto", pesoNeto)
    e.record.set("valor", valor)
    e.record.set("fecha_vencimiento", vencimiento || null)
    e.record.set("existencia", existencia)
    e.record.set("dias_para_vencer", diasRestantes)
    e.record.set("vencido", diasRestantes !== null && diasRestantes < 0)
    e.record.set(
      "por_vencer",
      e.record.getString("estado") === "aceptado" &&
        existencia > 0 &&
        diasRestantes !== null &&
        diasRestantes >= 0 &&
        diasRestantes <= 2
    )
  } else if (coleccion === "productos") {
    e.record.withCustomData(true)
    e.record.set("existencia", reglas.calcularExistenciaProducto(e.app, e.record.id))
  } else if (coleccion === "productores") {
    const cuenta = reglas.calcularCuentaProductor(e.app, e.record.id)
    e.record.withCustomData(true)
    e.record.set("total_acreditado", cuenta.total_acreditado)
    e.record.set("total_pagado", cuenta.total_pagado)
    e.record.set("saldo_pendiente", cuenta.saldo_pendiente)
  }

  e.next()
}, "lotes", "productos", "productores")

onRecordCreateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const cuerpo = reglas.leerCuerpoEnviado(e)

  if (Object.prototype.hasOwnProperty.call(cuerpo, "codigo") && String(cuerpo.codigo || "").trim() !== "") {
    throw new BadRequestError("El código del productor lo genera exclusivamente el servidor.")
  }

  const nombre = String(e.record.getString("nombre") || "").trim()
  const telefono = String(e.record.getString("telefono") || "").trim()
  if (nombre.length < 3) {
    throw new BadRequestError("El nombre del productor debe tener al menos 3 caracteres.")
  }
  if (!/^[0-9]{8}$/.test(telefono)) {
    throw new BadRequestError("El teléfono del productor debe tener exactamente 8 dígitos numéricos.")
  }

  const repetido = e.app.findRecordsByFilter("productores", "telefono = {:t}", "", 1, 0, { t: telefono })
  if (repetido.length > 0) {
    throw new BadRequestError("Ya existe otro productor registrado con ese número de teléfono.")
  }

  e.record.set("nombre", nombre)
  e.record.set("telefono", telefono)

  let guardado = false
  let intentos = 0
  while (!guardado && intentos < 5) {
    intentos += 1
    e.record.set("codigo", reglas.siguienteCodigoProductor(e.app))
    try {
      e.next()
      guardado = true
    } catch (err) {
      if (intentos >= 5) throw err
    }
  }
}, "productores")

onRecordUpdateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const cuerpo = reglas.leerCuerpoEnviado(e)
  const original = e.record.original()

  if (
    Object.prototype.hasOwnProperty.call(cuerpo, "codigo") &&
    String(cuerpo.codigo || "").trim() !== original.getString("codigo")
  ) {
    throw new BadRequestError("El código del productor es permanente y no puede modificarse.")
  }
  e.record.set("codigo", original.getString("codigo"))

  const telefono = String(e.record.getString("telefono") || "").trim()
  if (!/^[0-9]{8}$/.test(telefono)) {
    throw new BadRequestError("El teléfono del productor debe tener exactamente 8 dígitos numéricos.")
  }
  const repetido = e.app.findRecordsByFilter(
    "productores",
    "telefono = {:t} && id != {:id}",
    "",
    1,
    0,
    { t: telefono, id: e.record.id }
  )
  if (repetido.length > 0) {
    throw new BadRequestError("Ya existe otro productor registrado con ese número de teléfono.")
  }

  e.next()
}, "productores")

onRecordDeleteRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const lotes = e.app.countRecords("lotes", $dbx.hashExp({ productor: e.record.id }))
  const pagos = e.app.countRecords("pagos", $dbx.hashExp({ productor: e.record.id }))
  if (lotes > 0 || pagos > 0) {
    throw new BadRequestError("No se puede eliminar un productor que ya tiene lotes o pagos asociados.")
  }
  e.next()
}, "productores")

onRecordDeleteRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const usados = e.app.countRecords("lotes", $dbx.hashExp({ producto: e.record.id }))
  if (usados > 0) {
    throw new BadRequestError("No se puede eliminar un producto que ya figura en lotes registrados.")
  }
  e.next()
}, "productos")

onRecordDeleteRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  const usados = e.app.countRecords("despachos", $dbx.hashExp({ punto_venta: e.record.id }))
  if (usados > 0) {
    throw new BadRequestError("No se puede eliminar un punto de venta que ya tiene despachos asociados.")
  }
  e.next()
}, "puntos_venta")

onRecordDeleteRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  throw new ForbiddenError("El historial del centro se conserva siempre: estos registros no se eliminan.")
}, "lotes", "despachos", "pagos", "eventos")

onRecordCreateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  throw new ForbiddenError("Esta colección solo admite registros generados internamente por el servidor.")
}, "eventos", "despachos", "pagos")

onRecordUpdateRequest((e) => {
  if (e.hasSuperuserAuth()) return e.next()
  throw new ForbiddenError("Estos registros históricos son inmutables y no admiten edición.")
}, "eventos", "despachos", "pagos")

routerAdd("GET", "/api/acopio/salud", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  return e.json(200, {
    ok: true,
    servicio: "AgroAcopio",
    fecha_servidor: reglas.hoyISO(),
  })
})

routerAdd("GET", "/api/acopio/resumen", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const estados = ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"]
  const porEtapa = {}
  for (let i = 0; i < estados.length; i++) porEtapa[estados[i]] = 0

  const lotes = e.app.findAllRecords("lotes")
  const cacheProductos = {}
  const lotesPorVencer = []
  const lotesVencidos = []

  for (let i = 0; i < lotes.length; i++) {
    const l = lotes[i]
    const est = l.getString("estado")
    porEtapa[est] = (porEtapa[est] || 0) + 1

    if (est === "aceptado") {
      const existencia = reglas.calcularExistenciaLote(e.app, l)
      if (existencia > 0) {
        const venc = reglas.calcularVencimientoLote(e.app, l, cacheProductos)
        const dias = venc ? reglas.diasEntreHoyY(venc) : null
        const prod = cacheProductos[l.getString("producto")]
        const resumenLote = {
          id: l.id,
          codigo: l.getString("codigo"),
          producto_id: l.getString("producto"),
          producto_nombre: prod ? prod.getString("nombre") : "",
          existencia: existencia,
          fecha_vencimiento: venc,
          dias_para_vencer: dias,
        }
        if (dias !== null && dias < 0) {
          lotesVencidos.push(resumenLote)
        } else if (dias !== null && dias <= 2) {
          lotesPorVencer.push(resumenLote)
        }
      }
    }
  }

  lotesPorVencer.sort((a, b) => (a.fecha_vencimiento < b.fecha_vencimiento ? -1 : 1))
  lotesVencidos.sort((a, b) => (a.fecha_vencimiento < b.fecha_vencimiento ? -1 : 1))

  const productos = e.app.findAllRecords("productos")
  const kilosPorProducto = []
  let totalKilosAlmacen = 0
  for (let i = 0; i < productos.length; i++) {
    const p = productos[i]
    const kg = reglas.calcularExistenciaProducto(e.app, p.id)
    totalKilosAlmacen += kg
    kilosPorProducto.push({
      id: p.id,
      nombre: p.getString("nombre"),
      precio_kilo: p.getFloat("precio_kilo"),
      dias_vida_util: p.getInt("dias_vida_util"),
      existencia: reglas.redondearKilos(kg),
    })
  }

  const productores = e.app.findAllRecords("productores")
  let deudaCentavos = 0
  for (let i = 0; i < productores.length; i++) {
    const cta = reglas.calcularCuentaProductor(e.app, productores[i].id)
    if (cta.saldo_centavos > 0) deudaCentavos += cta.saldo_centavos
  }

  return e.json(200, {
    fecha_servidor: reglas.hoyISO(),
    lotes_por_etapa: porEtapa,
    kilos_por_producto: kilosPorProducto,
    total_kilos_almacen: reglas.redondearKilos(totalKilosAlmacen),
    lotes_por_vencer: lotesPorVencer,
    lotes_vencidos: lotesVencidos,
    deuda_total_productores: reglas.redondearMoneda(deudaCentavos / 100),
  })
})

routerAdd("GET", "/api/acopio/inventario", (e) => {
  const reglas = require(`${__hooks}/lib/reglas.js`)
  const productos = e.app.findAllRecords("productos")
  const cacheProductos = {}
  const mapaProductores = {}
  const listaProductores = e.app.findAllRecords("productores")
  for (let i = 0; i < listaProductores.length; i++) {
    mapaProductores[listaProductores[i].id] = listaProductores[i]
  }

  const resultado = []
  for (let i = 0; i < productos.length; i++) {
    const prod = productos[i]
    cacheProductos[prod.id] = prod
    const lotes = e.app.findRecordsByFilter(
      "lotes",
      "producto = {:id} && estado = 'aceptado'",
      "",
      0,
      0,
      { id: prod.id }
    )
    const lotesConStock = []
    let sumaGramos = 0

    for (let j = 0; j < lotes.length; j++) {
      const l = lotes[j]
      const existencia = reglas.calcularExistenciaLote(e.app, l)
      if (existencia > 0) {
        sumaGramos += reglas.aGramos(existencia)
        const venc = reglas.calcularVencimientoLote(e.app, l, cacheProductos)
        const dias = venc ? reglas.diasEntreHoyY(venc) : null
        const prd = mapaProductores[l.getString("productor")]
        lotesConStock.push({
          id: l.id,
          codigo: l.getString("codigo"),
          calidad: l.getString("calidad"),
          precio_kilo: l.getFloat("precio_kilo"),
          peso_neto: reglas.calcularPesoNeto(l),
          existencia: existencia,
          fecha_recepcion: reglas.normalizarSoloFecha(l.getString("fecha_recepcion")),
          fecha_vencimiento: venc,
          dias_para_vencer: dias,
          vencido: dias !== null && dias < 0,
          por_vencer: dias !== null && dias >= 0 && dias <= 2,
          productor_id: prd ? prd.id : "",
          productor_codigo: prd ? prd.getString("codigo") : "",
          productor_nombre: prd ? prd.getString("nombre") : "",
        })
      }
    }

    lotesConStock.sort((a, b) => {
      if (a.fecha_vencimiento !== b.fecha_vencimiento) {
        return a.fecha_vencimiento < b.fecha_vencimiento ? -1 : 1
      }
      return a.codigo < b.codigo ? -1 : 1
    })

    let primeroDespachable = null
    for (let k = 0; k < lotesConStock.length; k++) {
      if (!lotesConStock[k].vencido) {
        primeroDespachable = lotesConStock[k].id
        break
      }
    }
    for (let k = 0; k < lotesConStock.length; k++) {
      lotesConStock[k].es_siguiente_fifo = lotesConStock[k].id === primeroDespachable
    }

    resultado.push({
      id: prod.id,
      nombre: prod.getString("nombre"),
      precio_kilo: prod.getFloat("precio_kilo"),
      dias_vida_util: prod.getInt("dias_vida_util"),
      existencia_total: reglas.redondearKilos(sumaGramos / 1000),
      lotes: lotesConStock,
    })
  }

  resultado.sort((a, b) => a.nombre.localeCompare(b.nombre, "es"))
  return e.json(200, {
    fecha_servidor: reglas.hoyISO(),
    productos: resultado,
  })
})
