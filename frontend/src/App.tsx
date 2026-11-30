import { useEffect } from 'react'
import { Navigate, Route, Routes, useLocation, useNavigate } from 'react-router-dom'
import { EquipmentProvider } from './context/EquipmentContext'
import { Layout } from './components/Layout'
import { getSession, internalDestination } from './services/auth'
import Login from './pages/Login'
import ChangePassword from './pages/ChangePassword'
import Dashboard from './pages/Dashboard'
import Inventario from './pages/Inventario'
import RegistrarEquipo from './pages/RegistrarEquipo'
import DetalleEquipo from './pages/DetalleEquipo'
import Asignaciones from './pages/Asignaciones'
import Historial from './pages/Historial'
import Configuracion from './pages/Configuracion'
import Directorio from './pages/Directorio'
import Perfil from './pages/Perfil'

function currentDestination(location: ReturnType<typeof useLocation>) {
  return `${location.pathname}${location.search}${location.hash}`
}

function Protected({ children }: { children: React.ReactElement }) {
  const location = useLocation()
  const session = getSession()
  if (!session) return <Navigate to="/login" replace state={{ from: currentDestination(location) }} />
  if (session.mustChangePassword) {
    return <Navigate to="/cambiar-contrasena" replace state={{ from: currentDestination(location) }} />
  }
  return children
}

function PasswordChangeGate() {
  const location = useLocation()
  const session = getSession()
  if (!session) return <Navigate to="/login" replace state={{ from: internalDestination(location.state?.from) }} />
  if (!session.mustChangePassword) {
    return <Navigate to={internalDestination(location.state?.from) ?? '/'} replace />
  }
  return <ChangePassword />
}

function AdminOnly({ children }: { children: React.ReactElement }) {
  return getSession()?.role === 'Admin' ? children : <Navigate to="/no-autorizado" replace />
}

function AuthenticatedLayout() {
  return <EquipmentProvider><Layout /></EquipmentProvider>
}

function SessionExpiryHandler() {
  const navigate = useNavigate()
  useEffect(() => {
    const handleExpired = (event: Event) => {
      const detail = (event as CustomEvent<{ redirectTo?: unknown }>).detail
      navigate('/login', {
        replace: true,
        state: {
          from: internalDestination(detail?.redirectTo) ?? '/',
          sessionExpired: true,
        },
      })
    }
    window.addEventListener('compix:session-expired', handleExpired)
    return () => window.removeEventListener('compix:session-expired', handleExpired)
  }, [navigate])
  return null
}

function Forbidden() {
  return (
    <section className="panel form-panel">
      <div className="section-title"><span>403</span><div><h2>Acceso no permitido</h2><p>No tienes permiso para acceder a esta sección.</p></div></div>
    </section>
  )
}

function DocumentationInfo() {
  return (
    <div className="login-page">
      <section className="login-card documentation-card">
        <div className="login-brand">
          <div className="brand-mark"><span>?</span></div>
          <div><strong>COMPIX</strong><span>Documentación</span></div>
        </div>
        <h1>Documentación de la API</h1>
        <p>La documentación interactiva Swagger está disponible únicamente cuando la API se ejecuta en Development. Solicita al administrador la guía correspondiente a este entorno.</p>
        <a className="documentation-back" href="/">Volver a COMPIX</a>
      </section>
    </div>
  )
}

export default function App() {
  return (
    <>
      <SessionExpiryHandler />
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route path="/cambiar-contrasena" element={<PasswordChangeGate />} />
        <Route path="/documentacion" element={<DocumentationInfo />} />
        <Route element={<Protected><AuthenticatedLayout /></Protected>}>
          <Route path="/" element={<Dashboard />} />
          <Route path="/inventario" element={<Inventario />} />
          <Route path="/inventario/nuevo" element={<RegistrarEquipo />} />
          <Route path="/inventario/:id" element={<DetalleEquipo />} />
          <Route path="/asignaciones" element={<Asignaciones />} />
          <Route path="/historial" element={<Historial />} />
          <Route path="/directorio" element={<Directorio />} />
          <Route path="/perfil" element={<Perfil />} />
          <Route path="/configuracion" element={<AdminOnly><Configuracion /></AdminOnly>} />
          <Route path="/no-autorizado" element={<Forbidden />} />
        </Route>
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </>
  )
}
