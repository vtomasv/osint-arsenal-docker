# OSINT Arsenal Docker

**OSINT Arsenal Docker** es una dockerización de [`rawfilejson/awesome-osint-arsenal`](https://github.com/rawfilejson/awesome-osint-arsenal) orientada a construir una estación de trabajo reproducible para investigación OSINT, reconocimiento defensivo, análisis forense ligero y auditorías autorizadas. El proyecto utiliza `kalilinux/kali-rolling` como sistema operativo base porque Kali mantiene imágenes Docker oficiales y recomienda esa variante como la imagen principal para seguir el repositorio `kali-rolling` continuamente actualizado.[^1]

> **Nota legal general para Chile:** este entorno es exclusivamente para investigación OSINT, análisis defensivo, auditorías autorizadas, educación y seguridad legítima. En Chile, la Ley 21.459 establece normas sobre delitos informáticos e incluye conductas como acceso ilícito, interceptación ilícita, ataque a la integridad de sistemas o datos, falsificación informática, receptación de datos, fraude informático y abuso de dispositivos.[^2] Este README no constituye asesoría legal. Usa las herramientas solo con autorización expresa, alcance definido y registro de evidencias.

## Objetivo del repositorio

El objetivo es entregar una imagen Docker basada en Kali que permita entrar a una consola visual, mantener un workspace persistente y disponer de un instalador por perfiles. El perfil `core` se mantiene como opción predeterminada para OSINT, recon y análisis defensivo. El perfil `full` es opcional, más amplio y experimental, porque intenta instalar herramientas ofensivas, Wi-Fi, phishing, frameworks de explotación y repositorios que pueden fallar por cambios externos, dependencias obsoletas o restricciones propias de contenedores.

| Elemento | Decisión técnica | Motivo |
|---|---|---|
| Sistema operativo base | `kalilinux/kali-rolling` | Kali publica imágenes Docker oficiales; `kali-rolling` es la variante principal recomendada por Kali para contenedores actualizados.[^1] |
| Perfil por defecto | `core` | Reduce superficie de riesgo, evita instalaciones excesivamente frágiles y prioriza OSINT/recon/forense. |
| Perfil opcional | `full` | Permite intentar instalar el arsenal más amplio bajo opt-in explícito. |
| Consola de entrada | Bash cinematográfico con comando `arsenal` | Mantiene reproducibilidad, colores, banner, rutas, alias y un menú de operación simple. |
| Persistencia | Volúmenes en `/workspace`, `/cases` y `/loot` | Separa datos de trabajo, casos y evidencias de la capa inmutable de la imagen. |

## Estructura del proyecto

```text
.
├── Dockerfile
├── docker-compose.yml
├── scripts/
│   ├── install-tools.sh
│   ├── entrypoint.sh
│   ├── arsenal
│   └── healthcheck.sh
├── config/
│   └── bashrc
├── docs/
│   ├── docker_architecture.md
│   ├── source_analysis.md
│   └── validation.md
├── workspace/
├── cases/
├── loot/
├── AGENTS.md
└── LICENSE
```

## Construcción rápida

Docker permite empaquetar software en imágenes y ejecutar contenedores reproducibles sobre un entorno aislado a nivel de sistema operativo.[^3] Desde la raíz del repositorio, construye la imagen `core` con el siguiente comando:

```bash
docker build --build-arg INSTALL_PROFILE=core -t osint-arsenal-docker:core .
```

Para entrar a la consola interactiva:

```bash
docker run --rm -it \
  -v "$PWD/workspace:/workspace" \
  -v "$PWD/cases:/cases" \
  -v "$PWD/loot:/loot" \
  osint-arsenal-docker:core
```

También puedes ejecutar directamente la consola de ayuda:

```bash
docker run --rm -it osint-arsenal-docker:core arsenal
```

## Uso con Docker Compose

El archivo `docker-compose.yml` entrega una entrada cómoda para desarrollo local. Por defecto construye el perfil `core`.

```bash
docker compose build
docker compose run --rm osint-arsenal
```

Para construir el perfil amplio y experimental:

```bash
INSTALL_PROFILE=full docker compose build
INSTALL_PROFILE=full docker compose run --rm osint-arsenal
```

## Perfiles de instalación

El instalador `scripts/install-tools.sh` acepta `core`, `full` o `none`. El perfil `none` existe para depuración de la base y no instala el arsenal.

| Perfil | Propósito | Ejemplo de build | Recomendación |
|---|---|---|---|
| `core` | OSINT, recon, análisis forense ligero y herramientas defensivas. | `docker build --build-arg INSTALL_PROFILE=core -t osint-arsenal-docker:core .` | Usar como estándar. |
| `full` | Intento amplio de instalar herramientas adicionales ofensivas, Wi-Fi, phishing, explotación y repositorios históricos. | `docker build --build-arg INSTALL_PROFILE=full -t osint-arsenal-docker:full .` | Usar solo en laboratorios autorizados. |
| `none` | Imagen base con runtime y consola mínima. | `docker build --build-arg INSTALL_PROFILE=none -t osint-arsenal-docker:none .` | Útil para debugging. |

El instalador es tolerante a fallos parciales. Esto es intencional porque muchos proyectos OSINT cambian de nombre, rompen dependencias, abandonan `requirements.txt`, migran de lenguaje o dejan de publicar releases. Al final de la build se imprime un resumen y queda un log en `/var/log/osint-arsenal-docker-build.log`.

## Herramientas incluidas en el perfil `core`

El perfil `core` combina paquetes APT de Kali, utilidades Python, herramientas Go modernas y repositorios clonados bajo `/opt/osint-arsenal`. La selección busca equilibrar utilidad, mantenibilidad y menor riesgo operativo. Para búsqueda de usernames se evita instalar `maigret` por conflictos frecuentes entre `pip` y paquetes Python administrados por Debian/Kali; en su lugar se incluye `username-scan`, una utilidad local basada en el dataset público de WhatsMyName.

| Categoría | Herramientas representativas |
|---|---|
| Reconocimiento de red y web | `nmap`, `masscan`, `whatweb`, `nikto`, `gobuster`, `ffuf`, `feroxbuster`, `wfuzz`, `sqlmap` |
| OSINT de dominios e identidades | `theHarvester`, `recon-ng`, `spiderfoot`, `sherlock`, `username-scan`, `holehe`, `h8mail`, `socialscan` |
| ProjectDiscovery y Go tooling | `subfinder`, `httpx`, `nuclei`, `katana`, `dnsx`, `naabu`, `waybackurls`, `unfurl`, `anew` |
| Forense y metadatos | `exiftool`, `exiv2`, `binwalk`, `foremost`, `bulk-extractor`, `scalpel`, `steghide`, `stegseek` |
| Privacidad y enroutamiento | `tor`, `proxychains4`, `torsocks` |
| Repositorios clonados | `SecLists`, `Photon`, `LinkFinder`, `FinalRecon`, `EyeWitness`, `EmailAnalyzer`, `WhatMail` |

## Consola cinematográfica `arsenal`

Al iniciar el contenedor se ejecuta una consola Bash visual con banner, disclaimer legal, rutas útiles, alias y prompt de estilo cinematográfico. El comando principal es `arsenal`.

```bash
arsenal                 # Muestra intro, disclaimer y comandos rápidos.
arsenal tools           # Revisa disponibilidad de herramientas clave.
arsenal paths           # Muestra rutas y repositorios clonados.
arsenal tor             # Intenta iniciar Tor sin systemd.
arsenal cases           # Crea una estructura de caso en /cases.
```

El entorno define alias prácticos como `home`, `cases`, `loot`, `tools`, `tor-start`, `arsenal-tools` y `arsenal-paths`. El historial se guarda en `/workspace/.bash_history` para que pueda persistir cuando montas el volumen local.

## Flujo recomendado de operación

Antes de ejecutar herramientas activas, define autorización, alcance, fuente de datos, límites técnicos y registro de evidencias. La operación responsable debe diferenciar entre consulta pasiva de fuentes públicas, enumeración de infraestructura autorizada y pruebas activas que pueden afectar sistemas.

| Paso | Acción recomendada | Salida esperada |
|---|---|---|
| 1 | Crear caso con `arsenal cases nombre-del-caso`. | Carpetas `raw`, `processed`, `reports`, `notes` y `evidence`. |
| 2 | Guardar alcance y autorización en `/cases/<caso>/notes`. | Trazabilidad mínima del trabajo. |
| 3 | Ejecutar recolección pasiva y documentar fuentes. | Evidencias en `/cases/<caso>/raw`. |
| 4 | Procesar hallazgos y deduplicar. | Resultados normalizados en `/cases/<caso>/processed`. |
| 5 | Generar reporte técnico. | Informe en `/cases/<caso>/reports`. |

## Ejemplos de uso autorizado

Los siguientes ejemplos son genéricos y deben ejecutarse únicamente sobre objetivos propios, laboratorios o sistemas donde exista autorización expresa.

```bash
# Buscar usuarios en fuentes públicas
sherlock username
username-scan username --limit 150 | tee username-scan.md

# Analizar exposición de correos
holehe persona@example.com
h8mail -t persona@example.com

# Recon pasivo/autorizado de dominio
theHarvester -d example.com -b all
subfinder -d example.com | tee /workspace/subdomains.txt

# Análisis de metadatos
exiftool /workspace/archivo.jpg

# Revisión de disponibilidad de herramientas
arsenal tools
```

## Limitaciones de Docker para seguridad ofensiva

Un contenedor no equivale a una máquina virtual completa. Algunas herramientas del arsenal original pueden requerir privilegios elevados, acceso directo a hardware, interfaces Wi-Fi en modo monitor, systemd, kernel modules, GUI, bases de datos persistentes o servicios externos. Kali también advierte que sus imágenes Docker oficiales no incluyen el metapaquete “default” por defecto, por lo que cada imagen debe instalar explícitamente las herramientas requeridas.[^1]

| Limitación | Impacto | Alternativa |
|---|---|---|
| Wi-Fi/monitor mode | Herramientas como `aircrack-ng`, `kismet` o `wifite` pueden requerir hardware físico y privilegios especiales. | Usar VM o host dedicado con adaptador autorizado. |
| systemd | Docker no ejecuta systemd por defecto. | Usar servicios manuales, por ejemplo `arsenal tor`. |
| GUI | Herramientas gráficas pueden no abrir sin X11/Wayland configurado. | Usar versiones CLI o contenedor con display explícito. |
| Kernel/network privileges | Algunas pruebas activas requieren `--cap-add`, `--net=host` o `--privileged`. | Activar solo en laboratorio autorizado. |
| Dependencias externas | Repositorios antiguos pueden fallar. | Revisar log de build y actualizar herramienta puntual. |

## Modo privilegiado para laboratorios autorizados

No se recomienda iniciar contenedores privilegiados por defecto. Si necesitas pruebas de red en un laboratorio controlado, usa privilegios mínimos y registra la justificación.

```bash
docker run --rm -it \
  --cap-add=NET_ADMIN \
  --cap-add=NET_RAW \
  --net=host \
  -v "$PWD/workspace:/workspace" \
  -v "$PWD/cases:/cases" \
  -v "$PWD/loot:/loot" \
  osint-arsenal-docker:core
```

Para herramientas Wi-Fi o bajo nivel, normalmente será más estable usar una máquina virtual Kali o un host dedicado que un contenedor.

## Actualización del arsenal

Para reconstruir con versiones recientes de paquetes y repositorios:

```bash
docker build --no-cache --build-arg INSTALL_PROFILE=core -t osint-arsenal-docker:core .
```

Dentro del contenedor puedes actualizar plantillas de Nuclei cuando corresponda:

```bash
nuclei -update-templates
```

## Validación realizada

En el entorno de desarrollo se validó sintaxis Bash y estructura del repositorio. La build real no pudo ejecutarse en el sandbox porque no existe un motor de contenedores disponible. Los comandos recomendados de validación quedan documentados en [`docs/validation.md`](docs/validation.md).

| Validación | Estado |
|---|---:|
| `bash -n scripts/install-tools.sh` | OK |
| `bash -n scripts/entrypoint.sh` | OK |
| `bash -n scripts/arsenal` | OK |
| `bash -n scripts/healthcheck.sh` | OK |
| Build local con Docker | Bloqueada por ausencia de motor Docker/Podman/Buildah en sandbox |

## Seguridad, ética y cumplimiento

Este repositorio debe usarse con autorización explícita, propósito legítimo y alcance documentado. No subas credenciales, datos personales, evidencias sensibles ni resultados de investigaciones reales al repositorio. Los directorios `workspace`, `cases` y `loot` están pensados para montaje local y se ignoran por defecto salvo archivos `.gitkeep`.

> Si no tienes permiso para consultar, enumerar, probar o analizar un sistema, no uses este entorno contra ese sistema. La separación técnica en Docker no elimina responsabilidades legales, contractuales ni éticas.

## Referencias

[^1]: [Kali Linux — Official Kali Linux Docker Images](https://www.kali.org/docs/containers/official-kalilinux-docker-images/).
[^2]: [Biblioteca del Congreso Nacional de Chile — Ley 21.459](https://www.bcn.cl/leychile/navegar?idNorma=1177743).
[^3]: [Docker Documentation — Building and packaging applications](https://docs.docker.com/build/building/packaging/).
[^4]: [Repositorio fuente — rawfilejson/awesome-osint-arsenal](https://github.com/rawfilejson/awesome-osint-arsenal).
