import { useEffect, useState } from 'react'
import { Icon } from '../components/Icon'
import { apiRequest } from '../services/api'
import { getSession, type AuthUser } from '../services/auth'

export default function Perfil() {
  const session = getSession()
  const [profile, setProfile] = useState<AuthUser | null>(null)
  const [error, setError] = useState('')

  useEffect(() => {
    let cancelled = false
    apiRequest<AuthUser>('/api/auth/perfil')
      .then((user) => {
        if (!cancelled && user) setProfile(user)
      })
      .catch((loadError: unknown) => {
        if (!cancelled) setError(loadError instanceof Error ? loadError.message : 'No fue posible cargar el perfil.')
      })
    return () => { cancelled = true }
  }, [])

  return (
    <section className="panel profile-panel">
      <div className="section-title"><span><Icon name="user" /></span><div><h2>Datos de la cuenta</h2><p>Información asociada a tu sesión</p></div></div>
      {error && <div className="login-error" role="alert">{error}</div>}
      <div className="profile-details">
        <div><small>Nombre</small><strong>{profile?.nombreCompleto ?? session?.name}</strong></div>
        <div><small>Correo electrónico</small><strong>{profile?.correo ?? session?.user.correo}</strong></div>
        <div><small>Rol</small><strong>{profile?.rol ?? session?.role}</strong></div>
        <div><small>Identificador de usuario</small><strong>{profile?.idUsuario ?? session?.user.idUsuario}</strong></div>
      </div>
    </section>
  )
}
