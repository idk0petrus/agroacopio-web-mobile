migrate((app) => {
  const ABIERTA = ""
  const CERRADA = null
  const creado = () => ({ type: "autodate", name: "created", onCreate: true, onUpdate: false })
  const editado = () => ({ type: "autodate", name: "updated", onCreate: true, onUpdate: true })

  const productores = new Collection({
    type: "base",
    name: "productores",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: ABIERTA,
    updateRule: ABIERTA,
    deleteRule: ABIERTA,
    fields: [
      { type: "text", name: "codigo", required: true, max: 20, presentable: true },
      { type: "text", name: "nombre", required: true, min: 3, max: 120, presentable: true },
      { type: "text", name: "telefono", required: true, pattern: "^[0-9]{8}$" },
      { type: "text", name: "finca", max: 140 },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productores_codigo ON productores (codigo)",
      "CREATE UNIQUE INDEX idx_productores_telefono ON productores (telefono)",
    ],
  })
  app.save(productores)

  const productos = new Collection({
    type: "base",
    name: "productos",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: ABIERTA,
    updateRule: ABIERTA,
    deleteRule: ABIERTA,
    fields: [
      { type: "text", name: "nombre", required: true, min: 2, max: 80, presentable: true },
      { type: "number", name: "precio_kilo", required: true, min: 0.01 },
      { type: "number", name: "dias_vida_util", required: true, min: 1, onlyInt: true },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productos_nombre ON productos (nombre)",
    ],
  })
  app.save(productos)

  const puntosVenta = new Collection({
    type: "base",
    name: "puntos_venta",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: ABIERTA,
    updateRule: ABIERTA,
    deleteRule: ABIERTA,
    fields: [
      { type: "text", name: "nombre", required: true, min: 2, max: 120, presentable: true },
      { type: "text", name: "direccion", max: 200 },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_puntos_venta_nombre ON puntos_venta (nombre)",
    ],
  })
  app.save(puntosVenta)

  const lotes = new Collection({
    type: "base",
    name: "lotes",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: ABIERTA,
    updateRule: ABIERTA,
    deleteRule: CERRADA,
    fields: [
      { type: "text", name: "codigo", required: true, max: 30, presentable: true },
      { type: "relation", name: "productor", required: true, collectionId: productores.id, cascadeDelete: false, maxSelect: 1 },
      { type: "relation", name: "producto", required: true, collectionId: productos.id, cascadeDelete: false, maxSelect: 1 },
      { type: "select", name: "estado", required: true, maxSelect: 1, values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"] },
      { type: "number", name: "cantidad_estimada", required: true, min: 0.001 },
      { type: "date", name: "fecha_prevista", required: true },
      { type: "date", name: "fecha_recepcion" },
      { type: "number", name: "peso_bruto", min: 0 },
      { type: "number", name: "peso_recipiente", min: 0 },
      { type: "select", name: "calidad", maxSelect: 1, values: ["A", "B", "C"] },
      { type: "number", name: "precio_kilo", min: 0 },
      { type: "text", name: "motivo_rechazo", max: 500 },
      { type: "file", name: "fotos", maxSelect: 3, maxSize: 5242880, mimeTypes: ["image/jpeg", "image/png", "image/webp"], thumbs: ["160x160", "480x0"] },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_lotes_codigo ON lotes (codigo)",
      "CREATE INDEX idx_lotes_productor ON lotes (productor)",
      "CREATE INDEX idx_lotes_producto_estado ON lotes (producto, estado)",
    ],
  })
  app.save(lotes)

  const eventos = new Collection({
    type: "base",
    name: "eventos",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: CERRADA,
    updateRule: CERRADA,
    deleteRule: CERRADA,
    fields: [
      { type: "relation", name: "lote", required: true, collectionId: lotes.id, cascadeDelete: false, maxSelect: 1 },
      { type: "text", name: "estado_anterior", max: 20 },
      { type: "text", name: "estado_nuevo", required: true, max: 20 },
      { type: "date", name: "fecha", required: true },
      { type: "text", name: "detalle", max: 500 },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE INDEX idx_eventos_lote_fecha ON eventos (lote, fecha)",
    ],
  })
  app.save(eventos)

  const despachos = new Collection({
    type: "base",
    name: "despachos",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: ABIERTA,
    updateRule: CERRADA,
    deleteRule: CERRADA,
    fields: [
      { type: "relation", name: "lote", required: true, collectionId: lotes.id, cascadeDelete: false, maxSelect: 1 },
      { type: "relation", name: "punto_venta", required: true, collectionId: puntosVenta.id, cascadeDelete: false, maxSelect: 1 },
      { type: "number", name: "cantidad", required: true, min: 0.001 },
      { type: "date", name: "fecha", required: true },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE INDEX idx_despachos_lote ON despachos (lote)",
      "CREATE INDEX idx_despachos_punto ON despachos (punto_venta)",
    ],
  })
  app.save(despachos)

  const pagos = new Collection({
    type: "base",
    name: "pagos",
    listRule: ABIERTA,
    viewRule: ABIERTA,
    createRule: ABIERTA,
    updateRule: CERRADA,
    deleteRule: CERRADA,
    fields: [
      { type: "relation", name: "productor", required: true, collectionId: productores.id, cascadeDelete: false, maxSelect: 1 },
      { type: "number", name: "monto", required: true, min: 0.01 },
      { type: "date", name: "fecha", required: true },
      { type: "text", name: "referencia", max: 80 },
      creado(),
      editado(),
    ],
    indexes: [
      "CREATE INDEX idx_pagos_productor ON pagos (productor)",
    ],
  })
  app.save(pagos)
}, (app) => {
  const orden = ["pagos", "despachos", "eventos", "lotes", "puntos_venta", "productos", "productores"]
  for (const nombre of orden) {
    try {
      app.delete(app.findCollectionByNameOrId(nombre))
    } catch (_) {}
  }
})
