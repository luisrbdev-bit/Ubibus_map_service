# Detener el script si ocurre algún error en la secuencia
$ErrorActionPreference = "Stop"

Write-Host "=== INICIANDO PROCESO DE ACTUALIZACION DE MAPAS ===" -ForegroundColor Cyan

# ---------------------------------------------------------------------
# PASO 1: Bajar contenedores activos para liberar recursos y puertos
# ---------------------------------------------------------------------
Write-Host "--> Paso 1: Deteniendo servidores de produccion actuales..." -ForegroundColor Yellow
Set-Location .\ubibus-map-server
docker compose down
Set-Location ..

Set-Location .\ubibus-map-backend
docker compose down
Set-Location ..

# ---------------------------------------------------------------------
# PASO 2: Descargar el nuevo mapa de Mexico y recortar Jalisco
# ---------------------------------------------------------------------
Write-Host "--> Paso 2: Ejecutando actualizador en el volumen compartido..." -ForegroundColor Yellow
Set-Location .\script
docker compose up --build
Set-Location ..

# ---------------------------------------------------------------------
# PASO 3: Importar en el Tile Server y levantar el servicio
# ---------------------------------------------------------------------
Write-Host "--> Paso 3: Cargando nueva base de datos en Tile Server..." -ForegroundColor Yellow
Set-Location .\ubibus-map-server
docker compose run --rm osm-server import

Write-Host "--> Levantando servidor de mosaicos actualizado..." -ForegroundColor Green
docker compose up -d
Set-Location ..

# ---------------------------------------------------------------------
# PASO 4: Limpiar cache de ruteo, reprocesar mapa en OSRM y levantar
# ---------------------------------------------------------------------
Write-Host "--> Paso 4: Re-procesando el grafo de rutas en OSRM..." -ForegroundColor Yellow
Set-Location .\ubibus-map-backend

Write-Host "    Limpiando archivos de ruteo antiguos generados en .\data..." -ForegroundColor Gray
if (Test-Path .\data\*) {
    Remove-Item -Path .\data\* -Include *.osrm*, *.pbf -Force
}

Write-Host "    [A] Extrayendo calles ruteables..." -ForegroundColor Gray
docker compose run --rm osrm-setup osrm-extract -p /opt/car.lua /data/jalisco-latest.osm.pbf

Write-Host "    [B] Particionando el mapa..." -ForegroundColor Gray
docker compose run --rm osrm-setup osrm-partition /data/jalisco-latest.osrm

Write-Host "    [C] Personalizando matriz de distancias..." -ForegroundColor Gray
docker compose run --rm osrm-setup osrm-customize /data/jalisco-latest.osrm

Write-Host "--> Levantando el backend definitivo de OSRM..." -ForegroundColor Green
docker compose up -d osrm-server
Set-Location ..

Write-Host "=== PROCESO DE ACTUALIZACION COMPLETADO CON EXITO ===" -ForegroundColor Cyan