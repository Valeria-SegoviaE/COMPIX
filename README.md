# COMPIX

Aplicación web para registrar, consultar y administrar equipos de cómputo.

## Aplicación publicada

- **Frontend:** [https://compix-swart.vercel.app/](https://compix-swart.vercel.app/)
- **API:** [https://compix-backend.onrender.com](https://compix-backend.onrender.com)

## Requisitos para ejecutar localmente

- .NET 10 SDK
- Node.js y npm
- Una instancia MySQL con el esquema de COMPIX preparado

### API

La API necesita una cadena de conexión MySQL y una clave de firma JWT. Configúralas con User Secrets para mantenerlas fuera del repositorio:

```powershell
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "<cadena-de-conexión-MySQL>" --project Compix.Api
dotnet user-secrets set "Jwt:SigningKey" "<secreto aleatorio de al menos 32 bytes>" --project Compix.Api
```

Inicia la API desde la raíz del repositorio:

```powershell
dotnet run --project Compix.Api --launch-profile http
```

La API estará disponible en `http://localhost:5064`. En Development, Swagger UI está en `http://localhost:5064/swagger`. La base de datos debe estar creada y contener el esquema necesario antes de usar la API.

### Frontend

En otra terminal, desde la raíz del repositorio, configura la URL de la API local e inicia Vite:

```powershell
cd frontend
$env:VITE_API_URL = "http://localhost:5064"
npm install
npm run dev
```

Abre `http://localhost:5173`. La configuración de desarrollo de la API permite solicitudes desde ese origen.

## Seguridad de configuración

No guardes contraseñas, claves JWT ni cadenas de conexión en el repositorio. Usa User Secrets para desarrollo local y variables de entorno o un gestor de secretos para otros entornos. No compartas archivos locales que contengan valores secretos.

## Documentación

Consulta los [diagramas C4 y el modelo relacional](docs/README.md).
