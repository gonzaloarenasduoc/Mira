#!/usr/bin/env bash
# Carga los datos de demostración sobre una base recién creada (V1 a V3 aplicadas, sin datos).
#
#   bash docs/demo/cargar-demo.sh docker   # sistema levantado con maquinasVirtuales/docker-compose.yml (up --build)
#   bash docs/demo/cargar-demo.sh local    # base local, o solo `db` en Docker + ./mvnw spring-boot:run
#
# Para empezar de cero: `docker compose -f maquinasVirtuales/docker-compose.yml down -v` (docker) o borrar y recrear la base (local), levantar
# la aplicación una vez para que Flyway cree el esquema, y volver a ejecutar este script.
set -euo pipefail

modo="${1:-docker}"

# Se trabaja desde la raíz del repositorio y con rutas relativas: así el script funciona igual en
# Linux, macOS y en Git Bash de Windows. En Git Bash, MSYS_NO_PATHCONV evita que rutas de los
# contenedores, como /data/uploads, se conviertan en rutas de Windows.
cd "$(dirname "$0")/../.."
export MSYS_NO_PATHCONV=1
dir="docs/demo"
archivos="$dir/archivos/1"
compose=(docker compose -f maquinasVirtuales/docker-compose.yml)

# Espera a que la aplicación termine de arrancar: Flyway crea las tablas al iniciar, y sin ellas
# la carga fallaría. En modo docker se consulta la base del contenedor; en modo local, la base local.
esperar_esquema() {
    local consulta="select to_regclass('public.bodega') is not null"
    for _ in $(seq 1 60); do
        if [ "$("$@" -tAc "$consulta" 2>/dev/null | tr -d '[:space:]')" = "t" ]; then return 0; fi
        echo "Esperando a que la aplicación cree las tablas…"; sleep 3
    done
    echo "La aplicación no terminó de arrancar en 3 minutos. Revisa que esté levantada y vuelve a ejecutar." >&2
    exit 1
}

# psql recibe el tamaño de cada PDF para guardarlo como lo haría la aplicación.
tamano() { wc -c < "$archivos/$1" | tr -d ' '; }
variables=(
    -v bytes_oc131="$(tamano demo-oc-2026-131.pdf)"
    -v bytes_guia1045="$(tamano demo-guia-1045.pdf)"
    -v bytes_oc161="$(tamano demo-oc-2026-161.pdf)"
    -v bytes_fac88231="$(tamano demo-factura-88231.pdf)"
    -v bytes_guia1012="$(tamano demo-guia-1012.pdf)"
)

case "$modo" in
    docker)
        esperar_esquema "${compose[@]}" exec -T db psql -q -U "${DB_USER:-mira}" -d mira
        "${compose[@]}" exec -T db psql -q -U "${DB_USER:-mira}" -d mira "${variables[@]}" -f - < "$dir/datos-demo.sql"
        "${compose[@]}" exec -T app mkdir -p /data/uploads/1
        for f in "$archivos"/*.pdf; do
            "${compose[@]}" cp "$f" "app:/data/uploads/1/$(basename "$f")"
        done
        ;;
    local)
        PGPASSWORD="${DB_PASSWORD:-mira}" esperar_esquema psql -q -h "${DB_HOST:-localhost}" -U "${DB_USER:-mira}" -d mira
        PGPASSWORD="${DB_PASSWORD:-mira}" psql -q -h "${DB_HOST:-localhost}" -U "${DB_USER:-mira}" -d mira \
            "${variables[@]}" -f "$dir/datos-demo.sql"
        destino="${APP_UPLOAD_DIR:-./uploads}/1"
        mkdir -p "$destino"
        cp "$archivos"/*.pdf "$destino/"
        ;;
    *)
        echo "Uso: $0 docker|local" >&2
        exit 1
        ;;
esac

echo "Datos de demostración cargados. Usuarios: admin@mira.cl/admin123, vendedor@mira.cl/vendedor123,"
echo "jefatura@mira.cl/jefatura123 y bodega@mira.cl/bodega123."
