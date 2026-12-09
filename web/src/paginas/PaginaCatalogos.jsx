import { useCallback, useEffect, useState } from 'react'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { extraerMensajeError, pb } from '../servicios/servidor'
import { formatoKilos, formatoMoneda } from '../utilidades/formato'

function PaginaCatalogos() {
  const [productores, setProductores] = useState([])
  const [productos, setProductos] = useState([])
  const [puntosVenta, setPuntosVenta] = useState([])
  const [error, setError] = useState('')
  const [exito, setExito] = useState('')

  const [nuevoProd, setNuevoProd] = useState({ nombre: '', telefono: '', finca: '' })
  const [nuevoArt, setNuevoArt] = useState({ nombre: '', precio_kilo: '', dias_vida_util: '' })
  const [nuevoPunto, setNuevoPunto] = useState({ nombre: '', direccion: '' })
  const [editandoPrecio, setEditandoPrecio] = useState({})

  const cargar = useCallback(async () => {
    try {
      const [lProd, lArt, lPuntos] = await Promise.all([
        pb.collection('productores').getFullList({ sort: 'codigo' }),
        pb.collection('productos').getFullList({ sort: 'nombre' }),
        pb.collection('puntos_venta').getFullList({ sort: 'nombre' }),
      ])
      setProductores(lProd)
      setProductos(lArt)
      setPuntosVenta(lPuntos)
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }, [])

  useEffect(() => {
    cargar()
  }, [cargar])

  useSincronizacionViva(cargar)

  async function crearProductor(e) {
    e.preventDefault()
    setError('')
    setExito('')
    try {
      const creado = await pb.collection('productores').create({
        nombre: nuevoProd.nombre,
        telefono: nuevoProd.telefono,
        finca: nuevoProd.finca,
      })
      setExito(`Productor registrado con código asignado ${creado.codigo}.`)
      setNuevoProd({ nombre: '', telefono: '', finca: '' })
      await cargar()
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }

  async function crearProducto(e) {
    e.preventDefault()
    setError('')
    setExito('')
    try {
      await pb.collection('productos').create({
        nombre: nuevoArt.nombre,
        precio_kilo: Number(nuevoArt.precio_kilo),
        dias_vida_util: Number(nuevoArt.dias_vida_util),
      })
      setExito('Producto incorporado al catálogo del centro.')
      setNuevoArt({ nombre: '', precio_kilo: '', dias_vida_util: '' })
      await cargar()
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }

  async function guardarPrecioProducto(prod) {
    const nuevoValor = Number(editandoPrecio[prod.id])
    if (!(nuevoValor > 0)) return
    setError('')
    setExito('')
    try {
      await pb.collection('productos').update(prod.id, { precio_kilo: nuevoValor })
      setExito(`Precio vigente de ${prod.nombre} actualizado a ${formatoMoneda(nuevoValor)}/kg (los lotes ya aceptados conservan su precio anterior).`)
      const copia = { ...editandoPrecio }
      delete copia[prod.id]
      setEditandoPrecio(copia)
      await cargar()
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }

  async function crearPunto(e) {
    e.preventDefault()
    setError('')
    setExito('')
    try {
      await pb.collection('puntos_venta').create({
        nombre: nuevoPunto.nombre,
        direccion: nuevoPunto.direccion,
      })
      setExito('Punto de venta agregado correctamente.')
      setNuevoPunto({ nombre: '', direccion: '' })
      await cargar()
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }

  async function eliminarRegistro(coleccion, id) {
    setError('')
    setExito('')
    try {
      await pb.collection(coleccion).delete(id)
      setExito('Registro eliminado.')
      await cargar()
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Catálogos del Centro</h1>
          <p>Alta de productores (con código automático), productos perecederos y puntos de venta.</p>
        </div>
      </div>

      {error && <div className="alerta alerta-error">{error}</div>}
      {exito && <div className="alerta alerta-exito">{exito}</div>}

      <div style={{ display: 'flex', flexDirection: 'column', gap: '1.35rem' }}>
        <article className="tarjeta">
          <h2>Productores registrados</h2>
          <form onSubmit={crearProductor} className="barra-filtros" style={{ marginTop: '0.85rem' }}>
            <div className="campo-grupo">
              <label htmlFor="prd-nombre">Nombre completo</label>
              <input
                id="prd-nombre"
                className="campo-entrada"
                type="text"
                required
                minLength={3}
                value={nuevoProd.nombre}
                onChange={(e) => setNuevoProd({ ...nuevoProd, nombre: e.target.value })}
              />
            </div>
            <div className="campo-grupo">
              <label htmlFor="prd-tel">Teléfono (8 dígitos)</label>
              <input
                id="prd-tel"
                className="campo-entrada"
                type="tel"
                pattern="[0-9]{8}"
                required
                placeholder="52345678"
                value={nuevoProd.telefono}
                onChange={(e) => setNuevoProd({ ...nuevoProd, telefono: e.target.value })}
              />
            </div>
            <div className="campo-grupo">
              <label htmlFor="prd-finca">Finca o cooperativa</label>
              <input
                id="prd-finca"
                className="campo-entrada"
                type="text"
                value={nuevoProd.finca}
                onChange={(e) => setNuevoProd({ ...nuevoProd, finca: e.target.value })}
              />
            </div>
            <button type="submit" className="boton boton-primario">
              Registrar productor
            </button>
          </form>

          <div className="tabla-envoltorio">
            <table className="tabla-datos">
              <thead>
                <tr>
                  <th>Código</th>
                  <th>Nombre</th>
                  <th>Teléfono</th>
                  <th>Finca</th>
                  <th>Acción</th>
                </tr>
              </thead>
              <tbody>
                {productores.map((p) => (
                  <tr key={p.id}>
                    <td className="codigo-dato">{p.codigo}</td>
                    <td>{p.nombre}</td>
                    <td className="codigo-dato">{p.telefono}</td>
                    <td>{p.finca || '—'}</td>
                    <td>
                      <button
                        type="button"
                        className="boton boton-peligro boton-compacto"
                        onClick={() => eliminarRegistro('productores', p.id)}
                      >
                        Eliminar
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </article>

        <div className="rejilla-dos-iguales">
          <article className="tarjeta">
            <h2>Catálogo de productos</h2>
            <form onSubmit={crearProducto} className="barra-filtros" style={{ marginTop: '0.85rem' }}>
              <div className="campo-grupo">
                <label htmlFor="art-nombre">Producto</label>
                <input
                  id="art-nombre"
                  className="campo-entrada"
                  type="text"
                  required
                  value={nuevoArt.nombre}
                  onChange={(e) => setNuevoArt({ ...nuevoArt, nombre: e.target.value })}
                />
              </div>
              <div className="campo-grupo">
                <label htmlFor="art-precio">Precio/kg</label>
                <input
                  id="art-precio"
                  className="campo-entrada"
                  type="number"
                  step="0.01"
                  min="0.01"
                  required
                  value={nuevoArt.precio_kilo}
                  onChange={(e) => setNuevoArt({ ...nuevoArt, precio_kilo: e.target.value })}
                />
              </div>
              <div className="campo-grupo">
                <label htmlFor="art-vida">Vida útil (días)</label>
                <input
                  id="art-vida"
                  className="campo-entrada"
                  type="number"
                  min="1"
                  step="1"
                  required
                  value={nuevoArt.dias_vida_util}
                  onChange={(e) => setNuevoArt({ ...nuevoArt, dias_vida_util: e.target.value })}
                />
              </div>
              <button type="submit" className="boton boton-primario">
                Agregar
              </button>
            </form>

            <div className="tabla-envoltorio">
              <table className="tabla-datos">
                <thead>
                  <tr>
                    <th>Producto</th>
                    <th>Precio vigente</th>
                    <th>Vida útil</th>
                    <th>Stock</th>
                    <th>Acción</th>
                  </tr>
                </thead>
                <tbody>
                  {productos.map((art) => (
                    <tr key={art.id}>
                      <td>
                        <strong>{art.nombre}</strong>
                      </td>
                      <td>
                        <div className="fila-acciones">
                          <input
                            aria-label={`Precio de ${art.nombre}`}
                            className="campo-entrada"
                            style={{ width: '95px', padding: '0.3rem 0.5rem' }}
                            type="number"
                            step="0.01"
                            min="0.01"
                            value={
                              editandoPrecio[art.id] !== undefined
                                ? editandoPrecio[art.id]
                                : art.precio_kilo
                            }
                            onChange={(e) =>
                              setEditandoPrecio({ ...editandoPrecio, [art.id]: e.target.value })
                            }
                          />
                          {editandoPrecio[art.id] !== undefined && (
                            <button
                              type="button"
                              className="boton boton-primario boton-compacto"
                              onClick={() => guardarPrecioProducto(art)}
                            >
                              Fijar
                            </button>
                          )}
                        </div>
                      </td>
                      <td className="codigo-dato">{art.dias_vida_util} d</td>
                      <td className="codigo-dato">{formatoKilos(art.existencia)}</td>
                      <td>
                        <button
                          type="button"
                          className="boton boton-peligro boton-compacto"
                          onClick={() => eliminarRegistro('productos', art.id)}
                        >
                          Eliminar
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </article>

          <article className="tarjeta">
            <h2>Puntos de venta</h2>
            <form onSubmit={crearPunto} className="barra-filtros" style={{ marginTop: '0.85rem' }}>
              <div className="campo-grupo">
                <label htmlFor="pv-nombre">Nombre del destino</label>
                <input
                  id="pv-nombre"
                  className="campo-entrada"
                  type="text"
                  required
                  value={nuevoPunto.nombre}
                  onChange={(e) => setNuevoPunto({ ...nuevoPunto, nombre: e.target.value })}
                />
              </div>
              <div className="campo-grupo">
                <label htmlFor="pv-dir">Dirección</label>
                <input
                  id="pv-dir"
                  className="campo-entrada"
                  type="text"
                  value={nuevoPunto.direccion}
                  onChange={(e) => setNuevoPunto({ ...nuevoPunto, direccion: e.target.value })}
                />
              </div>
              <button type="submit" className="boton boton-primario">
                Agregar
              </button>
            </form>

            <div className="tabla-envoltorio">
              <table className="tabla-datos">
                <thead>
                  <tr>
                    <th>Nombre</th>
                    <th>Dirección</th>
                    <th>Acción</th>
                  </tr>
                </thead>
                <tbody>
                  {puntosVenta.map((pv) => (
                    <tr key={pv.id}>
                      <td>
                        <strong>{pv.nombre}</strong>
                      </td>
                      <td>{pv.direccion || '—'}</td>
                      <td>
                        <button
                          type="button"
                          className="boton boton-peligro boton-compacto"
                          onClick={() => eliminarRegistro('puntos_venta', pv.id)}
                        >
                          Eliminar
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </article>
        </div>
      </div>
    </section>
  )
}

export default PaginaCatalogos
