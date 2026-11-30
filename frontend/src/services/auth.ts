import { apiRequest, getToken, setToken } from './api'

const KEY = 'compix_session'

export interface AuthUser {
  idUsuario: number
  nombreCompleto: string
  correo: string
  rol: 'Admin' | 'Soporte'
}

export interface Session {
  user: AuthUser
  name: string
  role: AuthUser['rol']
  initials: string
  mustChangePassword: boolean
}

interface LoginResponse {
  token: string
  expiraEnUtc: string
  usuario: {
    idUsuario: number
    nombreCompleto: string
    correo: string
    rol: string
  }
  debeCambiarContrasena: boolean
}

function initials(name: string) {
  return name.split(/\s+/).map((part) => part[0]).slice(0, 2).join('').toUpperCase()
}

function saveSession(session: Session) {
  try {
    localStorage.setItem(KEY, JSON.stringify(session))
  } catch {
    // Keep the session usable for the current page lifetime.
  }
}

export async function login(email: string, password: string): Promise<Session> {
  const response = await apiRequest<LoginResponse>('/api/auth/login', {
    method: 'POST',
    body: JSON.stringify({ correo: email, contrasena: password }),
  })
  if (!response) throw new Error('La API no devolvió una sesión.')

  if (response.usuario.rol !== 'Admin' && response.usuario.rol !== 'Soporte') {
    logout()
    throw new Error('La cuenta tiene un rol no reconocido. Contacta al administrador.')
  }
  if (!response.token || typeof response.debeCambiarContrasena !== 'boolean') {
    throw new Error('La respuesta de autenticación no contiene los datos requeridos.')
  }

  const user: AuthUser = {
    idUsuario: response.usuario.idUsuario,
    nombreCompleto: response.usuario.nombreCompleto,
    correo: response.usuario.correo,
    rol: response.usuario.rol,
  }
  const session: Session = {
    user,
    name: user.nombreCompleto,
    role: user.rol,
    initials: initials(user.nombreCompleto),
    mustChangePassword: response.debeCambiarContrasena,
  }
  setToken(response.token)
  saveSession(session)
  return session
}

export async function changePassword(currentPassword: string, newPassword: string): Promise<Session> {
  const response = await apiRequest<string | { token?: string }>('/api/auth/cambiar-contrasena', {
    method: 'POST',
    body: JSON.stringify({
      contrasenaActual: currentPassword,
      nuevaContrasena: newPassword,
    }),
  })
  const token = typeof response === 'string' ? response : response?.token
  if (!token) throw new Error('La API no devolvió un token nuevo.')

  const currentSession = getSession()
  if (!currentSession) throw new Error('No se encontró una sesión activa.')
  const session = { ...currentSession, mustChangePassword: false }
  setToken(token)
  saveSession(session)
  return session
}

export function logout() {
  setToken(null)
  try {
    localStorage.removeItem(KEY)
  } catch {
    // The session is also invalidated by removing the token.
  }
}

export function getSession(): Session | null {
  try {
    const raw = localStorage.getItem(KEY)
    if (!raw || !getToken()) return null

    const stored = JSON.parse(raw) as Partial<Session>
    const user = stored.user
    if (
      !user
      || typeof user.idUsuario !== 'number'
      || typeof user.nombreCompleto !== 'string'
      || typeof user.correo !== 'string'
      || (user.rol !== 'Admin' && user.rol !== 'Soporte')
      || typeof stored.mustChangePassword !== 'boolean'
    ) return null

    return {
      user: user as AuthUser,
      name: user.nombreCompleto,
      role: user.rol,
      initials: initials(user.nombreCompleto),
      mustChangePassword: stored.mustChangePassword,
    }
  } catch {
    return null
  }
}

export function isAdminSession(): boolean {
  return getSession()?.role === 'Admin'
}

export function internalDestination(value: unknown): string | null {
  if (typeof value !== 'string' || !value.startsWith('/') || value.startsWith('//')) return null
  try {
    const url = new URL(value, window.location.origin)
    return url.origin === window.location.origin
      ? `${url.pathname}${url.search}${url.hash}`
      : null
  } catch {
    return null
  }
}
