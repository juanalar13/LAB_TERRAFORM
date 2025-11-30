# Script para destruir la infraestructura de Azure Functions creada con Terraform

Write-Host "=== Destrucción de Infraestructura Azure Functions ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠ ADVERTENCIA: Este script eliminará todos los recursos creados por Terraform" -ForegroundColor Yellow
Write-Host ""

$confirm = Read-Host "¿Estás seguro de que deseas eliminar todos los recursos? (s/n)"

if ($confirm -eq "s" -or $confirm -eq "S") {
    Write-Host ""
    Write-Host "Destruyendo infraestructura..." -ForegroundColor Yellow
    terraform destroy -auto-approve
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "=== ✓ Infraestructura eliminada exitosamente ===" -ForegroundColor Green
    } else {
        Write-Host "✗ Error al destruir la infraestructura" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Destrucción cancelada" -ForegroundColor Yellow
}
