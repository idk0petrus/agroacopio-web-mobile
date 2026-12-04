import { useCallback, useEffect, useMemo, useState } from 'react'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { apiCentro, extraerMensajeError, pb } from '../servicios/servidor'
import { formatoFechaCorta, formatoFechaHora, formatoKilos } from '../utilidades/formato'

function PaginaDespachos() {
  const [inventario, setInventario] = useState([])
  const [puntosVenta, setPuntosVenta] = useState([])
  const [despachos, setDespachos] = useState([])
  const [loteId, setLoteId] = useState('')
  const [puntoId, setPuntoId] = useState('')
  const [cantidad, setCantidad] = useState('')
  const [enviando, setEnviando] = useState(false)
  const [error, setError] = useState('')
  const [sugerenciaFifo, setSugerenciaFifo] = useState(null)
  const [exito, setExito] = useState('')

  const cargar = useCallback(async () => {
    try {
      const [inv, listaPuntos, listaDespachos] = await Promise.all([
        apiCentro.inventario(),
        pb.collection('puntos_venta').getFullList({ sort: 'nombre' }),
        pb.collection('despachos').getFullList({
          sort: '-fecha',
          expand: 'lote,lote.producto,punto_venta',
        }),
      ])
      setInventario(inv.productos || [])
      setPuntosVenta(listaPuntos)
      setDespachos(listaDespachos)
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }, [])

  useEffect(() => {
    cargar()
  }, [cargar])

  useSincronizacionViva(cargar)

  const lotesConStock = useMemo(() => {
    const salida = []
    for (const prod of inventario) {
      for (const lote of prod.lotes) {
        salida.push({
          ...lote,
          producto_nombre: prod.nombre,
        })
      }
    }
    return salida
  }, [inventario])

  const loteSeleccionado = lotesConStock.find((l) => l.id === loteId) || null

  async function registrarSalida(evento) {
    evento.preventDefault()
    setEnviando(true)
    setError('')
    setExito('')
    setSugerenciaFifo(null)

    try {
      const creado = await apiCentro.despachar({
        lote: loteId,
        punto_venta: puntoId,
        cantidad: Number(cantidad),
      })
      setExito(
        `Despacho registrado correctamente (${formatoKilos(creado.cantidad)}). Quedan ${formatoKilos(creado.existencia_restante)} en el lote.`
      )
      setCantidad('')
      await cargar()
    } catch (err) {
      setError(err.message || extraerMensajeError(err))
      if (err.datos && err.datos.regla === 'fifo' && err.datos.lote_sugerido_id) {
        setSugerenciaFifo(err.datos)
      }
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Despachos a Puntos de Venta</h1>
          <p>El servidor exige despachar siempre primero el lote vigente que vence antes de cada producto.</p>
        </div>
      </div>

      {error && (
        <div className="alerta alerta-error">
          <span>{error}</span>
          {sugerenciaFifo && (
            <button
              type="button"
              className="boton boton-primario boton-compacto"
              onClick={() => {
                setLoteId(sugerenciaFifo.lote_sugerido_id)
                setError('')
                setSugerenciaFifo(null)
              }}
            >
              Seleccionar {sugerenciaFifo.lote_sugerido_codigo}
            </button>
          )}
        </div>
      )}

      {exito && <div className="alerta alerta-exito">{exito}</div>}

      <div className="rejilla-dos">
        <article className="tarjeta">
          <h2>Nuevo despacho</h2>
          <p className="marca-subtitulo" style={{ marginBottom: '1rem' }}>
            Indica el lote aceptado, el destino y los kilos exactos que salen del almacén.
          </p>

          <form onSubmit={registrarSalida} style={{ display: 'flex', flexDirection: 'column', gap: '0.9rem' }}>
            <div className="campo-grupo">
              <label htmlFor="despacho-lote">Lote de origen</label>
              <select
                id="despacho-lote"
                className="campo-selector"
                required
                value={loteId}
                onChange={(e) => setLoteId(e.target.value)}
              >
                <option value="">Selecciona un lote con existencias...</option>
                {lotesConStock.map((l) => (
                  <option key={l.id} value={l.id}>
                    {l.es_siguiente_fifo ? '★ ' : ''}
                    {l.codigo} · {l.producto_nombre} · {l.existencia} kg · vence {formatoFechaCorta(l.fecha_vencimiento)}
                    {l.vencido ? ' (VENCIDO)' : ''}
                  </option>
                ))}
              </select>
            </div>

            {loteSeleccionado && (
              <div
                className={
                  loteSeleccionado.vencido
                    ? 'alerta alerta-error'
                    : loteSeleccionado.es_siguiente_fifo
                      ? 'alerta alerta-exito'
                      : 'alerta alerta-aviso'
                }
                style={{ marginBottom: 0 }}
              >
                <span>
                  {loteSeleccionado.vencido && 'Este lote ya venció; el servidor rechazará su despacho.'}
                  {!loteSeleccionado.vencido &&
                    loteSeleccionado.es_siguiente_fifo &&
                    `Lote prioritario para ${loteSeleccionado.producto_nombre}. Máximo disponible: ${formatoKilos(loteSeleccionado.existencia)}.`}
                  {!loteSeleccionado.vencido &&
                    !loteSeleccionado.es_siguiente_fifo &&
                    'Atención: existe otro lote vigente del mismo producto que vence antes.'}
                </span>
              </div>
            )}

            <div className="campo-grupo">
              <label htmlFor="despacho-punto">Punto de venta</label>
              <select
                id="despacho-punto"
                className="campo-selector"
                required
                value={puntoId}
                onChange={(e) => setPuntoId(e.target.value)}
              >
                <option value="">Selecciona un destino...</option>
                {puntosVenta.map((pv) => (
                  <option key={pv.id} value={pv.id}>
                    {pv.nombre}
                  </option>
                ))}
              </select>
            </div>

            <div className="campo-grupo">
              <label htmlFor="despacho-cantidad">Cantidad a despachar (kg)</label>
              <input
                id="despacho-cantidad"
                className="campo-entrada"
                type="number"
                step="0.01"
                min="0.01"
                required
                placeholder="Ej. 25"
                value={cantidad}
                onChange={(e) => setCantidad(e.target.value)}
              />
            </div>

            <button type="submit" className="boton boton-primario" disabled={enviando}>
              {enviando ? 'Despachando...' : 'Confirmar despacho'}
            </button>
          </form>
        </article>

        <article className="tarjeta">
          <h2>Despachos registrados</h2>
          <p className="marca-subtitulo" style={{ marginBottom: '0.85rem' }}>
            Registro histórico inmutable de salidas hacia puntos de venta
          </p>

          {despachos.length === 0 ? (
            <p className="vacio">Aún no se han efectuado despachos.</p>
          ) : (
            <div className="tabla-envoltorio">
              <table className="tabla-datos">
                <thead>
                  <tr>
                    <th>Fecha</th>
                    <th>Lote / Producto</th>
                    <th>Punto de venta</th>
                    <th>Cantidad</th>
                  </tr>
                </thead>
                <tbody>
                  {despachos.map((d) => (
                    <tr key={d.id}>
                      <td>{formatoFechaHora(d.fecha)}</td>
                      <td>
                        <div className="codigo-dato">{d.expand?.lote?.codigo}</div>
                        <small className="marca-subtitulo">{d.expand?.lote?.expand?.producto?.nombre}</small>
                      </td>
                      <td>{d.expand?.punto_venta?.nombre}</td>
                      <td className="codigo-dato">{formatoKilos(d.cantidad)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </article>
      </div>
    </section>
  )
}

export default PaginaDespachos
