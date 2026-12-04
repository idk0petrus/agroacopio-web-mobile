import { Navigate, Route, Routes } from 'react-router'
import LayoutCentro from './componentes/LayoutCentro'
import PaginaCatalogos from './paginas/PaginaCatalogos'
import PaginaCuentas from './paginas/PaginaCuentas'
import PaginaDespachos from './paginas/PaginaDespachos'
import PaginaHistoriales from './paginas/PaginaHistoriales'
import PaginaInventario from './paginas/PaginaInventario'
import PaginaLotes from './paginas/PaginaLotes'
import PaginaResumen from './paginas/PaginaResumen'

function App() {
  return (
    <Routes>
      <Route path="/" element={<LayoutCentro />}>
        <Route index element={<PaginaResumen />} />
        <Route path="lotes" element={<PaginaLotes />} />
        <Route path="inventario" element={<PaginaInventario />} />
        <Route path="despachos" element={<PaginaDespachos />} />
        <Route path="cuentas" element={<PaginaCuentas />} />
        <Route path="historiales" element={<PaginaHistoriales />} />
        <Route path="catalogos" element={<PaginaCatalogos />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  )
}

export default App
