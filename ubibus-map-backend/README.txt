============================================================
       UBIBUS ROUTING SERVER - GUÍA DE CONFIGURACIÓN
============================================================

Este servidor utiliza OSRM (Open Source Routing Machine) para
calcular rutas reales sobre calles de OpenStreetMap.

1. ESTRUCTURA DE ARCHIVOS RECOMENDADA
-------------------------------------
ubibus-routing-server/
│
├── data/
│   └── jalisco-latest.osm.pbf  <-- El archivo del mapa
│
└── docker-compose.yaml         <-- Configuración de contenedores


2. PROCESAMIENTO DEL MAPA (PASO A PASO)
---------------------------------------
IMPORTANTE: OSRM no puede leer el archivo .osm.pbf directamente.
Primero debemos transformarlo en un "grafo de ruteo". Ejecuta
estos comandos en tu terminal dentro de la carpeta del proyecto:

PASO A: Extracción de datos
Analiza el mapa y extrae las calles ruteables según el perfil de auto.
> docker compose run --rm osrm-setup osrm-extract -p /opt/car.lua /data/jalisco-latest.osm.pbf

PASO B: Partición
Divide el mapa en regiones para optimizar los cálculos.
> docker compose run --rm osrm-setup osrm-partition /data/jalisco-latest.osrm

PASO C: Personalización
Calcula los tiempos y distancias finales.
> docker compose run --rm osrm-setup osrm-customize /data/jalisco-latest.osrm


3. LEVANTAR EL SERVIDOR
-----------------------
Una vez que los comandos anteriores terminen con éxito (verás muchos 
archivos nuevos en tu carpeta /data), levanta el servidor definitivo:

> docker compose up -d osrm-server


4. PRUEBA DE FUNCIONAMIENTO
---------------------------
El servidor corre en el puerto 5000. Puedes probar una ruta real en 
Guadalajara pegando esto en tu navegador:

http://localhost:5000/route/v1/driving/-103.3496,20.6767;-103.3470,20.6720?overview=full&geometries=geojson


5. NOTAS TÉCNICAS IMPORTANTES
-----------------------------
* Formato de Coordenadas: OSRM usa [Longitud, Latitud].
* Algoritmo MLD: Al procesar con "partition" y "customize", estamos 
  usando el algoritmo Multi-Level Dijkstra. Por eso el comando en el 
  docker-compose DEBE incluir "--algorithm mld".
* Archivo de salida: El servidor lee el archivo ".osrm" generado, 
  NUNCA el ".osm.pbf" directamente. Si el comando en el YAML termina 
  en .pbf, el servidor fallará.
* Actualización: Si cambias el archivo del mapa, debes borrar los 
  archivos generados en /data y repetir los 3 pasos de procesamiento.

============================================================