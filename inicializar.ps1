# Detener el script si ocurre algún error
$ErrorActionPreference = "Stop"

Write-Host "=== INICIANDO SECUENCIA DE ARRANQUE (PRIMERA VEZ) ===" -ForegroundColor Cyan

# ---------------------------------------------------------------------
# PASO 1: Descargar, seccionar y preparar el volumen compartido
# ---------------------------------------------------------------------
Write-Host "--> Paso 1: Ejecutando script de actualización y preparación del volumen..." -ForegroundColor Yellow
Set-Location .\script
docker compose up --build

Set-Location ..

# ---------------------------------------------------------------------
# PASO 2: Importar e inicializar el servidor de mapas (Tile Server)
# ---------------------------------------------------------------------
Write-Host "--> Paso 2: Iniciando importación en Tile Server (PostgreSQL/PostGIS)..." -ForegroundColor Yellow
Set-Location .\ubibus-map-server

docker compose run --rm osm-server import

Write-Host "--> Levantando servidor de mosaicos (Tile Server)..." -ForegroundColor Green
docker compose up -d

Set-Location ..

# ---------------------------------------------------------------------
# PASO 3: Preparar el motor de rutas (OSRM Backend)
# ---------------------------------------------------------------------
Write-Host "--> Paso 3: Iniciando procesamiento del grafo de ruteo en OSRM..." -ForegroundColor Yellow
Set-Location .\ubibus-map-backend

Write-Host "    [A] Extrayendo calles ruteables..." -ForegroundColor Gray
docker compose run --rm osrm-setup osrm-extract -p /opt/car.lua /data/jalisco-latest.osm.pbf

Write-Host "    [B] Particionando el mapa..." -ForegroundColor Gray
docker compose run --rm osrm-setup osrm-partition /data/jalisco-latest.osrm

Write-Host "    [C] Personalizando velocidades y distancias..." -ForegroundColor Gray
docker compose run --rm osrm-setup osrm-customize /data/jalisco-latest.osrm

Write-Host "--> Levantando servidor de enrutamiento OSRM..." -ForegroundColor Green
docker compose up -d osrm-server

Set-Location ..

Write-Host "=== SECUENCIA FINALIZADA COMPLETAMENTE CON ÉXITO ===" -ForegroundColor Cyan
Write-Host "El servidor de teselas corre en el puerto :8080 y el de rutas en el puerto :5000" -ForegroundColor Green