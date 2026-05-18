#!/bin/bash

# Salir inmediatamente si algún comando falla
set -e

echo "=== INICIANDO SECUENCIA DE ARRANQUE (PRIMERA VEZ) ==="

# ---------------------------------------------------------------------
# PASO 1: Descargar, seccionar y preparar el volumen compartido
# ---------------------------------------------------------------------
echo "--> Paso 1: Ejecutando script de actualización y preparación del volumen..."
cd script
docker compose up --build # Cambiado a primer plano para esperar que termine el script de Python

# Regresamos a la raíz antes de pasar al siguiente contenedor
cd ..

# ---------------------------------------------------------------------
# PASO 2: Importar e inicializar el servidor de mapas (Tile Server)
# ---------------------------------------------------------------------
echo "--> Paso 2: Iniciando importación en Tile Server (PostgreSQL/PostGIS)..."
cd ubibus-map-server

# Realiza la importación pesada de los polígonos de agua y el mapa de Jalisco
docker compose run --rm osm-server import

# Levanta el servicio definitivo en segundo plano para renderizar las teselas
echo "--> Levantando servidor de mosaicos (Tile Server)..."
docker compose up -d

cd ..

# ---------------------------------------------------------------------
# PASO 3: Preparar el motor de rutas (OSRM Backend)
# ---------------------------------------------------------------------
echo "--> Paso 3: Iniciando procesamiento del grafo de ruteo en OSRM..."
cd ubibus-map-backend

echo "    [A] Extrayendo calles ruteables..."
docker compose run --rm osrm-setup osrm-extract -p /opt/car.lua /data/jalisco-latest.osm.pbf

echo "    [B] Particionando el mapa..."
docker compose run --rm osrm-setup osrm-partition /data/jalisco-latest.osrm

echo "    [C] Personalizando velocidades y distancias..."
docker compose run --rm osrm-setup osrm-customize /data/jalisco-latest.osrm

# Levanta el servidor definitivo de rutas en segundo plano
echo "--> Levantando servidor de enrutamiento OSRM..."
docker compose up -d osrm-server

cd ..

echo "=== SECUENCIA FINALIZADA COMPLETAMENTE CON ÉXITO ==="
echo "El servidor de teselas corre en el puerto :8080 y el de rutas en el puerto :5000"