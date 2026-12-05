# Mira — Sistema de gestión y trazabilidad de equipos de geomensura

> Proyecto de título · Capstone APT122 · Ingeniería en Informática · Duoc UC · 2026

---

## 1. Descripción

**Mira** es un sistema web que permite a una empresa comercializadora y arrendadora de instrumental de geomensura saber, en todo momento, **dónde está cada uno de sus equipos, en qué estado se encuentra y a quién fue entregado**.

### ¿A quién va dirigido?

Una empresa que vende y arrienda instrumental de geomensura (estaciones totales, GPS RTK, drones, niveles y accesorios) a empresas mineras, constructoras y consultoras de topografía. Los usuarios directos son:

| Usuario | Uso principal |
|---|---|
| Encargado de bodega | Registrar equipos, traslados, despachos y retornos |
| Vendedor | Consultar disponibilidad, registrar ventas y arriendos, agendar capacitaciones |
| Administración | Adjuntar y consultar la documentación de cada operación |
| Jefatura | Revisar indicadores de inventario y utilización |

### ¿Qué problema resuelve?

Hoy el inventario se administra en planillas Excel distribuidas entre varias bodegas. El registro es genérico —se contabilizan cantidades, no unidades— por lo que la empresa no puede determinar en qué bodega está un equipo específico, si se encuentra arrendado, a qué cliente fue entregado ni cuándo debe retornar.

El problema de fondo no es la falta de registro, sino que **la herramienta no representa la naturaleza del negocio**: una planilla describe un estado fijo, mientras que los equipos cambian de estado y de ubicación de forma permanente.

Esto se traduce en:

- Búsquedas manuales y llamados entre bodegas para ubicar un equipo.
- Demoras en responder consultas de disponibilidad, con pérdida de oportunidades comerciales.
- Arriendos con retorno vencido que no se detectan, inmovilizando activos de alto valor.
- Documentación (OC, guías de despacho, facturas) desvinculada del equipo al que corresponde.
- Ausencia de indicadores para decidir nuevas adquisiciones.

**Mira** reemplaza la planilla por un registro donde cada equipo es una **unidad única identificada por su número de serie**, con estado, ubicación e historial trazables, sobre el cual se gestionan las operaciones de venta y arriendo, sus capacitaciones y su documentación asociada.

---

## 2. Tecnologías utilizadas

| Capa | Tecnología | Motivo de la elección |
|---|---|---|
| Lenguaje | **Java 21 (LTS)** | Versión de soporte extendido y estándar de la industria nacional |
| Framework | **Spring Boot 4.1** | Línea con soporte OSS vigente hasta julio de 2027 |
| Persistencia | Spring Data JPA + Hibernate | Repositorios declarativos, sin implementación manual de DAOs |
| Seguridad | Spring Security | Autenticación y autorización por rol |
| Migraciones | Flyway | Versionado del esquema de base de datos junto al código |
| Vistas | Thymeleaf + Bootstrap 5 | Renderizado en el servidor: un solo proyecto y un solo modelo mental |
| Gráficos | Chart.js | Visualización de indicadores en el panel |
| Base de datos | PostgreSQL 16 | Integridad referencial y soporte transaccional para el control de estados |
| Utilidades | Lombok | Reducción de código repetitivo en entidades; el mapeo a DTOs se escribe a mano (D08) |
| Build | Maven (wrapper incluido) | Construcción reproducible sin instalación previa |
| Pruebas | JUnit 5 · Mockito · Testcontainers | Pruebas unitarias y de integración contra PostgreSQL real |
| Contenedores | Docker + Docker Compose | Entorno reproducible entre los integrantes |
| Control de versiones | Git + GitHub | Ramas por funcionalidad y revisión por *pull request* |
| Despliegue | Docker Compose (D28) | La base y la aplicación se levantan con un solo comando; el despliegue en un servidor en la nube queda como trabajo futuro |

> **Sobre la elección del stack.** Se evaluaron alternativas de desarrollo más rápido para este tipo de solución. Se optó por Java con Spring Boot considerando su adecuación a una aplicación de gestión con alto componente transaccional y el objetivo formativo del equipo de desarrollar competencias en el entorno tecnológico de mayor demanda en el mercado nacional. Para compensar el mayor volumen de código, se descartó una interfaz de página única (SPA) en favor de renderizado en el servidor con Thymeleaf.
>
> Todas las tecnologías empleadas son de código abierto con licencias permisivas (Apache 2.0, MIT, BSD, PostgreSQL License). El sistema no incorpora componentes con licenciamiento por usuario ni costos de licencia en producción.

---

## 3. Instrucciones para ejecutar el proyecto localmente

### Requisitos previos

| Opción | Qué se necesita |
|---|---|
| A — Entorno local | Git, **JDK 21** o superior ([Eclipse Temurin](https://adoptium.net)) y **PostgreSQL 16** |
| B — Base en Docker | Git, JDK 21 y **Docker** |
| C — Todo en Docker | Git y **Docker** (en Windows, Docker Desktop) |

> No es necesario instalar Maven: el repositorio incluye el *Maven Wrapper* (`mvnw`).

Los comandos funcionan igual en **Linux, macOS y Windows**. En Windows se ejecutan en **Git Bash**,
que viene con [Git para Windows](https://git-scm.com/download/win): clic derecho en la carpeta del
proyecto, *Open Git Bash here*. El archivo `.gitattributes` mantiene los saltos de línea correctos en
cualquier sistema, así que no hace falta configurar nada al clonar.

### Opción A — Entorno local

```bash
# 1. Clonar el repositorio
git clone https://github.com/gonzaloarenasduoc/Mira.git
cd Mira

# 2. Crear la base de datos
createdb mira        # o mediante pgAdmin

# 3. Compilar y ejecutar las pruebas
./mvnw clean verify          # Windows: mvnw.cmd clean verify

# 4. Levantar la aplicación
./mvnw spring-boot:run
```

Flyway aplica automáticamente las migraciones al iniciar. La aplicación queda disponible en `http://localhost:8080`.

**Usuario inicial** (creado por la migración `V2__datos_iniciales.sql`):

```
usuario:    admin@mira.cl
contraseña: admin123          ← solo para demostración; en un ambiente real se cambia antes de habilitar el acceso
```

### Opción B — Base de datos en Docker

Evita instalar PostgreSQL: el contenedor levanta la base y la aplicación se ejecuta con el
wrapper de Maven.

```bash
git clone https://github.com/gonzaloarenasduoc/Mira.git
cd Mira
docker compose -f maquinasVirtuales/docker-compose.yml up -d db
./mvnw spring-boot:run          # Windows: .\mvnw.cmd spring-boot:run
```

### Opción C — Todo en Docker (un solo comando)

Solo requiere Docker. Construye la imagen de la aplicación desde el código y la levanta junto a la
base de datos (D28):

```bash
# 1. Clonar el repositorio
git clone https://github.com/gonzaloarenasduoc/Mira.git
cd Mira

# 2. Construir la imagen y levantar la base y la aplicación (la primera vez tarda varios minutos
#    y necesita internet; después, `up -d` sin --build levanta en segundos y sin conexión)
docker compose -f maquinasVirtuales/docker-compose.yml up --build -d

# 3. (Opcional) Ver el arranque; la aplicación está lista con "Started MiraApplication" (Ctrl+C para salir)
docker compose -f maquinasVirtuales/docker-compose.yml logs -f app

# 4. (Opcional) Cargar los datos de demostración; el script espera solo a que la aplicación termine de arrancar
bash docs/demo/cargar-demo.sh docker
```

La aplicación queda en `http://localhost:8080` con el usuario inicial de más arriba (o con los
usuarios de la demostración, si se cargaron sus datos). Los documentos
adjuntos se guardan en el volumen `mira-uploads` y la base en `mira-db-data`, así que sobreviven a
`docker compose down`; con `down -v` se borran ambos y el sistema queda vacío. Toda la configuración
de Docker (`docker-compose.yml`, `Dockerfile` y `.env.example`) está en
[`maquinasVirtuales/`](maquinasVirtuales/README.md); si se quieren otras credenciales para la base, se
copia `maquinasVirtuales/.env.example` como `maquinasVirtuales/.env`.

> Los puertos 5432 y 8080 deben estar libres: si ya tienes PostgreSQL instalado, detenlo antes
> (en Ubuntu, `sudo systemctl stop postgresql`; en Windows, desde *Servicios*) o usa la opción A.
> Para detener el sistema: `docker compose -f maquinasVirtuales/docker-compose.yml down`.

### Datos de demostración

Para presentar el sistema con seis meses de operación (equipos, arriendos vigentes y vencidos,
ventas, documentos y capacitaciones), sobre una base vacía: `bash docs/demo/cargar-demo.sh docker` o
`bash docs/demo/cargar-demo.sh local`. Para volver a empezar: `docker compose -f maquinasVirtuales/docker-compose.yml down -v`, levantar de nuevo y
volver a cargar. Las fechas se ajustan al día de la carga, así que para una presentación conviene
cargarlos ese mismo día. Detalle en [`docs/demo/README.md`](docs/demo/README.md).

### Variables de entorno

| Variable | Descripción | Ejemplo |
|---|---|---|
| `DB_URL` | URL JDBC de la base de datos | `jdbc:postgresql://localhost:5432/mira` |
| `DB_USER` | Usuario de la base de datos | `mira` |
| `DB_PASSWORD` | Contraseña | `mira` |
| `SPRING_PROFILES_ACTIVE` | Perfil activo | `dev` |
| `APP_UPLOAD_DIR` | Carpeta de documentos adjuntos | `./uploads` |

> El archivo `maquinasVirtuales/.env` lo lee Docker Compose, no la aplicación. `application.yml` trae
> estos mismos valores por omisión, de modo que clonar y levantar funciona sin configurar nada. Si la
> base local usa otras credenciales, se definen `DB_URL`, `DB_USER` y `DB_PASSWORD` antes de levantar.

### Comandos útiles

```bash
./mvnw test                      # Solo pruebas unitarias
./mvnw clean package             # Genera el .jar ejecutable
java -jar target/mira-0.0.1-SNAPSHOT.jar
```

---

## 4. Integrantes del equipo

| Integrante | Rol |
|---|---|
| Joaquín Romero | Líder de proyecto · Modelo de datos, entidades JPA y capa de servicios |
| Gonzalo Arenas | Controladores, vistas Thymeleaf, panel de indicadores y documentación |

Ambos integrantes participan en las pruebas, en la revisión cruzada de cada integración y en la validación de los entregables.

---

## 5. Metodología de trabajo

El equipo trabaja bajo un enfoque **ágil basado en Scrum**, adaptado al calendario de la asignatura.

- **Backlog por épicas.** El alcance se organiza en 9 épicas dimensionadas mediante *Poker Planning*, expresadas en puntos de función (100 PF iniciales y 105 PF al agregar HU-29 y HU-30, decisiones D17 y D25) y distribuidas entre las semanas 5 y 14.
- **Iteraciones quincenales.** Cada iteración cierra con una funcionalidad demostrable.
- **Tablero Kanban en GitHub Projects**, con las columnas `Backlog → En progreso → En revisión → Hecho`.
- **Reuniones de sincronización** dos veces por semana entre los integrantes y **actas de control de avance** semanales con el docente (`docs/actas/`). La empresa contraparte participó al inicio y luego dejó de hacerlo; los vacíos de información quedaron como supuestos de diseño declarados, con el acuerdo del docente.
- **Flujo de trabajo en Git:** rama `main` estable y, desde la semana 8, una rama por semana (`semana-08`, `semana-09`…) que se integra mediante *pull request* con revisión del otro integrante (decisión D11).
- **Convención de commits:** `feat:`, `fix:`, `docs:`, `test:`, `refactor:`.

### Planificación por fases

| Fase | Semanas | Contenido |
|---|---|---|
| Fase 1 | 1 – 4 | Definición del proyecto, levantamiento de requerimientos y modelado |
| Fase 2 | 5 – 15 | Desarrollo iterativo de las épicas y pruebas |
| Fase 3 | 16 – 18 | Cierre, documentación final y presentación |

---

## 6. Arquitectura de la solución

Aplicación web monolítica **estructurada en capas**, siguiendo el patrón habitual de Spring Boot. Se optó por un monolito modular por sobre una arquitectura de microservicios dado el tamaño del equipo y el plazo disponible: la separación por paquetes mantiene el orden del código sin incorporar la complejidad operacional de servicios distribuidos.

```mermaid
flowchart TB
    subgraph Cliente
        NAV["Navegador web<br/>Thymeleaf · Bootstrap 5 · Chart.js"]
    end

    subgraph App["Aplicación Spring Boot"]
        SEC["Spring Security<br/>Autenticación y roles"]
        CTL["@Controller / @RestController<br/>Capa de presentación"]
        SRV["@Service<br/>Lógica de negocio y transacciones"]
        REP["@Repository — Spring Data JPA<br/>Acceso a datos"]
        ENT["@Entity<br/>Modelo de dominio"]
    end

    subgraph Persistencia
        PG[("PostgreSQL 16<br/>Datos operacionales")]
        FS[["Sistema de archivos<br/>Documentos adjuntos"]]
    end

    NAV --> SEC --> CTL --> SRV --> REP --> ENT --> PG
    SRV --> FS
```

### Estructura de paquetes

```
cl.duoc.mira
├── config          → Configuración de Spring Security, Web y beans
├── usuarios        → Usuarios, roles y permisos
├── inventario      → Equipos, categorías, estados, bodegas y traslados
├── operaciones     → Ventas, arriendos, disponibilidad y retornos
├── capacitaciones  → Agendamiento y asignación de técnicos
├── documentos      → Órdenes de compra, guías de despacho y facturas
├── indicadores     → Panel de indicadores y alertas
└── common          → Excepciones, auditoría y utilidades compartidas
```

Cada paquete de dominio contiene sus propias clases `entity`, `repository`, `service`, `controller` y `dto`, de modo que la funcionalidad queda agrupada por área de negocio y no por tipo técnico.

### Decisiones de diseño

1. **El equipo es la entidad central.** Cada unidad física corresponde a un registro propio identificado por número de serie, y no a una cantidad dentro de una categoría. Es la decisión que hace posible la trazabilidad.
2. **El estado del equipo se deriva de sus movimientos.** Todo cambio de ubicación o de situación genera un registro de movimiento, de modo que el historial es reconstruible y auditable.
3. **La disponibilidad es una consulta calculada**, no un campo almacenado: se determina a partir del estado del equipo y de los arriendos vigentes, evitando inconsistencias.
4. **Las operaciones que alteran el estado de un equipo son transaccionales** (`@Transactional` en la capa de servicio), de modo que un arriendo nunca queda registrado sin que el equipo cambie de estado, ni viceversa.
5. **Los documentos se vinculan a la operación**, y a través de ella al equipo, permitiendo reconstruir el historial documental de cualquier activo.

### Alcance del producto mínimo viable

**Incluido:** control de acceso por rol · inventario por número de serie · bodegas y traslados · disponibilidad consolidada · ventas · arriendos con control de retorno · capacitaciones · documentos adjuntos · panel de indicadores.

**Fuera de alcance (trabajo futuro):** integración con el SII y emisión de documentos tributarios electrónicos · cruce automático entre orden de compra, guía y factura · aplicación móvil nativa · módulo de calibración certificada · integración con software contable.

---

## 7. Estado del proyecto

✅ **Terminado.** Fase 3 (semanas 16 a 18): cierre, documentación final y defensa.

- **Alcance:** las 30 historias del Product Backlog (105 PF en 9 épicas) están implementadas e
  integradas en `main`, en cinco sprints.
- **Pruebas:** 219 pruebas automatizadas sin fallas, 18 de ellas de integración contra PostgreSQL 16
  (Testcontainers), y 84,6 % de cobertura en la capa de servicios. Los 14 casos funcionales se
  cumplen; de los 16 no funcionales se cumplen 12, dos en parte y dos quedan pendientes de una prueba
  con personas ajenas al proyecto ([`docs/12-matriz-pruebas.md`](docs/12-matriz-pruebas.md)).
- **Implantación:** Docker Compose levanta la base y la aplicación con un solo comando
  ([`maquinasVirtuales/`](maquinasVirtuales/README.md)), con datos de demostración de seis meses de
  operación.
- **Trabajo futuro:** desplegar el mismo Compose en un servidor en la nube con HTTPS y validar el
  sistema con usuarios de la empresa.

### Dónde está cada cosa

| Dónde | Qué hay |
|---|---|
| `Fase 1/`, `Fase 2/`, `Fase 3/` | Evidencias de cada fase según la guía del docente; los documentos ágiles de la Fase 2 están en `Fase 2/Evidencias Proyecto (version Agil)/` y la presentación final, en `Fase 3/Evidencias Grupales/` |
| `src/` | Código fuente (`src/main`) y pruebas automatizadas (`src/test`) |
| `maquinasVirtuales/` | Configuración de Docker: `docker-compose.yml`, `Dockerfile` y `.env.example` (D28 y D29) |
| `Demo/` | Videos de demostración del sistema, de `Demo_v2` a `Demo_v5` (con subtítulos en `Demo_v5.srt`) |
| `LICENSE` | Licencia del proyecto: GNU GPL v3 |
| `docs/` | Documentación técnica que respalda los entregables: modelo de datos, arquitectura, convenciones, decisiones (D01 a D29), casos de prueba y su matriz |
| `docs/actas/` | Actas de control de avance; las de las semanas 7, 9, 11 y 13 son las retrospectivas entregadas |
| `docs/sprints/` | Sprint Backlog y retrospectiva de cada sprint |
| `docs/diagramas/` | Diagramas UML en PlantUML |
| `docs/evidencias/` | Capturas del sistema funcionando y mediciones, de la semana 8 a la 14 |
| `docs/demo/` | Datos de demostración y el script que los carga |
| `docs/ESTADO.md` | Qué está terminado, en curso y pendiente |

---

## Licencia

Mira se distribuye bajo la licencia GNU General Public License v3.0. El texto completo está en
[`LICENSE`](LICENSE).
