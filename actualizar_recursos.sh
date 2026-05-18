#!/bin/bash

# Detener el script inmediatamente si ocurre algún error
set -e

echo "=== INICIANDO PROCESO DE ACTUALIZACIÓN DE MAPAS (LINUX) ==="

# ---------------------------------------------------------------------
# PASO 1: Bajar contenedores activos para liberar recursos y puertos
# ---------------------------------------------------------------------
echo "--> Paso 1: Deteniendo servidores de producción actuales..."
cd ubibus-map-server && docker compose down && cd ..
cd ubibus-map-backend && docker compose down && cd ..

# ---------------------------------------------------------------------
# PASO 2: Descargar el nuevo mapa de México y recortar Jalisco
# ---------------------------------------------------------------------
echo "--> Paso 2: Ejecutando actualizador en el volumen compartido..."
cd script
docker compose up --build  # Se ejecuta en primer plano para esperar que termine la descarga
cd ..

# ---------------------------------------------------------------------
# PASO 3: Importar en el Tile Server y levantar el servicio
# ---------------------------------------------------------------------
echo "--> Paso 3: Cargando nueva base de datos en Tile Server..."
cd ubibus-map-server

# Opcional: Si deseas limpiar la base de datos anterior por completo antes de reimportar,
# descomenta la siguiente línea:
# docker compose down -v

docker compose run --rm osm-server import
echo "--> Levantando servidor de mosaicos actualizado..."
docker compose up -d
cd ..

# ---------------------------------------------------------------------
# PASO 4: Limpiar caché de ruteo, reprocesar mapa en OSRM y levantar
# ---------------------------------------------------------------------
echo "--> Paso 4: Re-procesando el grafo de rutas en OSRM..."
cd ubibus-map-backend

echo "    Limpiando archivos de ruteo antiguos generados en ./data..."
rm -f data/*.osrm* data/*.pbf  # Borra grafos viejos obligatoriamente para evitar conflictos

echo "    [A] Extrayendo calles ruteables..."
docker compose run --rm osrm-setup osrm-extract -p /opt/car.lua /data/jalisco-latest.osm.pbf

echo "    [B] Particionando el mapa..."
docker compose run --rm osrm-setup osrm-partition /data/jalisco-latest.osrm

echo "    [C] Personalizando matriz de distancias..."
docker compose run --rm osrm-setup osrm-customize /data/jalisco-latest.osrm

echo "--> Levantando el backend definitivo de OSRM..."
docker compose up -d osrm-server
cd ..

echo "=== ¡PROCESO DE ACTUALIZACIÓN COMPLETADO CON ÉXITO! ==="