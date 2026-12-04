import { useCallback, useEffect, useState } from 'react'
import { Link } from 'react-router'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { apiCentro, extraerMensajeError, pb } from '../servicios/servidor'
import { formatoFechaHora, formatoMoneda } from '../utilidades/formato'

function PaginaCuentas() {
  const [productores, setProductores] = useState([])
  const [pagos, setPagos] = useState([])
  const [productorSeleccionado, setProductorSeleccionado] = useState('')
  const [monto, setMonto] = useState('')
  const [referencia, setReferencia] = useState('')
  const [enviando, setEnviando] = useState(false)
  const [error, setError] = useState('')
  const [exito, setExito] = useState('')

  const cargar = useCallback(async () => {
    try {
      const [listaProductores, listaPagos] = await Promise.all([
        pb.collection('productores').getFullList({ sort: 'codigo' }),
        pb.collection('pagos').getFullList({ sort: '-fecha', expand: 'productor' }),
      ])
      setProductores(listaProductores)
      setPagos(listaPagos)
    } catch (err) {
      setError(extraerMensajeError(err))
    }
  }, [])

  useEffect(() => {
    cargar()
  }, [cargar])

  useSincronizacionViva(cargar)

  const actual = productores.find((p) => p.id === productorSeleccionado) || null

  async function registrarPago(evento) {
    evento.preventDefault()
    setEnviando(true)
    setError('')
    setExito('')
    try {
      const res = await apiCentro.pagar({
        productor: productorSeleccionado,
        monto: Number(monto),
        referencia,
      })
      setExito(
        `Pago de ${formatoMoneda(res.monto)} registrado. Saldo restante: ${formatoMoneda(res.saldo_pendiente)}.`
      )
      setMonto('')
      setReferencia('')
      await cargar()
    } catch (err) {
      setError(err.message || extraerMensajeError(err))
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Cuentas de Productores y Pagos</h1>
          <p>Liquidaciones calculadas sobre lotes aceptados sin riesgo de pagos duplicados ni excesos.</p>
        </div>
      </div>

      {error && <div className="alerta alerta-error">{error}</div>}
      {exito && <div className="alerta alerta-exito">{exito}</div>}

      <div className="rejilla-dos" style={{ marginBottom: '1.2rem' }}>
        <article className="tarjeta">
          <h2>Estado de cuenta por productor</h2>
          <div className="tabla-envoltorio" style={{ marginTop: '0.85rem' }}>
            <table className="tabla-datos">
              <thead>
                <tr>
                  <th>Código</th>
                  <th>Productor</th>
                  <th>Acreditado</th>
                  <th>Pagado</th>
                  <th>Saldo pendiente</th>
                  <th>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {productores.map((prd) => (
                  <tr key={prd.id}>
                    <td className="codigo-dato">{prd.codigo}</td>
                    <td>
                      <strong>{prd.nombre}</strong>
                      <div className="marca-subtitulo">Tel. {prd.telefono}</div>
                    </td>
                    <td className="codigo-dato">{formatoMoneda(prd.total_acreditado)}</td>
                    <td className="codigo-dato">{formatoMoneda(prd.total_pagado)}</td>
                    <td className="codigo-dato">
                      <strong
                        style={{
                          color: Number(prd.saldo_pendiente) > 0 ? 'var(--acento)' : 'var(--exito)',
                        }}
                      >
                        {formatoMoneda(prd.saldo_pendiente)}
                      </strong>
                    </td>
                    <td>
                      <div className="fila-acciones">
                        {Number(prd.saldo_pendiente) > 0 && (
                          <button
                            type="button"
                            className="boton boton-primario boton-compacto"
                            onClick={() => {
                              setProductorSeleccionado(prd.id)
                              setMonto(String(prd.saldo_pendiente))
                            }}
                          >
                            Liquidar
                          </button>
                        )}
                        <Link
                          to={`/historiales?productor=${prd.id}`}
                          className="boton boton-secundario boton-compacto"
                        >
                          Ver ficha
                        </Link>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </article>

        <article className="tarjeta">
          <h2>Registrar pago</h2>
          <p className="marca-subtitulo" style={{ marginBottom: '1rem' }}>
            Los pagos son definitivos: no admiten edición ni eliminación posterior.
          </p>

          <form onSubmit={registrarPago} style={{ display: 'flex', flexDirection: 'column', gap: '0.9rem' }}>
            <div className="campo-grupo">
              <label htmlFor="pago-productor">Productor</label>
              <select
                id="pago-productor"
                className="campo-selector"
                required
                value={productorSeleccionado}
                onChange={(e) => setProductorSeleccionado(e.target.value)}
              >
                <option value="">Selecciona un productor...</option>
                {productores.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.codigo} · {p.nombre} (debe {formatoMoneda(p.saldo_pendiente)})
                  </option>
                ))}
              </select>
            </div>

            {actual && (
              <div className="alerta alerta-aviso" style={{ marginBottom: 0 }}>
                <span>Máximo abonable a {actual.nombre}:</span>
                <strong className="codigo-dato">{formatoMoneda(actual.saldo_pendiente)}</strong>
              </div>
            )}

            <div className="campo-grupo">
              <label htmlFor="pago-monto">Monto a pagar</label>
              <input
                id="pago-monto"
                className="campo-entrada"
                type="number"
                step="0.01"
                min="0.01"
                required
                value={monto}
                onChange={(e) => setMonto(e.target.value)}
              />
            </div>

            <div className="campo-grupo">
              <label htmlFor="pago-referencia">Concepto o comprobante</label>
              <input
                id="pago-referencia"
                className="campo-entrada"
                type="text"
                maxLength={80}
                placeholder="Ej. Liquidación quincenal en efectivo"
                value={referencia}
                onChange={(e) => setReferencia(e.target.value)}
              />
            </div>

            <button type="submit" className="boton boton-primario" disabled={enviando}>
              {enviando ? 'Guardando pago...' : 'Registrar pago'}
            </button>
          </form>
        </article>
      </div>

      <article className="tarjeta">
        <h2>Historial general de pagos emitidos</h2>
        <div className="tabla-envoltorio" style={{ marginTop: '0.85rem' }}>
          <table className="tabla-datos">
            <thead>
              <tr>
                <th>Fecha</th>
                <th>Productor</th>
                <th>Concepto</th>
                <th>Monto</th>
              </tr>
            </thead>
            <tbody>
              {pagos.map((pago) => (
                <tr key={pago.id}>
                  <td>{formatoFechaHora(pago.fecha)}</td>
                  <td>
                    <strong>{pago.expand?.productor?.nombre}</strong>{' '}
                    <span className="codigo-dato">({pago.expand?.productor?.codigo})</span>
                  </td>
                  <td>{pago.referencia || '—'}</td>
                  <td className="codigo-dato">{formatoMoneda(pago.monto)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </article>
    </section>
  )
}

export default PaginaCuentas
