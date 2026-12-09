import { useCallback, useEffect, useState } from 'react'
import { useSearchParams } from 'react-router'
import InsigniaEtapa from '../componentes/InsigniaEtapa'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { extraerMensajeError, pb } from '../servicios/servidor'
import { ETIQUETAS_ETAPA, formatoFechaCorta, formatoFechaHora, formatoKilos, formatoMoneda } from '../utilidades/formato'

function PaginaHistoriales() {
  const [searchParams] = useSearchParams()
  const loteInicial = searchParams.get('lote') || ''
  const productorInicial = searchParams.get('productor') || ''

  const [pestana, setPestana] = useState(
    productorInicial ? 'productor' : 'lote'
  )

  const [lotes, setLotes] = useState([])
  const [productores, setProductores] = useState([])
  const [puntosVenta, setPuntosVenta] = useState([])
  const [eventos, setEventos] = useState([])
  const [despachos, setDespachos] = useState([])
  const [pagos, setPagos] = useState([])

  const [loteId, setLoteId] = useState(loteInicial)
  const [productorId, setProductorId] = useState(productorInicial)
  const [puntoId, setPuntoId] = useState('')
  const [error, setError] = useState('')

  const cargar = useCallback(async () => {
    try {
      const [lLotes, lProd, lPuntos, lEv, lDesp, lPagos] = await Promise.all([
        pb.collection('lotes').getFullList({ sort: '-created', expand: 'productor,producto' }),
        pb.collection('productores').getFullList({ sort: 'codigo' }),
        pb.collection('puntos_venta').getFullList({ sort: 'nombre' }),
        pb.collection('eventos').getFullList({ sort: 'fecha' }),
        pb.collection('despachos').getFullList({ sort: '-fecha', expand: 'lote,lote.producto,punto_venta' }),
        pb.collection('pagos').getFullList({ sort: '-fecha' }),
      ])
      setLotes(lLotes)
      setProductores(lProd)
      setPuntosVenta(lPuntos)
      setEventos(lEv)
      setDespachos(lDesp)
      setPagos(lPagos)

      if (!loteId && lLotes.length > 0) setLoteId(lLotes[0].id)
      if (!productorId && lProd.length > 0) setProductorId(lProd[0].id)
      if (!puntoId && lPuntos.length > 0) setPuntoId(lPuntos[0].id)
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }, [loteId, productorId, puntoId])

  useEffect(() => {
    cargar()
  }, [cargar])

  useSincronizacionViva(cargar)

  const loteActual = lotes.find((l) => l.id === loteId) || null
  const eventosLote = eventos.filter((e) => e.lote === loteId)
  const despachosLote = despachos.filter((d) => d.lote === loteId)

  const productorActual = productores.find((p) => p.id === productorId) || null
  const lotesProductor = lotes.filter((l) => l.productor === productorId)
  const pagosProductor = pagos.filter((p) => p.productor === productorId)

  const puntoActual = puntosVenta.find((pv) => pv.id === puntoId) || null
  const despachosPunto = despachos.filter((d) => d.punto_venta === puntoId)
  const totalRecibidoPunto = despachosPunto.reduce((acc, d) => acc + Number(d.cantidad || 0), 0)

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Trazabilidad e Historiales Completos</h1>
          <p>Consulta la cronología auditable por lote, por productor o por punto de venta.</p>
        </div>
        <div className="fila-acciones">
          <button
            type="button"
            className={pestana === 'lote' ? 'boton boton-primario' : 'boton boton-secundario'}
            onClick={() => setPestana('lote')}
          >
            Por lote
          </button>
          <button
            type="button"
            className={pestana === 'productor' ? 'boton boton-primario' : 'boton boton-secundario'}
            onClick={() => setPestana('productor')}
          >
            Por productor
          </button>
          <button
            type="button"
            className={pestana === 'punto' ? 'boton boton-primario' : 'boton boton-secundario'}
            onClick={() => setPestana('punto')}
          >
            Por punto de venta
          </button>
        </div>
      </div>

      {error && <div className="alerta alerta-error">{error}</div>}

      {pestana === 'lote' && (
        <article className="tarjeta">
          <div className="barra-filtros">
            <div className="campo-grupo">
              <label htmlFor="selector-hist-lote">Selecciona el lote</label>
              <select
                id="selector-hist-lote"
                className="campo-selector"
                value={loteId}
                onChange={(e) => setLoteId(e.target.value)}
              >
                {lotes.map((l) => (
                  <option key={l.id} value={l.id}>
                    {l.codigo} · {l.expand?.producto?.nombre} · {l.expand?.productor?.nombre}
                  </option>
                ))}
              </select>
            </div>
          </div>

          {loteActual && (
            <div className="rejilla-dos">
              <div>
                <h2>Línea de tiempo de {loteActual.codigo}</h2>
                <p className="marca-subtitulo" style={{ marginTop: '0.25rem' }}>
                  Productor: {loteActual.expand?.productor?.nombre} ({loteActual.expand?.productor?.codigo}) ·{' '}
                  <InsigniaEtapa estado={loteActual.estado} />
                </p>

                <ol className="linea-tiempo">
                  {eventosLote.map((ev) => (
                    <li key={ev.id}>
                      <div style={{ display: 'flex', justifyContent: 'space-between', gap: '0.5rem' }}>
                        <strong>
                          {ev.estado_anterior
                            ? `${ETIQUETAS_ETAPA[ev.estado_anterior]} → ${ETIQUETAS_ETAPA[ev.estado_nuevo]}`
                            : `Creado en ${ETIQUETAS_ETAPA[ev.estado_nuevo]}`}
                        </strong>
                        <time className="codigo-dato">{formatoFechaHora(ev.fecha)}</time>
                      </div>
                      {ev.detalle && <p className="marca-subtitulo">{ev.detalle}</p>}
                    </li>
                  ))}
                </ol>
              </div>

              <div>
                <h2>Ficha congelada y salidas del lote</h2>
                <div className="tabla-envoltorio" style={{ marginTop: '0.75rem' }}>
                  <table className="tabla-datos">
                    <tbody>
                      <tr>
                        <th>Producto</th>
                        <td>{loteActual.expand?.producto?.nombre}</td>
                      </tr>
                      <tr>
                        <th>Cantidad estimada</th>
                        <td className="codigo-dato">{formatoKilos(loteActual.cantidad_estimada)}</td>
                      </tr>
                      <tr>
                        <th>Peso neto / tara</th>
                        <td className="codigo-dato">
                          {loteActual.peso_neto !== null
                            ? `${formatoKilos(loteActual.peso_neto)} (bruto ${loteActual.peso_bruto} − recip. ${loteActual.peso_recipiente})`
                            : 'Sin pesaje registrado'}
                        </td>
                      </tr>
                      <tr>
                        <th>Calidad y valor</th>
                        <td className="codigo-dato">
                          {loteActual.estado === 'aceptado'
                            ? `Calidad ${loteActual.calidad} · ${formatoMoneda(loteActual.precio_kilo)}/kg · Total ${formatoMoneda(loteActual.valor)}`
                            : loteActual.estado === 'rechazado'
                              ? `Rechazado: ${loteActual.motivo_rechazo}`
                              : '—'}
                        </td>
                      </tr>
                      <tr>
                        <th>Existencia restante</th>
                        <td className="codigo-dato">{formatoKilos(loteActual.existencia)}</td>
                      </tr>
                    </tbody>
                  </table>
                </div>

                {despachosLote.length > 0 && (
                  <div style={{ marginTop: '1rem' }}>
                    <h3>Salidas desde este lote</h3>
                    <div className="tabla-envoltorio" style={{ marginTop: '0.5rem' }}>
                      <table className="tabla-datos">
                        <thead>
                          <tr>
                            <th>Fecha</th>
                            <th>Punto de venta</th>
                            <th>Kilos</th>
                          </tr>
                        </thead>
                        <tbody>
                          {despachosLote.map((d) => (
                            <tr key={d.id}>
                              <td>{formatoFechaHora(d.fecha)}</td>
                              <td>{d.expand?.punto_venta?.nombre}</td>
                              <td className="codigo-dato">{formatoKilos(d.cantidad)}</td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                )}
              </div>
            </div>
          )}
        </article>
      )}

      {pestana === 'productor' && (
        <article className="tarjeta">
          <div className="barra-filtros">
            <div className="campo-grupo">
              <label htmlFor="selector-hist-prd">Selecciona el productor</label>
              <select
                id="selector-hist-prd"
                className="campo-selector"
                value={productorId}
                onChange={(e) => setProductorId(e.target.value)}
              >
                {productores.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.codigo} · {p.nombre}
                  </option>
                ))}
              </select>
            </div>
          </div>

          {productorActual && (
            <>
              <div className="rejilla-tres" style={{ marginBottom: '1.2rem' }}>
                <div className="tarjeta">
                  <p className="metrica-etiqueta">Total acreditado</p>
                  <p className="metrica-valor">{formatoMoneda(productorActual.total_acreditado)}</p>
                </div>
                <div className="tarjeta">
                  <p className="metrica-etiqueta">Total pagado</p>
                  <p className="metrica-valor">{formatoMoneda(productorActual.total_pagado)}</p>
                </div>
                <div className="tarjeta">
                  <p className="metrica-etiqueta">Saldo pendiente</p>
                  <p className="metrica-valor">{formatoMoneda(productorActual.saldo_pendiente)}</p>
                </div>
              </div>

              <div className="rejilla-dos">
                <div>
                  <h2>Lotes de {productorActual.nombre}</h2>
                  {lotesProductor.length === 0 ? (
                    <p className="vacio">Este productor aún no tiene entregas registradas.</p>
                  ) : (
                    <div className="tabla-envoltorio" style={{ marginTop: '0.6rem' }}>
                      <table className="tabla-datos">
                        <thead>
                          <tr>
                            <th>Código</th>
                            <th>Producto</th>
                            <th>Etapa</th>
                            <th>Peso / Valor</th>
                          </tr>
                        </thead>
                        <tbody>
                          {lotesProductor.map((l) => (
                            <tr key={l.id}>
                              <td className="codigo-dato">{l.codigo}</td>
                              <td>{l.expand?.producto?.nombre}</td>
                              <td>
                                <InsigniaEtapa estado={l.estado} />
                              </td>
                              <td className="codigo-dato">
                                {l.peso_neto !== null ? formatoKilos(l.peso_neto) : formatoKilos(l.cantidad_estimada)}
                                {l.estado === 'aceptado' ? ` · ${formatoMoneda(l.valor)}` : ''}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>

                <div>
                  <h2>Pagos recibidos</h2>
                  {pagosProductor.length === 0 ? (
                    <p className="vacio">Sin pagos registrados para este productor.</p>
                  ) : (
                    <div className="tabla-envoltorio" style={{ marginTop: '0.6rem' }}>
                      <table className="tabla-datos">
                        <thead>
                          <tr>
                            <th>Fecha</th>
                            <th>Referencia</th>
                            <th>Monto</th>
                          </tr>
                        </thead>
                        <tbody>
                          {pagosProductor.map((pg) => (
                            <tr key={pg.id}>
                              <td>{formatoFechaHora(pg.fecha)}</td>
                              <td>{pg.referencia || '—'}</td>
                              <td className="codigo-dato">{formatoMoneda(pg.monto)}</td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>
              </div>
            </>
          )}
        </article>
      )}

      {pestana === 'punto' && (
        <article className="tarjeta">
          <div className="barra-filtros">
            <div className="campo-grupo">
              <label htmlFor="selector-hist-punto">Selecciona el punto de venta</label>
              <select
                id="selector-hist-punto"
                className="campo-selector"
                value={puntoId}
                onChange={(e) => setPuntoId(e.target.value)}
              >
                {puntosVenta.map((pv) => (
                  <option key={pv.id} value={pv.id}>
                    {pv.nombre}
                  </option>
                ))}
              </select>
            </div>
          </div>

          {puntoActual && (
            <>
              <div style={{ marginBottom: '1rem' }}>
                <h2>{puntoActual.nombre}</h2>
                <p className="marca-subtitulo">
                  {puntoActual.direccion || 'Sin dirección especificada'} · Total histórico enviado:{' '}
                  <strong>{formatoKilos(totalRecibidoPunto)}</strong>
                </p>
              </div>

              {despachosPunto.length === 0 ? (
                <p className="vacio">Este punto de venta todavía no registra despachos.</p>
              ) : (
                <div className="tabla-envoltorio">
                  <table className="tabla-datos">
                    <thead>
                      <tr>
                        <th>Fecha</th>
                        <th>Lote de origen</th>
                        <th>Producto</th>
                        <th>Vencimiento del lote</th>
                        <th>Kilos enviados</th>
                      </tr>
                    </thead>
                    <tbody>
                      {despachosPunto.map((d) => (
                        <tr key={d.id}>
                          <td>{formatoFechaHora(d.fecha)}</td>
                          <td className="codigo-dato">{d.expand?.lote?.codigo}</td>
                          <td>{d.expand?.lote?.expand?.producto?.nombre}</td>
                          <td>{formatoFechaCorta(d.expand?.lote?.fecha_vencimiento)}</td>
                          <td className="codigo-dato">{formatoKilos(d.cantidad)}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </>
          )}
        </article>
      )}
    </section>
  )
}

export default PaginaHistoriales
