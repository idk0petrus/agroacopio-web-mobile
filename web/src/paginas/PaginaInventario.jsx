import IconoProducto from '../componentes/IconoProducto'
import { useCallback, useEffect, useState } from 'react'
import { Link } from 'react-router'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { apiCentro, extraerMensajeError } from '../servicios/servidor'
import { formatoFechaCorta, formatoKilos, formatoMoneda } from '../utilidades/formato'

function PaginaInventario() {
  const [inventario, setInventario] = useState(null)
  const [cargando, setCargando] = useState(true)
  const [error, setError] = useState('')
  const [soloAlertas, setSoloAlertas] = useState(false)

  const cargar = useCallback(async () => {
    try {
      const res = await apiCentro.inventario()
      setInventario(res)
      setError('')
    } catch (err) {
      setError(extraerMensajeError(err))
    } finally {
      setCargando(false)
    }
  }, [])

  useEffect(() => {
    cargar()
  }, [cargar])

  useSincronizacionViva(cargar)

  if (cargando && !inventario) {
    return <p className="vacio">Calculando existencias y vencimientos...</p>
  }

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Inventario Perecedero</h1>
          <p>Existencias agrupadas por producto y ordenadas estrictamente por el lote que vence primero.</p>
        </div>
        <div className="fila-acciones">
          <button
            type="button"
            className={soloAlertas ? 'boton boton-acento' : 'boton boton-secundario'}
            onClick={() => setSoloAlertas(!soloAlertas)}
          >
            {soloAlertas ? 'Mostrando solo por vencer / vencidos' : 'Filtrar por vencer o vencidos'}
          </button>
          <Link to="/despachos" className="boton boton-primario">
            Ir a despachos
          </Link>
        </div>
      </div>

      {error && <div className="alerta alerta-error">{error}</div>}

      <div style={{ display: 'flex', flexDirection: 'column', gap: '1.2rem' }}>
        {(inventario?.productos || []).map((prod) => {
          const lotesVisibles = soloAlertas
            ? prod.lotes.filter((l) => l.por_vencer || l.vencido)
            : prod.lotes

          if (soloAlertas && lotesVisibles.length === 0) return null

          return (
            <article key={prod.id} className="tarjeta">
              <div
                style={{
                  display: 'flex',
                  flexWrap: 'wrap',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  gap: '0.75rem',
                  marginBottom: '0.9rem',
                }}
              >
                <div>
                  <h2 className="titulo-producto"><IconoProducto nombre={prod.nombre} /> {prod.nombre}</h2>
                  <p className="marca-subtitulo">
                    Vida útil: {prod.dias_vida_util} días · Precio vigente: {formatoMoneda(prod.precio_kilo)}/kg
                  </p>
                </div>
                <div className="insignia aceptado" style={{ fontSize: '0.95rem', padding: '0.4rem 0.9rem' }}>
                  Total disponible: {formatoKilos(prod.existencia_total)}
                </div>
              </div>

              {lotesVisibles.length === 0 ? (
                <p className="vacio" style={{ padding: '0.8rem 0' }}>
                  Sin lotes con existencias disponibles para este producto.
                </p>
              ) : (
                <div className="tabla-envoltorio">
                  <table className="tabla-datos">
                    <thead>
                      <tr>
                        <th>Orden FIFO</th>
                        <th>Lote</th>
                        <th>Productor</th>
                        <th>Calidad</th>
                        <th>Recepción</th>
                        <th>Vencimiento</th>
                        <th>Existencia</th>
                        <th>Estado sanitario</th>
                      </tr>
                    </thead>
                    <tbody>
                      {lotesVisibles.map((lote) => (
                        <tr key={lote.id}>
                          <td>
                            {lote.es_siguiente_fifo ? (
                              <span className="insignia aceptado">1.º en salir</span>
                            ) : lote.vencido ? (
                              <span className="insignia rechazado">Bloqueado</span>
                            ) : (
                              <span className="insignia cancelado">En espera</span>
                            )}
                          </td>
                          <td className="codigo-dato">{lote.codigo}</td>
                          <td>
                            {lote.productor_nombre} <span className="codigo-dato">({lote.productor_codigo})</span>
                          </td>
                          <td>Calidad {lote.calidad}</td>
                          <td>{formatoFechaCorta(lote.fecha_recepcion)}</td>
                          <td className="codigo-dato">{formatoFechaCorta(lote.fecha_vencimiento)}</td>
                          <td className="codigo-dato">
                            <strong>{formatoKilos(lote.existencia)}</strong>
                            <small className="marca-subtitulo"> / {formatoKilos(lote.peso_neto)}</small>
                          </td>
                          <td>
                            {lote.vencido && (
                              <span className="insignia rechazado">
                                Vencido ({Math.abs(lote.dias_para_vencer)} d)
                              </span>
                            )}
                            {!lote.vencido && lote.por_vencer && (
                              <span className="insignia en_control">
                                Por vencer ({lote.dias_para_vencer === 0 ? 'hoy' : `${lote.dias_para_vencer} d`})
                              </span>
                            )}
                            {!lote.vencido && !lote.por_vencer && (
                              <span className="insignia anunciado">{lote.dias_para_vencer} días restantes</span>
                            )}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </article>
          )
        })}
      </div>
    </section>
  )
}

export default PaginaInventario
