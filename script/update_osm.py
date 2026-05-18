import requests
import os
import subprocess
from datetime import datetime
from email.utils import parsedate_to_datetime

# Directorio absoluto del volumen en Docker
DATA_DIR = "/data"

def asegurar_directorio():
    """Asegura que el directorio de datos exista."""
    if not os.path.exists(DATA_DIR):
        os.makedirs(DATA_DIR, exist_ok=True)

def crop_to_jalisco(input_file):
    output_file = os.path.join(DATA_DIR, "jalisco-latest.osm.pbf")
    
    # BBOX con un ligero margen de seguridad para evitar cortes abruptos en fronteras
    bbox = "-106.0,18.7,-101.3,22.9"
    
    print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] Iniciando recorte de región (Jalisco)...")
    
    try:
        # Se añade '--strategy complete_ways' para no romper calles/rutas en los bordes
        result = subprocess.run([
            "osmium", "extract",
            "--bbox", bbox,
            "--strategy", "complete_ways",
            input_file,
            "-o", output_file,
            "--overwrite"
        ], capture_output=True, text=True)
        
        if result.returncode == 0:
            print("Recorte finalizado con éxito usando: osmium")
            if os.path.exists(output_file):
                size_mb = os.path.getsize(output_file) / (1024 * 1024)
                print(f"Archivo de Jalisco generado correctamente ({size_mb:.2f} MB).")
            return True
        else:
            print(f"Error en osmium: {result.stderr.strip()}")
            return False
            
    except FileNotFoundError:
        print("Error: El ejecutable 'osmium' no está instalado en el contenedor.")
        return False
    except Exception as e:
        print(f"Error inesperado durante el recorte: {e}")
        return False

def download_mexico_osm():
    asegurar_directorio()
    
    url = "https://download.geofabrik.de/north-america/mexico-latest.osm.pbf"
    local_file = os.path.join(DATA_DIR, "mexico-latest.osm.pbf")
    jalisco_file = os.path.join(DATA_DIR, "jalisco-latest.osm.pbf")

    print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] Comprobando actualizaciones en Geofabrik...")

    try:
        response_head = requests.head(url, allow_redirects=True)
        response_head.raise_for_status()
        remote_mtime = parsedate_to_datetime(response_head.headers.get('Last-Modified'))

        needs_download = True
        needs_crop = False

        if os.path.exists(local_file):
            local_mtime = datetime.fromtimestamp(os.path.getmtime(local_file), tz=remote_mtime.tzinfo)
            if remote_mtime <= local_mtime:
                print("El archivo de México en servidor no ha cambiado.")
                needs_download = False
                
                if not os.path.exists(jalisco_file):
                    print("Pero no se encontró el extracto de Jalisco. Se requiere recortar.")
                    needs_crop = True
                else:
                    print("Los datos de Jalisco también están al día. Nada que hacer.")
        
        if needs_download:
            print(f"Nueva versión detectada ({remote_mtime.strftime('%Y-%m-%d')}). Descargando con aria2c...")
            cmd = [
                "aria2c", 
                "-s", "16", 
                "-x", "16", 
                "--min-split-size=1M",
                "-d", DATA_DIR, 
                "-o", "mexico-latest.osm.pbf", 
                "--allow-overwrite=true",
                url
            ]
            result = subprocess.run(cmd, capture_output=False)
            if result.returncode != 0:
                raise Exception("La descarga con aria2c falló.")
            
            # Sincronizar fechas
            mtime_ts = remote_mtime.timestamp()
            os.utime(local_file, (mtime_ts, mtime_ts))
            needs_crop = True
            
        # El recorte y la posterior limpieza se ejecutan si hubo descarga O si faltaba el mapa de Jalisco
        if needs_crop:
            if crop_to_jalisco(local_file):
                print("--- Proceso Finalizado con Éxito ---")
                if os.path.exists(local_file):
                    os.remove(local_file)
                    print("Archivo original de México eliminado para liberar espacio.")
            else:
                print("No se pudo generar el extracto de Jalisco.")

    except Exception as e:
        print(f"\nError crítico durante el proceso: {e}")

if __name__ == "__main__":
    download_mexico_osm()