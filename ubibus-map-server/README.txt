# Tienes que tener instalado Docker CLI o Docker Desktop de preferencia (para tener un GUI)

# Corre primero para iniciar la imagen de servidor y carga el mapa junto con su postgis para visualización

- docker compose run --rm osm-server import

# Con este levantas tu contenedor (tarda un poco en renderizar todo)

- docker compose up -d

*** en navegador puedes verificar con http://localhost:8080/ ***