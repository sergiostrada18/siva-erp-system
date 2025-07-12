# Configuración de Servidores MCP - SIVA ERP

Este proyecto está configurado con dos servidores MCP (Model Context Protocol) para mejorar las capacidades de GitHub Copilot:

## 🔧 Servidores Configurados

### 1. **GitHub MCP Server**
- **Propósito**: Permite interactuar con repositorios de GitHub, issues, pull requests, etc.
- **Autenticación**: Personal Access Token de GitHub
- **Funcionalidades**:
  - Crear y gestionar issues
  - Revisar pull requests
  - Explorar repositorios
  - Automatizar flujos de trabajo de GitHub

### 2. **MongoDB MCP Server**
- **Propósito**: Permite interactuar con la base de datos MongoDB Atlas en lenguaje natural
- **Autenticación**: Credenciales de MongoDB Atlas
- **Modo**: Solo lectura (readOnly) por seguridad
- **Funcionalidades**:
  - Explorar esquemas de base de datos
  - Realizar consultas en lenguaje natural
  - Analizar datos y relaciones
  - Generar código para operaciones CRUD

## 🚀 Configuración

### Prerrequisitos
1. **Node.js** versión 20.10.0 o superior
2. **GitHub Personal Access Token** con los permisos necesarios
3. **Acceso a MongoDB Atlas** con las credenciales del cluster

### Tokens Requeridos

#### GitHub Personal Access Token
1. Ve a GitHub Settings → Developer settings → Personal access tokens
2. Crea un nuevo token con estos scopes:
   - `repo` (acceso completo a repositorios)
   - `read:org` (leer información de organizaciones)
   - `read:user` (leer información del usuario)
   - `read:project` (leer proyectos)

#### MongoDB Atlas Password
- Usa la contraseña del usuario `sergiostrada18` configurado en Atlas
- El servidor está configurado en modo solo lectura por seguridad

## 📋 Uso en VS Code

### Activación
1. Abre VS Code en el directorio del proyecto
2. Los servidores MCP se configuran automáticamente desde `.vscode/mcp.json`
3. Cuando uses Copilot Chat, se te pedirán los tokens necesarios

### Comandos de Ejemplo

#### Para GitHub MCP:
```
@github lista los últimos 5 issues del repositorio
@github crea un nuevo issue para reportar un bug
@github muestra el estado de los pull requests abiertos
```

#### Para MongoDB MCP:
```
@mongodb muestra las colecciones en la base de datos siva_erp_db
@mongodb explica el esquema de la colección logistics_assets
@mongodb encuentra todos los vehículos activos en la colección
@mongodb genera código Python para consultar empleados activos
```

## 🛠️ Solución de Problemas

### Error de Node.js
Si encuentras errores relacionados con módulos ES, asegúrate de tener Node.js 20.10.0+:
```bash
node --version
# Actualizar si es necesario
```

### Error de Conexión MongoDB
- Verifica que la contraseña de MongoDB Atlas sea correcta
- Asegúrate de que el cluster esté activo y accesible
- Revisa la configuración de red en MongoDB Atlas

### Error de GitHub Token
- Verifica que el token tenga los permisos correctos
- Asegúrate de que el token no haya expirado
- Confirma que tengas acceso al repositorio

## 📁 Archivos de Configuración

### `.vscode/mcp.json`
```json
{
  "inputs": [
    {
      "id": "github_token",
      "type": "promptString",
      "description": "GitHub Personal Access Token",
      "password": true
    },
    {
      "id": "mongodb_password",
      "type": "promptString", 
      "description": "MongoDB Atlas Password",
      "password": true
    }
  ],
  "servers": {
    "github": {
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer ${input:github_token}"
      }
    },
    "mongodb": {
      "command": "npx",
      "args": ["-y", "mongodb-mcp-server"],
      "env": {
        "MDB_MCP_CONNECTION_STRING": "mongodb+srv://sergiostrada18:${input:mongodb_password}@employee-cluster.9f9vbgs.mongodb.net/siva_erp_db",
        "MDB_MCP_READ_ONLY": "true",
        "MDB_MCP_TELEMETRY": "disabled"
      }
    }
  }
}
```

## 🔒 Seguridad

- **Tokens**: Nunca commits tokens o contraseñas en el código
- **MongoDB**: Configurado en modo solo lectura para prevenir cambios accidentales
- **GitHub**: Los tokens se solicitan dinámicamente y no se almacenan
- **Telemetría**: Deshabilitada para MongoDB MCP por privacidad

## 📚 Referencias

- [GitHub MCP Server Documentation](https://docs.github.com/en/copilot/how-tos/context/model-context-protocol/using-the-github-mcp-server)
- [MongoDB MCP Server Documentation](https://www.mongodb.com/docs/mcp-server/)
- [Model Context Protocol Official](https://modelcontextprotocol.io/)

## 🤝 Soporte

Si encuentras problemas:
1. Revisa los logs de VS Code (View → Output → Copilot Chat)
2. Verifica la conectividad de red
3. Confirma que los tokens/credenciales son válidos
4. Consulta la documentación oficial de cada servidor MCP
