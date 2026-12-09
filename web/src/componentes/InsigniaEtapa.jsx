import { ETIQUETAS_ETAPA } from '../utilidades/formato'

function InsigniaEtapa({ estado }) {
  const etiqueta = ETIQUETAS_ETAPA[estado] || estado
  return <span className={`insignia ${estado}`}>{etiqueta}</span>
}

export default InsigniaEtapa
