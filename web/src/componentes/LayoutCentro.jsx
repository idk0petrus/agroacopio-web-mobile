import { useEffect, useState } from 'react'
import { NavLink, Outlet } from 'react-router'
import { apiCentro, actualizarUrlServidor, obtenerUrlServidor } from '../servicios/servidor'

function LayoutCentro() {
  const [enLinea, setEnLinea] = useState(true)
  const [editandoUrl, setEditandoUrl] = useState(false)
  const [urlCampo, setUrlCampo] = useState(obtenerUrlServidor())

  useEffect(() => {
    let activo = true
    async function comprobar() {
      try {
        await apiCentro.salud()
        if (activo) setEnLinea(true)
      } catch (_) {
        if (activo) setEnLinea(false)
      }
    }
    comprobar()
    const id = setInterval(comprobar, 8000)
    return () => {
      activo = false
      clearInterval(id)
    }
  }, [])

  function guardarUrl(evento) {
    evento.preventDefault()
    actualizarUrlServidor(urlCampo)
    setEditandoUrl(false)
    window.location.reload()
  }

  const claseEnlace = ({ isActive }) => (isActive ? 'enlace-menu activo' : 'enlace-menu')

  return (
    <div className="estructura-sitio">
      <header className="cabecera-principal">
        <div className="cabecera-interior">
          <div className="marca-fila">
            <div className="marca-identidad">
              <div className="marca-emblema" aria-hidden="true">
                AA
              </div>
              <div>
                <h2>AgroAcopio</h2>
                <p className="marca-subtitulo">Centro Cooperativo de Acopio y Distribución</p>
              </div>
            </div>

            <div className="fila-acciones">
              <div className="estado-servidor">
                <span className={enLinea ? 'punto-pulso' : 'punto-pulso desconectado'} />
                <span>{enLinea ? 'Servidor conectado' : 'Servidor sin respuesta'}</span>
              </div>
              <button
                type="button"
                className="boton boton-secundario boton-compacto"
                onClick={() => setEditandoUrl(!editandoUrl)}
              >
                {obtenerUrlServidor()}
              </button>
            </div>
          </div>

          {editandoUrl && (
            <form onSubmit={guardarUrl} className="barra-filtros">
              <div className="campo-grupo">
                <label htmlFor="campo-servidor-url">Dirección del servidor PocketBase</label>
                <input
                  id="campo-servidor-url"
                  className="campo-entrada"
                  type="url"
                  required
                  value={urlCampo}
                  onChange={(e) => setUrlCampo(e.target.value)}
                />
              </div>
              <button type="submit" className="boton boton-primario">
                Aplicar dirección
              </button>
            </form>
          )}

          <nav className="navegacion-principal" aria-label="Menú principal del centro">
            <NavLink to="/" end className={claseEnlace}>
              Resumen
            </NavLink>
            <NavLink to="/lotes" className={claseEnlace}>
              Lotes y Recepción
            </NavLink>
            <NavLink to="/inventario" className={claseEnlace}>
              Inventario
            </NavLink>
            <NavLink to="/despachos" className={claseEnlace}>
              Despachos
            </NavLink>
            <NavLink to="/cuentas" className={claseEnlace}>
              Cuentas y Pagos
            </NavLink>
            <NavLink to="/historiales" className={claseEnlace}>
              Historiales
            </NavLink>
            <NavLink to="/catalogos" className={claseEnlace}>
              Catálogos
            </NavLink>
          </nav>
        </div>
      </header>

      <main className="contenido-principal">
        <Outlet />
      </main>

      <footer className="pie-sitio">
        <div className="pie-interior">
          <span>AgroAcopio · Gestión de cosechas perecederas con regla primero vence, primero sale</span>
          <span>Panel del personal del centro</span>
        </div>
      </footer>
    </div>
  )
}

export default LayoutCentro
