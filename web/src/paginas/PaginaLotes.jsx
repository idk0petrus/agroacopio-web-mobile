import { useCallback, useEffect, useMemo, useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import InsigniaEtapa from '../componentes/InsigniaEtapa'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { apiCentro, extraerMensajeError, pb, urlFotoLote } from '../servicios/servidor'
import {
  FACTORES_CALIDAD,
  LISTA_ETAPAS,
  ETIQUETAS_ETAPA,
  fechaHoyIso,
  formatoFechaCorta,
  formatoKilos,
  formatoMoneda,
} from '../utilidades/formato'

function PaginaLotes() {
  const [searchParams, setSearchParams] = useSearchParams()
  const [lotes, setLotes] = useState([])
  const [productos, setProductos] = useState([])
  const [productores, setProductores] = useState([])
  const [cargando, setCargando] = useState(true)
  const [mensajeError, setMensajeError] = useState('')
  const [mensajeExito, setMensajeExito] = useState('')

  const [filtroEstado, setFiltroEstado] = useState(searchParams.get('estado') || '')
  const [filtroProducto, setFiltroProducto] = useState('')
  const [filtroProductor, setFiltroProductor] = useState('')
  const [busqueda, setBusqueda] = useState('')

  const [modalDirecto, setModalDirecto] = useState(false)
  const [formDirecto, setFormDirecto] = useState({
    Modo: 'directo',
    productor: '',
    producto: '',
    peso_bruto: '',
    peso_recipiente: '',
    cantidad_estimada: '',
    fecha_prevista: fechaHoyIso(),
  })

  const [accionActiva, setAccionActiva] = useState(null)
  const [pesoBruto, setPesoBruto] = useState('')
  const [pesoRecipiente, setPesoRecipiente] = useState('')
  const [calidadElegida, setCalidadElegida] = useState('A')
  const [motivoRechazo, setMotivoRechazo] = useState('')
  const [procesando, setProcesando] = useState(false)

  const cargarTodo = useCallback(async () => {
    try {
      const [listaLotes, listaProductos, listaProductores] = await Promise.all([
        pb.collection('lotes').getFullList({ sort: '-created', expand: 'productor,producto' }),
        pb.collection('productos').getFullList({ sort: 'nombre' }),
        pb.collection('productores').getFullList({ sort: 'nombre' }),
      ])
      setLotes(listaLotes)
      setProductos(listaProductos)
      setProductores(listaProductores)
      setMensajeError('')
    } catch (err) {
      setMensajeError(extraerMensajeError(err))
    } finally {
      setCargando(false)
    }
  }, [])

  useEffect(() => {
    cargarTodo()
  }, [cargarTodo])

  useSincronizacionViva(cargarTodo)

  const lotesFiltrados = useMemo(() => {
    const termino = busqueda.trim().toLowerCase()
    return lotes.filter((lote) => {
      if (filtroEstado && lote.estado !== filtroEstado) return false
      if (filtroProducto && lote.producto !== filtroProducto) return false
      if (filtroProductor && lote.productor !== filtroProductor) return false
      if (termino) {
        const prodNombre = lote.expand?.productor?.nombre?.toLowerCase() || ''
        const prodCod = lote.expand?.productor?.codigo?.toLowerCase() || ''
        const artNombre = lote.expand?.producto?.nombre?.toLowerCase() || ''
        const codLote = (lote.codigo || '').toLowerCase()
        if (
          !codLote.includes(termino) &&
          !prodNombre.includes(termino) &&
          !prodCod.includes(termino) &&
          !artNombre.includes(termino)
        ) {
          return false
        }
      }
      return true
    })
  }, [lotes, filtroEstado, filtroProducto, filtroProductor, busqueda])

  function cambiarEstadoFiltro(valor) {
    setFiltroEstado(valor)
    if (valor) {
      setSearchParams({ estado: valor })
    } else {
      setSearchParams({})
    }
  }

  async function registrarIngreso(evento) {
    evento.preventDefault()
    setProcesando(true)
    setMensajeError('')
    setMensajeExito('')
    try {
      if (formDirecto.Modo === 'directo') {
        const creado = await apiCentro.recibirDirecto({
          productor: formDirecto.productor,
          producto: formDirecto.producto,
          peso_bruto: Number(formDirecto.peso_bruto),
          peso_recipiente: Number(formDirecto.peso_recipiente),
        })
        setMensajeExito(`Lote ${creado.codigo} ingresado y pesado directamente (${creado.peso_neto} kg netos).`)
      } else {
        const anunciado = await pb.collection('lotes').create({
          productor: formDirecto.productor,
          producto: formDirecto.producto,
          cantidad_estimada: Number(formDirecto.cantidad_estimada),
          fecha_prevista: formDirecto.fecha_prevista,
        })
        setMensajeExito(`Anuncio ${anunciado.codigo} registrado en etapa anunciado.`)
      }
      setModalDirecto(false)
      setFormDirecto({
        Modo: 'directo',
        productor: '',
        producto: '',
        peso_bruto: '',
        peso_recipiente: '',
        cantidad_estimada: '',
        fecha_prevista: fechaHoyIso(),
      })
      await cargarTodo()
    } catch (err) {
      setMensajeError(extraerMensajeError(err))
    } finally {
      setProcesando(false)
    }
  }

  async function ejecutarTransicion(evento) {
    evento.preventDefault()
    if (!accionActiva) return
    setProcesando(true)
    setMensajeError('')
    setMensajeExito('')
    const { lote, tipo } = accionActiva

    try {
      if (tipo === 'recibir') {
        await pb.collection('lotes').update(lote.id, {
          estado: 'recibido',
          peso_bruto: Number(pesoBruto),
          peso_recipiente: Number(pesoRecipiente),
        })
        setMensajeExito(`Pesaje guardado para ${lote.codigo}.`)
      } else if (tipo === 'control') {
        await pb.collection('lotes').update(lote.id, { estado: 'en_control' })
        setMensajeExito(`El lote ${lote.codigo} pasó a control de calidad.`)
      } else if (tipo === 'aceptar') {
        await pb.collection('lotes').update(lote.id, {
          estado: 'aceptado',
          calidad: calidadElegida,
        })
        setMensajeExito(`Lote ${lote.codigo} aceptado en calidad ${calidadElegida}.`)
      } else if (tipo === 'rechazar') {
        await pb.collection('lotes').update(lote.id, {
          estado: 'rechazado',
          motivo_rechazo: motivoRechazo,
        })
        setMensajeExito(`Lote ${lote.codigo} rechazado con motivo registrado.`)
      } else if (tipo === 'cancelar') {
        await pb.collection('lotes').update(lote.id, { estado: 'cancelado' })
        setMensajeExito(`Anuncio ${lote.codigo} cancelado.`)
      }
      setAccionActiva(null)
      setPesoBruto('')
      setPesoRecipiente('')
      setMotivoRechazo('')
      await cargarTodo()
    } catch (err) {
      setMensajeError(extraerMensajeError(err))
    } finally {
      setProcesando(false)
    }
  }

  const netoVistaPrevia =
    Number(pesoBruto) > 0 && Number(pesoRecipiente) >= 0
      ? Math.round((Number(pesoBruto) - Number(pesoRecipiente)) * 1000) / 1000
      : null

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Lotes y Control de Recepción</h1>
          <p>Recibe anuncios enviados desde el campo, registra entregas directas y clasifica la calidad.</p>
        </div>
        <button type="button" className="boton boton-primario" onClick={() => setModalDirecto(true)}>
          Registrar lote en centro
        </button>
      </div>

      {mensajeError && <div className="alerta alerta-error">{mensajeError}</div>}
      {mensajeExito && <div className="alerta alerta-exito">{mensajeExito}</div>}

      <div className="tarjeta" style={{ marginBottom: '1.2rem' }}>
        <div className="barra-filtros" style={{ marginBottom: 0 }}>
          <div className="campo-grupo">
            <label htmlFor="buscar-lote">Buscar por código o nombre</label>
            <input
              id="buscar-lote"
              className="campo-entrada"
              type="search"
              placeholder="Ej. LOT-2026, Ramón, PRD-0001..."
              value={busqueda}
              onChange={(e) => setBusqueda(e.target.value)}
            />
          </div>

          <div className="campo-grupo">
            <label htmlFor="filtro-etapa">Etapa</label>
            <select
              id="filtro-etapa"
              className="campo-selector"
              value={filtroEstado}
              onChange={(e) => cambiarEstadoFiltro(e.target.value)}
            >
              <option value="">Todas las etapas</option>
              {LISTA_ETAPAS.map((est) => (
                <option key={est} value={est}>
                  {ETIQUETAS_ETAPA[est]}
                </option>
              ))}
            </select>
          </div>

          <div className="campo-grupo">
            <label htmlFor="filtro-producto">Producto</label>
            <select
              id="filtro-producto"
              className="campo-selector"
              value={filtroProducto}
              onChange={(e) => setFiltroProducto(e.target.value)}
            >
              <option value="">Todos los productos</option>
              {productos.map((p) => (
                <option key={p.id} value={p.id}>
                  {p.nombre}
                </option>
              ))}
            </select>
          </div>

          <div className="campo-grupo">
            <label htmlFor="filtro-productor">Productor</label>
            <select
              id="filtro-productor"
              className="campo-selector"
              value={filtroProductor}
              onChange={(e) => setFiltroProductor(e.target.value)}
            >
              <option value="">Todos los productores</option>
              {productores.map((pr) => (
                <option key={pr.id} value={pr.id}>
                  {pr.codigo} · {pr.nombre}
                </option>
              ))}
            </select>
          </div>
        </div>
      </div>

      <article className="tarjeta">
        {cargando ? (
          <p className="vacio">Consultando lotes...</p>
        ) : lotesFiltrados.length === 0 ? (
          <p className="vacio">No hay lotes que coincidan con los filtros seleccionados.</p>
        ) : (
          <div className="tabla-envoltorio">
            <table className="tabla-datos">
              <thead>
                <tr>
                  <th>Código</th>
                  <th>Productor</th>
                  <th>Producto</th>
                  <th>Etapa</th>
                  <th>Pesos / Estimado</th>
                  <th>Calidad y Valor</th>
                  <th>Acciones permitidas</th>
                </tr>
              </thead>
              <tbody>
                {lotesFiltrados.map((lote) => {
                  const prd = lote.expand?.productor
                  const prod = lote.expand?.producto
                  return (
                    <tr key={lote.id}>
                      <td>
                        <div className="codigo-dato">{lote.codigo}</div>
                        <small className="marca-subtitulo">
                          Previsto: {formatoFechaCorta(lote.fecha_prevista)}
                        </small>
                        {Array.isArray(lote.fotos) && lote.fotos.length > 0 && (
                          <div className="galeria-miniaturas">
                            {lote.fotos.map((arch) => (
                              <a
                                key={arch}
                                href={urlFotoLote(lote, arch)}
                                target="_blank"
                                rel="noreferrer"
                              >
                                <img
                                  src={urlFotoLote(lote, arch, '160x160')}
                                  alt={`Foto del lote ${lote.codigo}`}
                                />
                              </a>
                            ))}
                          </div>
                        )}
                      </td>
                      <td>
                        <strong>{prd?.nombre || '—'}</strong>
                        <div className="codigo-dato">{prd?.codigo}</div>
                      </td>
                      <td>
                        <strong>{prod?.nombre || '—'}</strong>
                        {lote.fecha_vencimiento && (
                          <div className="marca-subtitulo">
                            Vence: {formatoFechaCorta(lote.fecha_vencimiento)}
                          </div>
                        )}
                      </td>
                      <td>
                        <InsigniaEtapa estado={lote.estado} />
                      </td>
                      <td className="codigo-dato">
                        {lote.peso_neto !== null && lote.peso_neto !== undefined ? (
                          <div>
                            <div>Neto: {formatoKilos(lote.peso_neto)}</div>
                            <small className="marca-subtitulo">
                              Bruto {lote.peso_bruto} − Recip. {lote.peso_recipiente} kg
                            </small>
                            {lote.estado === 'aceptado' && (
                              <div className="marca-subtitulo">
                                En almacén: {formatoKilos(lote.existencia)}
                              </div>
                            )}
                          </div>
                        ) : (
                          <span>Est.: {formatoKilos(lote.cantidad_estimada)}</span>
                        )}
                      </td>
                      <td>
                        {lote.estado === 'aceptado' && (
                          <div>
                            <strong>
                              Calidad {lote.calidad} ({FACTORES_CALIDAD[lote.calidad]})
                            </strong>
                            <div className="codigo-dato">{formatoMoneda(lote.valor)}</div>
                            <small className="marca-subtitulo">
                              Fijado a {formatoMoneda(lote.precio_kilo)}/kg
                            </small>
                          </div>
                        )}
                        {lote.estado === 'rechazado' && (
                          <small style={{ color: 'var(--terracota)' }}>{lote.motivo_rechazo}</small>
                        )}
                        {lote.estado !== 'aceptado' && lote.estado !== 'rechazado' && <span>—</span>}
                      </td>
                      <td>
                        <div className="fila-acciones">
                          {lote.estado === 'anunciado' && (
                            <>
                              <button
                                type="button"
                                className="boton boton-primario boton-compacto"
                                onClick={() => {
                                  setPesoBruto(String(lote.cantidad_estimada || ''))
                                  setPesoRecipiente('0')
                                  setAccionActiva({ lote, tipo: 'recibir' })
                                }}
                              >
                                Recibir y pesar
                              </button>
                              <button
                                type="button"
                                className="boton boton-peligro boton-compacto"
                                onClick={() => setAccionActiva({ lote, tipo: 'cancelar' })}
                              >
                                Cancelar
                              </button>
                            </>
                          )}

                          {lote.estado === 'recibido' && (
                            <button
                              type="button"
                              className="boton boton-acento boton-compacto"
                              onClick={() => setAccionActiva({ lote, tipo: 'control' })}
                            >
                              Pasar a control
                            </button>
                          )}

                          {lote.estado === 'en_control' && (
                            <>
                              <button
                                type="button"
                                className="boton boton-primario boton-compacto"
                                onClick={() => {
                                  setCalidadElegida('A')
                                  setAccionActiva({ lote, tipo: 'aceptar' })
                                }}
                              >
                                Aceptar
                              </button>
                              <button
                                type="button"
                                className="boton boton-peligro boton-compacto"
                                onClick={() => {
                                  setMotivoRechazo('')
                                  setAccionActiva({ lote, tipo: 'rechazar' })
                                }}
                              >
                                Rechazar
                              </button>
                            </>
                          )}

                          <Link
                            to={`/historiales?lote=${lote.id}`}
                            className="boton boton-secundario boton-compacto"
                          >
                            Historial
                          </Link>
                        </div>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </article>

      {modalDirecto && (
        <div className="modal-fondo" role="dialog" aria-modal="true">
          <div className="modal-caja">
            <h2>Registrar ingreso de lote</h2>
            <p className="marca-subtitulo" style={{ marginBottom: '1rem' }}>
              El código del lote lo asigna automáticamente el servidor.
            </p>

            <form onSubmit={registrarIngreso} style={{ display: 'flex', flexDirection: 'column', gap: '0.85rem' }}>
              <div className="campo-grupo">
                <label htmlFor="modo-ingreso">Modalidad de llegada</label>
                <select
                  id="modo-ingreso"
                  className="campo-selector"
                  value={formDirecto.Modo}
                  onChange={(e) => setFormDirecto({ ...formDirecto, Modo: e.target.value })}
                >
                  <option value="directo">Llegada directa sin aviso previo (pesa y queda recibido)</option>
                  <option value="anuncio">Programar anuncio previo (queda anunciado)</option>
                </select>
              </div>

              <div className="campo-grupo">
                <label htmlFor="ingreso-productor">Productor</label>
                <select
                  id="ingreso-productor"
                  className="campo-selector"
                  required
                  value={formDirecto.productor}
                  onChange={(e) => setFormDirecto({ ...formDirecto, productor: e.target.value })}
                >
                  <option value="">Selecciona un productor...</option>
                  {productores.map((p) => (
                    <option key={p.id} value={p.id}>
                      {p.codigo} · {p.nombre}
                    </option>
                  ))}
                </select>
              </div>

              <div className="campo-grupo">
                <label htmlFor="ingreso-producto">Producto</label>
                <select
                  id="ingreso-producto"
                  className="campo-selector"
                  required
                  value={formDirecto.producto}
                  onChange={(e) => setFormDirecto({ ...formDirecto, producto: e.target.value })}
                >
                  <option value="">Selecciona un producto...</option>
                  {productos.map((p) => (
                    <option key={p.id} value={p.id}>
                      {p.nombre} ({formatoMoneda(p.precio_kilo)}/kg · {p.dias_vida_util} días)
                    </option>
                  ))}
                </select>
              </div>

              {formDirecto.Modo === 'directo' ? (
                <div className="rejilla-dos-iguales">
                  <div className="campo-grupo">
                    <label htmlFor="ingreso-bruto">Peso bruto (kg)</label>
                    <input
                      id="ingreso-bruto"
                      className="campo-entrada"
                      type="number"
                      step="0.01"
                      min="0.01"
                      required
                      value={formDirecto.peso_bruto}
                      onChange={(e) => setFormDirecto({ ...formDirecto, peso_bruto: e.target.value })}
                    />
                  </div>
                  <div className="campo-grupo">
                    <label htmlFor="ingreso-recipiente">Peso recipiente / tara (kg)</label>
                    <input
                      id="ingreso-recipiente"
                      className="campo-entrada"
                      type="number"
                      step="0.01"
                      min="0"
                      required
                      value={formDirecto.peso_recipiente}
                      onChange={(e) => setFormDirecto({ ...formDirecto, peso_recipiente: e.target.value })}
                    />
                  </div>
                </div>
              ) : (
                <div className="rejilla-dos-iguales">
                  <div className="campo-grupo">
                    <label htmlFor="ingreso-estimada">Cantidad estimada (kg)</label>
                    <input
                      id="ingreso-estimada"
                      className="campo-entrada"
                      type="number"
                      step="0.1"
                      min="0.1"
                      required
                      value={formDirecto.cantidad_estimada}
                      onChange={(e) => setFormDirecto({ ...formDirecto, cantidad_estimada: e.target.value })}
                    />
                  </div>
                  <div className="campo-grupo">
                    <label htmlFor="ingreso-fecha">Fecha prevista</label>
                    <input
                      id="ingreso-fecha"
                      className="campo-entrada"
                      type="date"
                      min={fechaHoyIso()}
                      required
                      value={formDirecto.fecha_prevista}
                      onChange={(e) => setFormDirecto({ ...formDirecto, fecha_prevista: e.target.value })}
                    />
                  </div>
                </div>
              )}

              <div className="fila-acciones" style={{ justifyContent: 'flex-end', marginTop: '0.5rem' }}>
                <button
                  type="button"
                  className="boton boton-secundario"
                  onClick={() => setModalDirecto(false)}
                >
                  Cerrar
                </button>
                <button type="submit" className="boton boton-primario" disabled={procesando}>
                  {procesando ? 'Guardando...' : 'Guardar lote'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {accionActiva && (
        <div className="modal-fondo" role="dialog" aria-modal="true">
          <div className="modal-caja">
            <h2>
              {accionActiva.tipo === 'recibir' && `Recibir lote ${accionActiva.lote.codigo}`}
              {accionActiva.tipo === 'control' && `Pasar ${accionActiva.lote.codigo} a control`}
              {accionActiva.tipo === 'aceptar' && `Aceptar lote ${accionActiva.lote.codigo}`}
              {accionActiva.tipo === 'rechazar' && `Rechazar lote ${accionActiva.lote.codigo}`}
              {accionActiva.tipo === 'cancelar' && `Cancelar anuncio ${accionActiva.lote.codigo}`}
            </h2>

            <form
              onSubmit={ejecutarTransicion}
              style={{ display: 'flex', flexDirection: 'column', gap: '0.9rem', marginTop: '0.9rem' }}
            >
              {accionActiva.tipo === 'recibir' && (
                <>
                  <p className="marca-subtitulo">
                    El peso bruto y el peso del recipiente quedarán congelados al registrar la recepción.
                  </p>
                  <div className="campo-grupo">
                    <label htmlFor="modal-peso-bruto">Peso bruto total en báscula (kg)</label>
                    <input
                      id="modal-peso-bruto"
                      className="campo-entrada"
                      type="number"
                      step="0.01"
                      min="0.01"
                      required
                      value={pesoBruto}
                      onChange={(e) => setPesoBruto(e.target.value)}
                    />
                  </div>
                  <div className="campo-grupo">
                    <label htmlFor="modal-peso-recipiente">Peso de cajas, sacos o jabas (kg)</label>
                    <input
                      id="modal-peso-recipiente"
                      className="campo-entrada"
                      type="number"
                      step="0.01"
                      min="0"
                      required
                      value={pesoRecipiente}
                      onChange={(e) => setPesoRecipiente(e.target.value)}
                    />
                  </div>
                  {netoVistaPrevia !== null && (
                    <div className="alerta alerta-aviso" style={{ marginBottom: 0 }}>
                      <span>Peso neto resultante:</span>
                      <strong className="codigo-dato">{formatoKilos(netoVistaPrevia)}</strong>
                    </div>
                  )}
                </>
              )}

              {accionActiva.tipo === 'control' && (
                <p>
                  ¿Confirmas trasladar este lote de{' '}
                  <strong>{accionActiva.lote.expand?.producto?.nombre}</strong> ({formatoKilos(accionActiva.lote.peso_neto)})
                  a la mesa de inspección de calidad?
                </p>
              )}

              {accionActiva.tipo === 'aceptar' && (
                <>
                  <p className="marca-subtitulo">
                    Se copiará y congelará el precio vigente del producto (
                    {formatoMoneda(accionActiva.lote.expand?.producto?.precio_kilo)}/kg).
                  </p>
                  <div className="campo-grupo">
                    <label htmlFor="modal-calidad">Calidad asignada</label>
                    <select
                      id="modal-calidad"
                      className="campo-selector"
                      value={calidadElegida}
                      onChange={(e) => setCalidadElegida(e.target.value)}
                    >
                      <option value="A">Calidad A — paga el 100 % del precio</option>
                      <option value="B">Calidad B — paga el 70 % del precio</option>
                      <option value="C">Calidad C — paga el 40 % del precio</option>
                    </select>
                  </div>
                </>
              )}

              {accionActiva.tipo === 'rechazar' && (
                <div className="campo-grupo">
                  <label htmlFor="modal-motivo">Motivo del rechazo (obligatorio)</label>
                  <textarea
                    id="modal-motivo"
                    className="campo-area"
                    rows={3}
                    required
                    minLength={3}
                    placeholder="Describe la causa técnica por la que no supera el control..."
                    value={motivoRechazo}
                    onChange={(e) => setMotivoRechazo(e.target.value)}
                  />
                </div>
              )}

              {accionActiva.tipo === 'cancelar' && (
                <p>
                  El anuncio quedará en estado final <strong>cancelado</strong> y no podrá reactivarse. ¿Deseas
                  continuar?
                </p>
              )}

              <div className="fila-acciones" style={{ justifyContent: 'flex-end' }}>
                <button
                  type="button"
                  className="boton boton-secundario"
                  onClick={() => setAccionActiva(null)}
                >
                  Volver
                </button>
                <button type="submit" className="boton boton-primario" disabled={procesando}>
                  {procesando ? 'Procesando...' : 'Confirmar cambio'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </section>
  )
}

export default PaginaLotes
