migrate((app) => {
  const despachos = app.findCollectionByNameOrId("despachos")
  despachos.createRule = ""
  app.save(despachos)

  const pagos = app.findCollectionByNameOrId("pagos")
  pagos.createRule = ""
  app.save(pagos)
}, (app) => {
  const despachos = app.findCollectionByNameOrId("despachos")
  despachos.createRule = null
  app.save(despachos)

  const pagos = app.findCollectionByNameOrId("pagos")
  pagos.createRule = null
  app.save(pagos)
})
