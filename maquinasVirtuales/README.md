# Máquinas virtuales

Configuración de Docker de Mira, en esta carpeta según la estructura de repositorio del docente (D29).

| Archivo | Qué hace |
|---|---|
| `docker-compose.yml` | Levanta la base de datos PostgreSQL 16 (`db`) y la aplicación (`app`) |
| `Dockerfile` | Imagen de la aplicación en dos etapas: compila con Maven y ejecuta solo el `.jar` (D28) |
| `Dockerfile.dockerignore` | Lo que no entra al contexto de construcción: solo viajan `pom.xml` y `src/` |
| `.env.example` | Variables de la base de datos; se copia como `.env` en esta misma carpeta |

Los comandos se ejecutan desde la raíz del repositorio:

```bash
docker compose -f maquinasVirtuales/docker-compose.yml up --build -d   # sistema completo
docker compose -f maquinasVirtuales/docker-compose.yml up -d db        # solo la base, para ./mvnw spring-boot:run
docker compose -f maquinasVirtuales/docker-compose.yml down            # detener (los datos se conservan)
docker compose -f maquinasVirtuales/docker-compose.yml down -v         # detener y borrar los datos
```

También funcionan sin `-f` desde esta carpeta (`cd maquinasVirtuales && docker compose up --build -d`).
Los datos de demostración se cargan con `bash docs/demo/cargar-demo.sh docker`. En Windows, todos estos
comandos se ejecutan en Git Bash.
