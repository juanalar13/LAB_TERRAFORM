# 🚀 Laboratorio: Azure Functions con Terraform

## 📋 Descripción del Proyecto

Este laboratorio demuestra cómo desplegar una **Azure Function** utilizando **Terraform** como herramienta de Infraestructura como Código (IaC). El proyecto implementa una función HTTP trigger en Node.js que responde a peticiones GET y POST, retornando mensajes personalizados en formato JSON.

### 🎯 Objetivos del Laboratorio

- Aprender a usar Terraform para provisionar recursos en Azure
- Desplegar una Azure Function con HTTP trigger
- Implementar mejores prácticas de Infraestructura como Código
- Automatizar el despliegue y las pruebas

---

## 🏗️ Arquitectura

El proyecto despliega los siguientes recursos en Azure:

```
┌─────────────────────────────────────────┐
│     Azure Resource Group                │
│  ┌───────────────────────────────────┐  │
│  │   Storage Account                 │  │
│  │   (Almacenamiento para Function)  │  │
│  └───────────────────────────────────┘  │
│  ┌───────────────────────────────────┐  │
│  │   App Service Plan                │  │
│  │   (Plan de Consumo Y1)            │  │
│  └───────────────────────────────────┘  │
│  ┌───────────────────────────────────┐  │
│  │   Windows Function App            │  │
│  │   ├─ Node.js 18                   │  │
│  │   └─ HTTP Trigger Function        │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

### 📦 Recursos Creados

1. **Resource Group**: Contenedor lógico para todos los recursos
2. **Storage Account**: Almacenamiento requerido por Azure Functions
3. **App Service Plan**: Plan de consumo (Y1) para ejecución serverless
4. **Windows Function App**: Aplicación de funciones con runtime Node.js 18
5. **Function**: Función HTTP trigger con autenticación anónima

---

## 🛠️ Tecnologías Utilizadas

- **Terraform**: v1.0+ (Infraestructura como Código)
- **Azure CLI**: Para autenticación y gestión de Azure
- **Node.js**: v18 (Runtime de la función)
- **PowerShell**: Scripts de automatización
- **Azure Functions**: Plataforma serverless de Microsoft

---

## 📋 Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:

### 1. Azure CLI
```powershell
# Descargar e instalar desde:
# https://aka.ms/installazurecliwindows

# Verificar instalación
az --version
```

### 2. Terraform
```powershell
# Descargar e instalar desde:
# https://www.terraform.io/downloads

# Verificar instalación
terraform version
```

### 3. Cuenta de Azure
- Suscripción activa de Azure
- Permisos para crear recursos

### 4. Autenticación en Azure
```powershell
# Iniciar sesión en Azure
az login

# Verificar suscripción activa
az account show
```

---

## 🚀 Guía de Despliegue

### Opción 1: Despliegue Automatizado (Recomendado)
El proyecto incluye un script de PowerShell que automatiza todo el proceso y permite seleccionar el ambiente:

```powershell
# Despliegue por defecto (usa terraform.tfvars)
.\deploy.ps1

# Despliegue en ambiente de desarrollo (usa dev.tfvars)
.\deploy.ps1 -Environment dev

# Despliegue en ambiente de producción (usa prod.tfvars)
.\deploy.ps1 -Environment prod
```

El script realizará automáticamente:
- ✅ Selección del archivo de variables correcto
- ✅ Verificación de requisitos (Azure CLI, Terraform)
- ✅ Verificación de autenticación en Azure
- ✅ Inicialización de Terraform
- ✅ Validación de la configuración
- ✅ Generación del plan de ejecución con las variables seleccionadas
- ✅ Aplicación de cambios (con confirmación)
- ✅ Muestra la URL de la función desplegada

### Opción 2: Despliegue Manual

Si prefieres ejecutar los comandos manualmente:

#### Paso 1: Configurar Variables
Los archivos de configuración ya están creados:
- `terraform.tfvars`: Configuración default
- `dev.tfvars`: Configuración de desarrollo
- `prod.tfvars`: Configuración de producción

Puedes editar cualquiera de estos archivos con tus valores preferidos.

#### Paso 2: Inicializar Terraform
```powershell
terraform init
```

#### Paso 3: Validar Configuración
```powershell
terraform validate
```

#### Paso 4: Ver Plan de Ejecución
```powershell
# Para default
terraform plan

# Para desarrollo
terraform plan -var-file="dev.tfvars"

# Para producción
terraform plan -var-file="prod.tfvars"
```

#### Paso 5: Aplicar Cambios
```powershell
# Para default
terraform apply

# Para desarrollo
terraform apply -var-file="dev.tfvars"

# Para producción
terraform apply -var-file="prod.tfvars"
```

---

## 🧪 Pruebas

### Opción 1: Script Automatizado de Pruebas

```powershell
# Ejecutar todas las pruebas
.\test.ps1
```

El script ejecutará automáticamente:
1. **Prueba sin parámetros**: Debe retornar error 400
2. **Prueba con query string**: Debe retornar success 200
3. **Prueba con POST JSON**: Debe retornar success 200

### Opción 2: Pruebas Manuales

#### Prueba 1: Navegador Web
```
# Obtener la URL
terraform output url

# Abrir en el navegador agregando el parámetro name:
https://[tu-url]&name=TuNombre
```

#### Prueba 2: PowerShell (GET)
```powershell
$url = terraform output -raw url
Invoke-RestMethod -Uri "$url&name=Terraform" -Method Get
```

#### Prueba 3: PowerShell (POST)
```powershell
$url = terraform output -raw url
$body = @{ name = "Azure" } | ConvertTo-Json
Invoke-RestMethod -Uri $url -Method Post -Body $body -ContentType "application/json"
```

#### Prueba 4: cURL
```bash
# GET request
curl "$(terraform output -raw url)&name=Terraform"

# POST request
curl -X POST "$(terraform output -raw url)" \
  -H "Content-Type: application/json" \
  -d '{"name":"Azure"}'
```

### 📊 Respuestas Esperadas

**Con parámetro `name` (Success):**
```json
{
  "message": "¡Hola Terraform! Bienvenido a Azure Functions con Terraform",
  "timestamp": "2024-11-27T23:35:00.000Z",
  "function": "azfunction-terraform-lab",
  "status": "success"
}
```

**Sin parámetro `name` (Error):**
```json
{
  "message": "Por favor, proporciona un parámetro 'name' en la query string o en el body de la petición",
  "example": "?name=TuNombre",
  "status": "error"
}
```

---

## 🗑️ Limpieza de Recursos

Para evitar costos innecesarios, elimina los recursos cuando termines:

### Opción 1: Script Automatizado
```powershell
.\destroy.ps1
```

### Opción 2: Comando Manual
```powershell
terraform destroy -auto-approve
```

---

## 📁 Estructura del Proyecto

```
azfunction-tf-main/
├── main.tf                      # Definición de recursos de Azure
├── variables.tf                 # Declaración de variables
├── outputs.tf                   # Outputs (URL de la función)
├── terraform.tfvars.example     # Ejemplo de variables
├── deploy.ps1                   # Script de despliegue automatizado
├── destroy.ps1                  # Script de destrucción
├── test.ps1                     # Script de pruebas
├── example/
│   └── index.js                 # Código de la Azure Function
└── README.md                    # Este archivo
```

---

## 🔧 Configuración Detallada

### Variables de Terraform

| Variable | Tipo | Descripción | Default |
|----------|------|-------------|---------|
| `name_function` | string | Nombre único para todos los recursos | - |
| `location` | string | Región de Azure | "West Europe" |

### Recursos de Azure

#### 1. Resource Group
- **Propósito**: Contenedor lógico para organizar recursos
- **Nombre**: Valor de `name_function`

#### 2. Storage Account
- **Propósito**: Almacenamiento requerido por Azure Functions
- **Tier**: Standard
- **Replicación**: LRS (Locally Redundant Storage)

#### 3. App Service Plan
- **Propósito**: Define el plan de hosting
- **SKU**: Y1 (Plan de Consumo)
- **OS**: Windows
- **Costo**: Pay-per-execution (sin costo base)

#### 4. Windows Function App
- **Runtime**: Node.js 18
- **Tipo**: HTTP Trigger
- **Autenticación**: Anónima (para pruebas)

---

## 📚 Conceptos de Infraestructura como Código

### ¿Qué es Infraestructura como Código?

La Infraestructura como Código (IaC) es la práctica de gestionar y provisionar infraestructura mediante archivos de definición en lugar de configuración manual.

### Principios Aplicados en este Proyecto

1. **✅ Archivos de Definición**: Todo está definido en archivos `.tf`
2. **✅ Autodocumentación**: El código está comentado y documentado
3. **✅ Versionamiento**: Puedes usar Git para rastrear cambios
4. **✅ Cambios Pequeños**: Infraestructura modular y mantenible
5. **✅ Disponibilidad Continua**: Despliegue reproducible

### Beneficios Demostrados

- **🚀 Creación Rápida**: Despliega en minutos con un solo comando
- **🤖 Automatización**: Scripts para despliegue y pruebas
- **👁️ Visibilidad**: Todo el código es visible y auditable
- **🔄 Reproducibilidad**: Crea ambientes idénticos fácilmente

---

## 🎓 Mejores Prácticas Implementadas

### 1. Modularidad
- Separación clara entre recursos
- Variables parametrizadas
- Outputs bien definidos

### 2. Configuración Centralizada
- Variables en archivos `.tfvars`
- Sin valores hardcoded
- Fácil gestión de múltiples ambientes

### 3. Seguridad
- Archivo `.gitignore` para archivos sensibles
- Variables de entorno para credenciales
- Autenticación mediante Azure CLI

### 4. Automatización
- Scripts de despliegue
- Scripts de pruebas
- Scripts de limpieza

---

## 🔍 Solución de Problemas

### Error: "name already exists"
**Problema**: El nombre de la función ya está en uso globalmente.
**Solución**: Cambia el valor de `name_function` en `terraform.tfvars` a algo único.

### Error: "Unauthorized"
**Problema**: No estás autenticado en Azure.
**Solución**: Ejecuta `az login` y verifica con `az account show`.

### Error: "Insufficient permissions"
**Problema**: Tu cuenta no tiene permisos para crear recursos.
**Solución**: Contacta al administrador de tu suscripción de Azure.

### La función no responde
**Problema**: La función puede tardar unos minutos en estar completamente disponible.
**Solución**: Espera 2-3 minutos después del despliegue y vuelve a intentar.

---

## 📖 Recursos Adicionales

- [Documentación de Terraform](https://www.terraform.io/docs)
- [Azure Functions Documentation](https://docs.microsoft.com/azure/azure-functions/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI Documentation](https://docs.microsoft.com/cli/azure/)

---

## 👨‍💻 Autor

Laboratorio de Azure Functions con Terraform - 2024

---

## 📝 Licencia

Este proyecto es de código abierto y está disponible para fines educativos.

---

## ✨ Conclusión

Este laboratorio demuestra cómo:
- ✅ Usar Terraform para provisionar infraestructura en Azure
- ✅ Desplegar Azure Functions de forma automatizada
- ✅ Implementar mejores prácticas de IaC
- ✅ Crear scripts de automatización para despliegue y pruebas
- ✅ Gestionar recursos cloud de forma eficiente y reproducible

**¡Feliz aprendizaje! 🎉**

