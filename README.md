# Ubibus_map_service
Containerized OpenStreetMap (OSM) tile server and OSRM routing engine infrastructure for Jalisco, Mexico, featuring automated map slicing and update pipelines.

# Ubibus Map & Routing Infrastructure

A containerized GIS infrastructure designed to deploy, update, and serve OpenStreetMap (OSM) vector data, map tiles, and routing services for the state of Jalisco, Mexico. 

This repository consolidates the automation, processing pipelines, and deployment scripts required to run a self-hosted map server ecosystem with efficient resource sharing.

## 🗺️ System Architecture

The ecosystem is divided into three decoupled services that communicate through shared Docker storage topologies:

1. **OSM Worker (`/script`):** A batch-job utility container that automatically pulls the country-level `.osm.pbf` map from upstream mirrors, extracts the specific geographic boundaries for Jalisco via `osmium`, slices data dynamically, and coordinates assets into an autonomous volume pipeline.
2. **Tile Server (`/ubibus-map-server`):** An automated multi-threaded map tile rendering engine (`overv/openstreetmap-tile-server`) backed by a high-performance PostGIS spatial database cluster optimized for geometry rendering.
3. **Routing Engine (`/ubibus-map-backend`):** A high-throughput Open Source Routing Machine (OSRM) service optimized with Multi-Level Dijkstra (MLD) compilation matrices to process real-time matrix distance equations and graph queries.

---

## 🚀 Orchestration & Lifecycle Automation

The project includes pre-configured administrative orchestration blueprints for both local development and targeted enterprise environments:

* **Initialization (`inicializar_mapas`):** Synchronous pipeline bootstrap sequences enforcing data sanity checks across interdependent volumes.
* **Maintenance Recurrent Loop (`actualizar_recurso`):** Automated workflows executing atomic cache invalidation, remote resource polling, database reconstruction, and OSRM graph compilation workflows.
#Blue-green deployment to be added.
> *Available in Native Bash (`.sh`) for Linux Staging/Production hosts and PowerShell Core (`.ps1`) for Local Windows development.*

---

## 🛠️ CI/CD & Production Roadmap (to be added)

This repository is built with modern DevOps automation paradigms in mind:

- **GitHub Actions Integration:** Targeted workflows designed to handle continuous verification, pull-request validations, and remote host syncs (`git pull` hooks).
- **Blue-Green Deployments (Next Milestone):** Transitioning toward zero-downtime atomic swap orchestration layer utilizing dynamic reverse proxies (e.g., Nginx / Traefik) to completely eliminate downtime during monthly resource updates and PostgreSQL/OSRM heavy graph ingestion loops.
