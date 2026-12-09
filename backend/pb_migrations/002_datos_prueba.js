migrate((app) => {
  if (app.findAllRecords("productos").length > 0) {
    return
  }

  const dosDigitos = (n) => (n < 10 ? "0" : "") + n
  const cuatroDigitos = (n) => ("000" + n).slice(-4)
  const fechaRelativa = (dias) => {
    const f = new Date()
    f.setDate(f.getDate() + dias)
    return f.getFullYear() + "-" + dosDigitos(f.getMonth() + 1) + "-" + dosDigitos(f.getDate())
  }
  const fechaSoloDia = (iso) => iso + " 00:00:00.000Z"
  const instanteRelativo = (dias, hora, minuto) => {
    const f = new Date()
    f.setDate(f.getDate() + dias)
    f.setHours(hora, minuto, 0, 0)
    const limite = Date.now() - 3 * 60000
    return new Date(Math.min(f.getTime(), limite)).toISOString().replace("T", " ")
  }
  const anioActual = String(new Date().getFullYear())

  const colProductores = app.findCollectionByNameOrId("productores")
  const colProductos = app.findCollectionByNameOrId("productos")
  const colPuntos = app.findCollectionByNameOrId("puntos_venta")
  const colLotes = app.findCollectionByNameOrId("lotes")
  const colEventos = app.findCollectionByNameOrId("eventos")
  const colDespachos = app.findCollectionByNameOrId("despachos")
  const colPagos = app.findCollectionByNameOrId("pagos")

  const crearProducto = (nombre, precioKilo, diasVidaUtil) => {
    const r = new Record(colProductos)
    r.set("nombre", nombre)
    r.set("precio_kilo", precioKilo)
    r.set("dias_vida_util", diasVidaUtil)
    app.save(r)
    return r
  }

  const mango = crearProducto("Mango Bizcochuelo", 95, 3)
  const tomate = crearProducto("Tomate Vivero", 120, 5)
  const platano = crearProducto("Plátano Vianda", 65, 10)
  const calabaza = crearProducto("Calabaza Criolla", 48, 30)

  const crearProductor = (num, nombre, telefono, finca) => {
    const r = new Record(colProductores)
    r.set("codigo", "PRD-" + cuatroDigitos(num))
    r.set("nombre", nombre)
    r.set("telefono", telefono)
    r.set("finca", finca)
    app.save(r)
    return r
  }

  const prd1 = crearProductor(1, "Ramón Valdés Cabrera", "52418901", "Finca La Ceiba, Viñales")
  const prd2 = crearProductor(2, "Caridad Mendoza Ríos", "53190422", "Cooperativa El Rosario, Consolación")
  const prd3 = crearProductor(3, "Ernesto Padrón Linares", "54882310", "Vega San Juan, San Luis")
  const prd4 = crearProductor(4, "Mireya Quintana Gómez", "58126734", "Sitio Las Palmas, Los Palacios")
  const prd5 = crearProductor(5, "Osvaldo Benítez Cruz", "59034178", "Parcela El Mango, La Palma")
  crearProductor(6, "Lucía Hernández Montes", "55719046", "Finca Santa Clara, Pinar del Río")

  const crearPunto = (nombre, direccion) => {
    const r = new Record(colPuntos)
    r.set("nombre", nombre)
    r.set("direccion", direccion)
    app.save(r)
    return r
  }

  const pvCentral = crearPunto("Mercado Agropecuario Central", "Calle Martí #114, Centro Urbano")
  const pvNorte = crearPunto("Placita Reparto Hermanos Cruz", "Avenida Borrego esquina 5ta")
  const pvSur = crearPunto("Feria Agropecuaria Alameda", "Calzada de Coloma km 1.5")

  const registrarEvento = (lote, anterior, nuevo, fecha, detalle) => {
    const ev = new Record(colEventos)
    ev.set("lote", lote.id)
    ev.set("estado_anterior", anterior)
    ev.set("estado_nuevo", nuevo)
    ev.set("fecha", fecha)
    ev.set("detalle", detalle)
    app.save(ev)
  }

  let secuencia = 0
  const crearLote = (cfg) => {
    secuencia += 1
    const r = new Record(colLotes)
    r.set("codigo", "LOT-" + anioActual + "-" + cuatroDigitos(secuencia))
    r.set("productor", cfg.productor.id)
    r.set("producto", cfg.producto.id)
    r.set("estado", cfg.estado)
    r.set("cantidad_estimada", cfg.estimada)
    r.set("fecha_prevista", fechaSoloDia(fechaRelativa(cfg.prevista)))
    if (cfg.recepcion !== undefined) {
      r.set("fecha_recepcion", fechaSoloDia(fechaRelativa(cfg.recepcion)))
      r.set("peso_bruto", cfg.bruto)
      r.set("peso_recipiente", cfg.recipiente)
    }
    if (cfg.calidad) {
      r.set("calidad", cfg.calidad)
      r.set("precio_kilo", cfg.precioFijado)
    }
    if (cfg.motivo) {
      r.set("motivo_rechazo", cfg.motivo)
    }
    app.save(r)

    for (const paso of cfg.pasos) {
      registrarEvento(r, paso[0], paso[1], instanteRelativo(paso[2], paso[3], paso[4]), paso[5])
    }
    return r
  }

  const lot1 = crearLote({
    productor: prd1,
    producto: tomate,
    estado: "aceptado",
    estimada: 100,
    prevista: -4,
    recepcion: -4,
    bruto: 106,
    recipiente: 6,
    calidad: "A",
    precioFijado: 120,
    pasos: [
      ["", "anunciado", -5, 8, 15, "Anuncio registrado (100 kg estimados)"],
      ["anunciado", "recibido", -4, 9, 20, "Pesaje en andén: bruto 106 kg, recipiente 6 kg (neto 100 kg)"],
      ["recibido", "en_control", -4, 10, 5, "Muestreo de madurez y firmeza iniciado"],
      ["en_control", "aceptado", -4, 11, 10, "Clasificado en calidad A a $120.00/kg"],
    ],
  })

  const lot2 = crearLote({
    productor: prd2,
    producto: tomate,
    estado: "aceptado",
    estimada: 85,
    prevista: -1,
    recepcion: -1,
    bruto: 85,
    recipiente: 5,
    calidad: "B",
    precioFijado: 120,
    pasos: [
      ["", "anunciado", -2, 14, 0, "Anuncio registrado desde la aplicación móvil"],
      ["anunciado", "recibido", -1, 8, 45, "Pesaje en andén: bruto 85 kg, recipiente 5 kg (neto 80 kg)"],
      ["recibido", "en_control", -1, 9, 30, "Revisión de calibre y piel"],
      ["en_control", "aceptado", -1, 10, 25, "Clasificado en calidad B (70 %) a $120.00/kg"],
    ],
  })

  crearLote({
    productor: prd3,
    producto: mango,
    estado: "aceptado",
    estimada: 60,
    prevista: -5,
    recepcion: -5,
    bruto: 64,
    recipiente: 4,
    calidad: "A",
    precioFijado: 95,
    pasos: [
      ["", "anunciado", -6, 7, 40, "Anuncio previo de cosecha de mango"],
      ["anunciado", "recibido", -5, 9, 0, "Pesaje en andén: bruto 64 kg, recipiente 4 kg (neto 60 kg)"],
      ["recibido", "en_control", -5, 9, 50, "Inspección sanitaria del lote"],
      ["en_control", "aceptado", -5, 10, 40, "Clasificado en calidad A a $95.00/kg"],
    ],
  })

  const lot4 = crearLote({
    productor: prd1,
    producto: platano,
    estado: "aceptado",
    estimada: 150,
    prevista: -3,
    recepcion: -3,
    bruto: 158,
    recipiente: 8,
    calidad: "A",
    precioFijado: 65,
    pasos: [
      ["", "anunciado", -4, 16, 10, "Anuncio registrado por 150 kg"],
      ["anunciado", "recibido", -3, 8, 20, "Pesaje en andén: bruto 158 kg, recipiente 8 kg (neto 150 kg)"],
      ["recibido", "en_control", -3, 9, 10, "Revisión de racimos"],
      ["en_control", "aceptado", -3, 10, 0, "Clasificado en calidad A a $65.00/kg"],
    ],
  })

  const lot5 = crearLote({
    productor: prd2,
    producto: calabaza,
    estado: "aceptado",
    estimada: 200,
    prevista: -6,
    recepcion: -6,
    bruto: 210,
    recipiente: 10,
    calidad: "C",
    precioFijado: 48,
    pasos: [
      ["", "anunciado", -7, 11, 0, "Anuncio registrado por 200 kg"],
      ["anunciado", "recibido", -6, 8, 30, "Pesaje en andén: bruto 210 kg, recipiente 10 kg (neto 200 kg)"],
      ["recibido", "en_control", -6, 9, 45, "Evaluación de corteza y tamaño"],
      ["en_control", "aceptado", -6, 11, 15, "Clasificado en calidad C (40 %) a $48.00/kg"],
    ],
  })

  const lot6 = crearLote({
    productor: prd4,
    producto: mango,
    estado: "aceptado",
    estimada: 90,
    prevista: -1,
    recepcion: -1,
    bruto: 96,
    recipiente: 6,
    calidad: "B",
    precioFijado: 95,
    pasos: [
      ["", "anunciado", -2, 10, 20, "Anuncio de mango maduro"],
      ["anunciado", "recibido", -1, 11, 0, "Pesaje en andén: bruto 96 kg, recipiente 6 kg (neto 90 kg)"],
      ["recibido", "en_control", -1, 11, 45, "Control de firmeza"],
      ["en_control", "aceptado", -1, 12, 30, "Clasificado en calidad B (70 %) a $95.00/kg"],
    ],
  })

  crearLote({
    productor: prd2,
    producto: mango,
    estado: "anunciado",
    estimada: 75,
    prevista: 1,
    pasos: [
      ["", "anunciado", 0, 7, 15, "Entrega anunciada para mañana"],
    ],
  })

  crearLote({
    productor: prd3,
    producto: platano,
    estado: "anunciado",
    estimada: 120,
    prevista: 2,
    pasos: [
      ["", "anunciado", 0, 7, 45, "Entrega programada en dos días"],
    ],
  })

  crearLote({
    productor: prd4,
    producto: calabaza,
    estado: "recibido",
    estimada: 110,
    prevista: 0,
    recepcion: 0,
    bruto: 118,
    recipiente: 8,
    pasos: [
      ["", "anunciado", -1, 17, 0, "Anuncio previo de calabaza"],
      ["anunciado", "recibido", 0, 8, 5, "Pesaje en andén: bruto 118 kg, recipiente 8 kg (neto 110 kg)"],
    ],
  })

  crearLote({
    productor: prd5,
    producto: tomate,
    estado: "en_control",
    estimada: 70,
    prevista: 0,
    recepcion: 0,
    bruto: 74,
    recipiente: 4,
    pasos: [
      ["", "anunciado", -1, 15, 30, "Anuncio de tomate de mesa"],
      ["anunciado", "recibido", 0, 8, 25, "Pesaje en andén: bruto 74 kg, recipiente 4 kg (neto 70 kg)"],
      ["recibido", "en_control", 0, 8, 50, "En mesa de inspección de calidad"],
    ],
  })

  crearLote({
    productor: prd5,
    producto: mango,
    estado: "rechazado",
    estimada: 50,
    prevista: -2,
    recepcion: -2,
    bruto: 53,
    recipiente: 3,
    motivo: "Exceso de humedad superficial y daños mecánicos por transporte sin cajas ventiladas",
    pasos: [
      ["", "anunciado", -3, 9, 0, "Anuncio por 50 kg"],
      ["anunciado", "recibido", -2, 10, 15, "Pesaje en andén: bruto 53 kg, recipiente 3 kg (neto 50 kg)"],
      ["recibido", "en_control", -2, 10, 50, "Revisión fitosanitaria"],
      ["en_control", "rechazado", -2, 11, 30, "Rechazado: exceso de humedad superficial y daños mecánicos"],
    ],
  })

  crearLote({
    productor: prd3,
    producto: calabaza,
    estado: "cancelado",
    estimada: 95,
    prevista: 1,
    pasos: [
      ["", "anunciado", -1, 12, 0, "Anuncio registrado por 95 kg"],
      ["anunciado", "cancelado", 0, 6, 50, "Cancelado por el productor antes del traslado al centro"],
    ],
  })

  const crearDespacho = (lote, punto, cantidad, diasAtras, hora) => {
    const d = new Record(colDespachos)
    d.set("lote", lote.id)
    d.set("punto_venta", punto.id)
    d.set("cantidad", cantidad)
    d.set("fecha", instanteRelativo(diasAtras, hora, 15))
    app.save(d)
  }

  crearDespacho(lot1, pvCentral, 40, -3, 13)
  crearDespacho(lot4, pvNorte, 60, -2, 14)
  crearDespacho(lot4, pvSur, 35, -1, 15)
  crearDespacho(lot5, pvCentral, 50, -4, 11)

  const crearPago = (productor, monto, diasAtras, referencia) => {
    const p = new Record(colPagos)
    p.set("productor", productor.id)
    p.set("monto", monto)
    p.set("fecha", instanteRelativo(diasAtras, 16, 0))
    p.set("referencia", referencia)
    app.save(p)
  }

  crearPago(prd1, 12000, -3, "Liquidación lote inicial de tomate")
  crearPago(prd1, 9750, -1, "Liquidación completa de plátano vianda")
  crearPago(prd2, 5400, -1, "Anticipo parcial transferencia cooperativa")
  crearPago(prd4, 2500, 0, "Abono parcial en caja central")
}, (app) => {})
