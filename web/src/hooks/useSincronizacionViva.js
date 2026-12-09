import { useEffect, useRef } from 'react'
import {
  suscribirLotes,
  desuscribirLotes,
} from '../servicios/pocketbase-realtime.js'

export function useSincronizacionViva(recargar, intervaloMs = 30000) {
  const fnRef = useRef(recargar)

  useEffect(() => {
    fnRef.current = recargar
  }, [recargar])

  useEffect(() => {
    const alEnfocar = () => {
      if (document.visibilityState === 'visible') {
        fnRef.current()
      }
    }

    const idIntervalo = setInterval(() => {
      if (document.visibilityState === 'visible') {
        fnRef.current()
      }
    }, intervaloMs)

    window.addEventListener('focus', alEnfocar)
    document.addEventListener('visibilitychange', alEnfocar)

    return () => {
      clearInterval(idIntervalo)
      window.removeEventListener('focus', alEnfocar)
      document.removeEventListener('visibilitychange', alEnfocar)
    }
  }, [intervaloMs])

  useEffect(() => {
    suscribirLotes(() => {
      fnRef.current()
    })

    return () => {
      desuscribirLotes()
    }
  }, [])
}
