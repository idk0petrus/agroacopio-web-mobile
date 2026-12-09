const rutas = {
  resumen: <><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></>,
  lotes: <><path d="M3 8 12 3l9 5v10l-9 4-9-4z"/><path d="m3 8 9 5 9-5M12 13v9"/></>,
  inventario: <><path d="M3 21V8l9-5 9 5v13M7 21v-8h10v8M3 21h18"/><path d="M10 16h4"/></>,
  despachos: <><path d="M2 6h12v11H2zM14 10h4l4 4v3h-8z"/><circle cx="6" cy="18" r="2"/><circle cx="18" cy="18" r="2"/></>,
  cuentas: <><rect x="3" y="5" width="18" height="15" rx="2"/><path d="M3 9h18m-6 6h3"/></>,
  historial: <><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></>,
  catalogos: <><path d="M4 4h13a3 3 0 0 1 3 3v13H7a3 3 0 0 1-3-3z"/><path d="M7 4v16m4-11h6m-6 4h6"/></>,
  anunciado: <><path d="m3 10 13-5v14L3 14zM3 10v4m3 1 1 4h3l-1-5m10-6c1 1 1 7 0 8"/></>,
  recibido: <><path d="M3 8 12 3l9 5v10l-9 4-9-4zM3 8l9 5 9-5"/></>,
  en_control: <><rect x="5" y="4" width="14" height="17" rx="2"/><path d="M9 4V2h6v2M8 13l3 3 5-6"/></>,
  aceptado: <><circle cx="12" cy="12" r="9"/><path d="m8 12 3 3 5-6"/></>,
  rechazado: <><circle cx="12" cy="12" r="9"/><path d="m9 9 6 6m0-6-6 6"/></>,
  cancelado: <><circle cx="12" cy="12" r="9"/><path d="m6 18 12-12"/></>,
  cultivo: <><path d="M12 21V11M12 14C7 14 4 11 4 7c4 0 8 2 8 7ZM12 11c0-4 3-7 8-7 0 5-3 8-8 8"/></>,
}
export default function Icono({ tipo, className = '' }) {
  return <svg className={`icono ${className}`} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{rutas[tipo] || rutas.cultivo}</svg>
}
