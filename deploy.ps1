# Script para desplegar la infraestructura de Azure Functions con Terraform
# Asegúrate de estar autenticado en Azure CLI antes de ejecutar este script

param (
    [string]$Environment = "default"
)

Write-Host "=== Despliegue de Azure Functions con Terraform ===" -ForegroundColor Cyan
Write-Host "Ambiente seleccionado: $Environment" -ForegroundColor Gray
Write-Host ""

# Seleccionar archivo de variables
$varFile = "terraform.tfvars"
if ($Environment -eq "dev") {
    $varFile = "dev.tfvars"
} elseif ($Environment -eq "prod") {
    $varFile = "prod.tfvars"
}

if (-not (Test-Path $varFile)) {
    Write-Host "✗ No se encuentra el archivo de variables: $varFile" -ForegroundColor Red
    exit 1
}

Write-Host "Usando configuración: $varFile" -ForegroundColor Cyan

# Verificar si Azure CLI está instalado
Write-Host "Verificando Azure CLI..." -ForegroundColor Yellow
try {
    az --version | Out-Null
    Write-Host "✓ Azure CLI está instalado" -ForegroundColor Green
} catch {
    Write-Host "✗ Azure CLI no está instalado. Por favor, instálalo desde: https://aka.ms/installazurecliwindows" -ForegroundColor Red
    exit 1
}

# Verificar si Terraform está instalado
Write-Host "Verificando Terraform..." -ForegroundColor Yellow
try {
    terraform version | Out-Null
    Write-Host "✓ Terraform está instalado" -ForegroundColor Green
} catch {
    Write-Host "✗ Terraform no está instalado. Por favor, instálalo desde: https://www.terraform.io/downloads" -ForegroundColor Red
    exit 1
}

# Verificar autenticación en Azure
Write-Host ""
Write-Host "Verificando autenticación en Azure..." -ForegroundColor Yellow
try {
    $account = az account show 2>$null | ConvertFrom-Json
    Write-Host "✓ Autenticado como: $($account.user.name)" -ForegroundColor Green
    Write-Host "  Suscripción: $($account.name)" -ForegroundColor Gray
} catch {
    Write-Host "✗ No estás autenticado en Azure. Ejecutando 'az login'..." -ForegroundColor Yellow
    az login
}

# Inicializar Terraform
Write-Host ""
Write-Host "Inicializando Terraform..." -ForegroundColor Yellow
terraform init

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Error al inicializar Terraform" -ForegroundColor Red
    exit 1
}

# Validar configuración
Write-Host ""
Write-Host "Validando configuración de Terraform..." -ForegroundColor Yellow
terraform validate

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Error en la validación de Terraform" -ForegroundColor Red
    exit 1
}

# Mostrar plan
Write-Host ""
Write-Host "Generando plan de ejecución..." -ForegroundColor Yellow
terraform plan -var-file="$varFile"

# Aplicar cambios
Write-Host ""
$confirm = Read-Host "¿Deseas aplicar estos cambios para el ambiente $Environment? (s/n)"
if ($confirm -eq "s" -or $confirm -eq "S") {
    Write-Host ""
    Write-Host "Aplicando cambios..." -ForegroundColor Yellow
    terraform apply -var-file="$varFile" -auto-approve
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "=== ✓ Despliegue completado exitosamente ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "La URL de tu función se mostrará a continuación:" -ForegroundColor Cyan
        terraform output url
    } else {
        Write-Host "✗ Error al aplicar los cambios" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Despliegue cancelado" -ForegroundColor Yellow
}
