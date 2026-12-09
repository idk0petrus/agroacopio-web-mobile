export default function IconoProducto({ nombre = '' }) {
  const n = nombre.toLocaleLowerCase('es')
  const producto = n.includes('tomate') ? 'tomate'
    : (n.includes('plátano') || n.includes('platano') || n.includes('banana')) ? 'platano'
    : n.includes('yuca') ? 'yuca'
    : n.includes('mango') ? 'mango'
    : n.includes('calabaza') ? 'calabaza'
    : (n.includes('maíz') || n.includes('maiz')) ? 'maiz' : null
  return producto
    ? <img className="icono-producto" src={`${import.meta.env.BASE_URL}productos/${producto}.svg`} alt="" />
    : <span className="icono-producto icono-producto-desconocido" aria-hidden="true">🌱</span>
}
