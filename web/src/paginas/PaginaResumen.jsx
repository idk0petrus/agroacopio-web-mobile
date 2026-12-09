import IconoProducto from '../componentes/IconoProducto'
import { useCallback, useEffect, useState } from 'react'
import { Link } from 'react-router'
import InsigniaEtapa from '../componentes/InsigniaEtapa'
import { useSincronizacionViva } from '../hooks/useSincronizacionViva'
import { apiCentro, extraerMensajeError } from '../servicios/servidor'
import { LISTA_ETAPAS, formatoFechaCorta, formatoKilos, formatoMoneda } from '../utilidades/formato'

function PaginaResumen() {
  const [datos, setDatos] = useState(null)
  const [cargando, setCargando] = useState(true)
  const [error, setError] = useState('')

  const cargar = useCallback(async () => {
    try {
      const respuesta = await apiCentro.resumen()
      setDatos(respuesta)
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

  if (cargando && !datos) {
    return <p className="vacio">Cargando resumen operativo del centro...</p>
  }

  if (error && !datos) {
    return (
      <div className="alerta alerta-error">
        <span>{error}</span>
        <button type="button" className="boton boton-secundario boton-compacto" onClick={cargar}>
          Reintentar
        </button>
      </div>
    )
  }

  const totalLotes = LISTA_ETAPAS.reduce((acc, est) => acc + Number(datos?.lotes_por_etapa?.[est] || 0), 0)
  const maximoKilos = Math.max(1, ...(datos?.kilos_por_producto || []).map((p) => Number(p.existencia || 0)))

  return (
    <section>
      <div className="encabezado-vista">
        <div>
          <h1>Visión de Conjunto</h1>
          <p>Estado actual del almacén, flujo de recepción, vencimientos próximos y cuentas por pagar.</p>
        </div>
        <div className="fila-acciones">
          <Link to="/lotes" className="boton boton-primario">
            Recibir o revisar lotes
          </Link>
          <Link to="/despachos" className="boton boton-secundario">
            Registrar despacho
          </Link>
        </div>
      </div>

      {datos.lotes_vencidos.length > 0 && (
        <div className="alerta alerta-error">
          <div>
            <strong>Lotes vencidos bloqueados para despacho: </strong>
            {datos.lotes_vencidos.map((l) => `${l.codigo} (${l.producto_nombre}, ${l.existencia} kg)`).join(' · ')}
          </div>
          <Link to="/inventario" className="boton boton-peligro boton-compacto">
            Ver inventario
          </Link>
        </div>
      )}

      {datos.lotes_por_vencer.length > 0 && (
        <div className="alerta alerta-aviso">
          <div>
            <strong>Prioridad de salida (vencen en 2 días o menos): </strong>
            {datos.lotes_por_vencer
              .map((l) => `${l.codigo} · ${l.producto_nombre} (${formatoFechaCorta(l.fecha_vencimiento)})`)
              .join(' · ')}
          </div>
          <Link to="/despachos" className="boton boton-acento boton-compacto">
            Despachar primero
          </Link>
        </div>
      )}

      <div className="rejilla-metricas">
        <article className="tarjeta tarjeta-interactiva">
          <p className="metrica-etiqueta">Existencia en almacén</p>
          <p className="metrica-valor">{formatoKilos(datos.total_kilos_almacen)}</p>
          <p className="metrica-nota">Suma viva de lotes aceptados disponibles</p>
        </article>

        <article className="tarjeta tarjeta-interactiva">
          <p className="metrica-etiqueta">Deuda total a productores</p>
          <p className="metrica-valor">{formatoMoneda(datos.deuda_total_productores)}</p>
          <p className="metrica-nota">Acreditado menos pagos efectuados</p>
        </article>

        <article className="tarjeta tarjeta-interactiva">
          <p className="metrica-etiqueta">Lotes por vencer</p>
          <p className="metrica-valor">{datos.lotes_por_vencer.length}</p>
          <p className="metrica-nota">Dentro de las próximas 48 horas</p>
        </article>

        <article className="tarjeta tarjeta-interactiva">
          <p className="metrica-etiqueta">Lotes registrados</p>
          <p className="metrica-valor">{totalLotes}</p>
          <p className="metrica-nota">Trazabilidad histórica completa</p>
        </article>
      </div>

      <div className="rejilla-dos">
        <article className="tarjeta">
          <h2>Kilos disponibles por producto</h2>
          <p className="marca-subtitulo">Calculado en tiempo real a partir de lotes aceptados y sus despachos</p>

          <div style={{ marginTop: '1rem', display: 'flex', flexDirection: 'column', gap: '0.95rem' }}>
            {datos.kilos_por_producto.map((prod) => {
              const porcentaje = Math.round((Number(prod.existencia || 0) / maximoKilos) * 100)
              return (
                <div key={prod.id}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', gap: '0.5rem' }}>
                    <strong className="titulo-producto"><IconoProducto nombre={prod.nombre} /> {prod.nombre}</strong>
                    <span className="codigo-dato">
                      {formatoKilos(prod.existencia)} · {formatoMoneda(prod.precio_kilo)}/kg · {prod.dias_vida_util} d
                    </span>
                  </div>
                  <div className="barra-progreso">
                    <div className="barra-relleno" style={{ width: `${porcentaje}%` }} />
                  </div>
                </div>
              )
            })}
          </div>
        </article>

        <article className="tarjeta">
          <h2>Lotes por etapa</h2>
          <p className="marca-subtitulo">Distribución actual del flujo en el centro</p>

          <div className="tabla-envoltorio" style={{ marginTop: '0.85rem' }}>
            <table className="tabla-datos">
              <thead>
                <tr>
                  <th>Etapa</th>
                  <th>Cantidad</th>
                  <th>Acción</th>
                </tr>
              </thead>
              <tbody>
                {LISTA_ETAPAS.map((etapa) => (
                  <tr key={etapa}>
                    <td>
                      <InsigniaEtapa estado={etapa} />
                    </td>
                    <td className="codigo-dato">{datos.lotes_por_etapa[etapa] || 0}</td>
                    <td>
                      <Link to={`/lotes?estado=${etapa}`} className="boton boton-secundario boton-compacto">
                        Filtrar
                      </Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </article>
      </div>
    </section>
  )
}

export default PaginaResumen
