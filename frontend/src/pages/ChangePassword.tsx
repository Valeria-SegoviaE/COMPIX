import { useState, type FormEvent } from 'react'
import { useLocation, useNavigate } from 'react-router-dom'
import { Button } from '../components/Button'
import { Field } from '../components/FormFields'
import { Icon } from '../components/Icon'
import { changePassword, internalDestination } from '../services/auth'

export default function ChangePassword() {
  const navigate = useNavigate()
  const location = useLocation()
  const destination = internalDestination(location.state?.from) ?? '/'
  const [currentPassword, setCurrentPassword] = useState('')
  const [newPassword, setNewPassword] = useState('')
  const [confirmation, setConfirmation] = useState('')
  const [error, setError] = useState('')
  const [submitting, setSubmitting] = useState(false)

  const submit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    setError('')
    if (newPassword !== confirmation) {
      setError('La nueva contraseña y su confirmación no coinciden.')
      return
    }

    setSubmitting(true)
    try {
      await changePassword(currentPassword, newPassword)
      navigate(destination, { replace: true })
    } catch (changeError) {
      setError(changeError instanceof Error ? changeError.message : 'No fue posible cambiar la contraseña.')
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="login-page">
      <form className="login-card" onSubmit={submit}>
        <div className="login-brand">
          <div className="brand-mark"><Icon name="cpu" size={25} /></div>
          <div><strong>COMPIX</strong><span>Gestión de inventario</span></div>
        </div>
        <h1>Cambia tu contraseña</h1>
        <p>Debes establecer una contraseña nueva antes de continuar.</p>
        <div className="login-fields">
          <Field label="Contraseña actual" required type="password" placeholder="Ingresa tu contraseña actual" value={currentPassword} onChange={setCurrentPassword} />
          <Field label="Nueva contraseña" required type="password" placeholder="Ingresa una contraseña nueva" value={newPassword} onChange={setNewPassword} />
          <Field label="Confirmar nueva contraseña" required type="password" placeholder="Repite la contraseña nueva" value={confirmation} onChange={setConfirmation} />
        </div>
        {error && <div className="login-error" role="alert">{error}</div>}
        <Button type="submit" icon="lock" disabled={submitting}>{submitting ? 'Guardando...' : 'Cambiar contraseña'}</Button>
      </form>
    </div>
  )
}
