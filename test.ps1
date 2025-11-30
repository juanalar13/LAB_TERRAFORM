# Script para probar la Azure Function desplegada

Write-Host "=== Prueba de Azure Function ===" -ForegroundColor Cyan
Write-Host ""

# Obtener la URL de la función
Write-Host "Obteniendo URL de la función..." -ForegroundColor Yellow
$url = terraform output -raw url

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Error al obtener la URL. Asegúrate de que la infraestructura esté desplegada." -ForegroundColor Red
    exit 1
}

Write-Host "✓ URL obtenida: $url" -ForegroundColor Green
Write-Host ""

# Prueba 1: Sin parámetros (debe retornar error 400)
Write-Host "=== Prueba 1: Petición sin parámetros ===" -ForegroundColor Cyan
Write-Host "Esperado: Error 400" -ForegroundColor Gray
try {
    $response1 = Invoke-RestMethod -Uri $url -Method Get -ErrorAction SilentlyContinue
    Write-Host "Respuesta:" -ForegroundColor Yellow
    $response1 | ConvertTo-Json -Depth 3
} catch {
    Write-Host "Status Code: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Yellow
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    $responseBody = $reader.ReadToEnd() | ConvertFrom-Json
    Write-Host "Respuesta:" -ForegroundColor Yellow
    $responseBody | ConvertTo-Json -Depth 3
}

Write-Host ""
Write-Host "=== Prueba 2: Petición con parámetro 'name' en query string ===" -ForegroundColor Cyan
Write-Host "Esperado: Success 200" -ForegroundColor Gray
try {
    $response2 = Invoke-RestMethod -Uri "$url&name=Terraform" -Method Get
    Write-Host "Respuesta:" -ForegroundColor Yellow
    $response2 | ConvertTo-Json -Depth 3
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== Prueba 3: Petición POST con body JSON ===" -ForegroundColor Cyan
Write-Host "Esperado: Success 200" -ForegroundColor Gray
try {
    $body = @{
        name = "Azure DevOps"
    } | ConvertTo-Json

    $response3 = Invoke-RestMethod -Uri $url -Method Post -Body $body -ContentType "application/json"
    Write-Host "Respuesta:" -ForegroundColor Yellow
    $response3 | ConvertTo-Json -Depth 3
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== ✓ Pruebas completadas ===" -ForegroundColor Green
Write-Host ""
Write-Host "Puedes probar manualmente en tu navegador:" -ForegroundColor Cyan
Write-Host "$url&name=TuNombre" -ForegroundColor White
