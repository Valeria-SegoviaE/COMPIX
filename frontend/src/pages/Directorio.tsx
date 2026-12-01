import { useEffect, useState, type FormEvent } from 'react'
import { Button } from '../components/Button'
import { Field } from '../components/FormFields'
import { Icon } from '../components/Icon'
import { apiRequest } from '../services/api'
import { getSession } from '../services/auth'

interface DepartmentRecord {
  idDepartamento: number
  nombre: string
  ubicacionFisica?: string | null
}

interface EmployeeRecord {
  idEmpleado: number
  nombreCompleto: string
  numeroNomina: string
  correoCorporativo: string
  puesto?: string | null
  departamento?: string | null
  activo: boolean
}

export default function Directorio() {
  const isAdmin = getSession()?.role === 'Admin'
  const [departments, setDepartments] = useState<DepartmentRecord[]>([])
  const [employees, setEmployees] = useState<EmployeeRecord[]>([])
  const [departmentId, setDepartmentId] = useState<number | null>(null)
  const [departmentForm, setDepartmentForm] = useState({ nombre: '', ubicacionFisica: '' })
  const [employeeFormOpen, setEmployeeFormOpen] = useState(false)
  const [employeeForm, setEmployeeForm] = useState({
    nombreCompleto: '',
    numeroNomina: '',
    correoCorporativo: '',
    puesto: '',
    idDepartamento: '',
  })
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')

  const loadDirectory = async () => {
    setLoading(true)
    setError('')
    try {
      const [departmentRows, employeeRows] = await Promise.all([
        apiRequest<DepartmentRecord[]>('/api/departamentos'),
        apiRequest<EmployeeRecord[]>('/api/empleados'),
      ])
      setDepartments(departmentRows ?? [])
      setEmployees(employeeRows ?? [])
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No fue posible cargar el directorio.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { void loadDirectory() }, [])

  const saveDepartment = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    setSaving(true)
    setError('')
    setNotice('')
    const request = {
      nombre: departmentForm.nombre.trim(),
      ubicacionFisica: departmentForm.ubicacionFisica.trim() || null,
    }
    try {
      if (departmentId === null) {
        const created = await apiRequest<DepartmentRecord>('/api/departamentos', {
          method: 'POST',
          body: JSON.stringify(request),
        })
        if (created) setDepartments((items) => [created, ...items])
        else await loadDirectory()
        setNotice('El departamento se creó correctamente.')
      } else {
        await apiRequest(`/api/departamentos/${departmentId}`, {
          method: 'PUT',
          body: JSON.stringify(request),
        })
        setDepartments((items) => items.map((item) => item.idDepartamento === departmentId
          ? { ...item, ...request }
          : item))
        setNotice('El departamento se actualizó correctamente.')
      }
      setDepartmentId(null)
      setDepartmentForm({ nombre: '', ubicacionFisica: '' })
    } catch (saveError) {
      setError(saveError instanceof Error ? saveError.message : 'No fue posible guardar el departamento.')
    } finally {
      setSaving(false)
    }
  }

  const editDepartment = (department: DepartmentRecord) => {
    setDepartmentId(department.idDepartamento)
    setDepartmentForm({
      nombre: department.nombre,
      ubicacionFisica: department.ubicacionFisica ?? '',
    })
    setError('')
    setNotice('')
  }

  const saveEmployee = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    setSaving(true)
    setError('')
    setNotice('')
    try {
      const request = {
        nombreCompleto: employeeForm.nombreCompleto.trim(),
        numeroNomina: employeeForm.numeroNomina.trim(),
        correoCorporativo: employeeForm.correoCorporativo.trim(),
        puesto: employeeForm.puesto.trim() || null,
        idDepartamento: employeeForm.idDepartamento ? Number(employeeForm.idDepartamento) : null,
      }
      const created = await apiRequest<EmployeeRecord>('/api/empleados', {
        method: 'POST',
        body: JSON.stringify(request),
      })
      if (created) setEmployees((items) => [created, ...items])
      else await loadDirectory()
      setEmployeeForm({ nombreCompleto: '', numeroNomina: '', correoCorporativo: '', puesto: '', idDepartamento: '' })
      setEmployeeFormOpen(false)
      setNotice('El empleado se agregó correctamente.')
    } catch (saveError) {
      setError(saveError instanceof Error ? saveError.message : 'No fue posible agregar el empleado.')
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="directory-grid">
      {notice && <div className="assignment-notice" role="status">{notice}<button type="button" onClick={() => setNotice('')} aria-label="Cerrar aviso">×</button></div>}
      {error && <div className="login-error" role="alert">{error}<button className="link-button" type="button" onClick={() => void loadDirectory()}>Reintentar</button></div>}
      {loading && <div className="table-footer">Cargando directorio...</div>}

      <section className="panel directory-panel">
        <div className="section-title"><span><Icon name="building" /></span><div><h2>Departamentos</h2><p>Consulta de departamentos y ubicaciones</p></div></div>
        {isAdmin && <form className="form-grid directory-form" onSubmit={(event) => void saveDepartment(event)}>
          <Field label="Nombre del departamento" required value={departmentForm.nombre} placeholder="Ej. Finanzas" onChange={(value) => setDepartmentForm({ ...departmentForm, nombre: value })} />
          <Field label="Ubicación física" value={departmentForm.ubicacionFisica} placeholder="Ej. Piso 2" onChange={(value) => setDepartmentForm({ ...departmentForm, ubicacionFisica: value })} />
          <div className="form-actions">
            <Button type="submit" icon="check" disabled={saving}>{saving ? 'Guardando...' : departmentId === null ? 'Agregar departamento' : 'Guardar departamento'}</Button>
            {departmentId !== null && <Button variant="secondary" onClick={() => { setDepartmentId(null); setDepartmentForm({ nombre: '', ubicacionFisica: '' }) }}>Cancelar</Button>}
          </div>
        </form>}
        <div className="table-scroll"><table>
          <thead><tr><th>DEPARTAMENTO</th><th>UBICACIÓN</th>{isAdmin && <th>ACCIÓN</th>}</tr></thead>
          <tbody>{departments.map((department) => <tr key={department.idDepartamento}>
            <td>{department.nombre}</td><td>{department.ubicacionFisica || '—'}</td>
            {isAdmin && <td><button className="link-button" type="button" onClick={() => editDepartment(department)}>Editar</button></td>}
          </tr>)}</tbody>
        </table>{!loading && departments.length === 0 && <div className="empty-state">No hay departamentos registrados.</div>}</div>
      </section>

      <section className="panel directory-panel">
        <div className="section-title directory-section-title">
          <span><Icon name="users" /></span>
          <div><h2>Empleados</h2><p>Consulta de empleados y su departamento</p></div>
          {isAdmin && <Button icon="plus" onClick={() => {
            setEmployeeFormOpen((open) => !open)
            setError('')
            setNotice('')
          }}>{employeeFormOpen ? 'Cancelar' : 'Agregar empleado'}</Button>}
        </div>
        {isAdmin && employeeFormOpen && <form className="form-grid directory-form" onSubmit={(event) => void saveEmployee(event)}>
          <Field label="Nombre completo" required value={employeeForm.nombreCompleto} placeholder="Nombre y apellidos" onChange={(value) => setEmployeeForm({ ...employeeForm, nombreCompleto: value })} />
          <Field label="Número de nómina" required value={employeeForm.numeroNomina} placeholder="Ej. EMP-001" onChange={(value) => setEmployeeForm({ ...employeeForm, numeroNomina: value })} />
          <Field label="Correo corporativo" required type="email" value={employeeForm.correoCorporativo} placeholder="nombre@empresa.com" onChange={(value) => setEmployeeForm({ ...employeeForm, correoCorporativo: value })} />
          <Field label="Puesto" value={employeeForm.puesto} placeholder="Ej. Analista" onChange={(value) => setEmployeeForm({ ...employeeForm, puesto: value })} />
          <label className="field">
            <span>Departamento</span>
            <select value={employeeForm.idDepartamento} onChange={(event) => setEmployeeForm({ ...employeeForm, idDepartamento: event.target.value })}>
              <option value="">Sin departamento</option>
              {departments.map((department) => <option key={department.idDepartamento} value={department.idDepartamento}>{department.nombre}</option>)}
            </select>
          </label>
          <div className="form-actions">
            <Button type="submit" icon="check" disabled={saving}>{saving ? 'Guardando...' : 'Guardar empleado'}</Button>
          </div>
        </form>}
        <div className="table-scroll"><table>
          <thead><tr><th>EMPLEADO</th><th>N.º DE NÓMINA</th><th>DEPARTAMENTO</th><th>ESTADO</th></tr></thead>
          <tbody>{employees.map((employee) => <tr key={employee.idEmpleado}>
            <td>{employee.nombreCompleto}</td><td>{employee.numeroNomina}</td><td>{employee.departamento || '—'}</td><td>{employee.activo ? 'Activo' : 'Inactivo'}</td>
          </tr>)}</tbody>
        </table>{!loading && employees.length === 0 && <div className="empty-state">No hay empleados registrados.</div>}</div>
      </section>
    </div>
  )
}
