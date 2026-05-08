# Diseño de arquitectura para `osint-arsenal-docker`

## Decisiones confirmadas

El proyecto se implementará como una dockerización pública del repositorio `rawfilejson/awesome-osint-arsenal`, usando `kalilinux/kali-rolling` como base por compatibilidad con el instalador original y con el ecosistema de herramientas de seguridad y OSINT de Kali.

| Decisión | Resultado |
|---|---|
| Nombre del repositorio | `osint-arsenal-docker` |
| Visibilidad | Público |
| Imagen base | `kalilinux/kali-rolling` |
| Perfil por defecto | `core` |
| Perfil opcional | `full` |
| Consola | Bash visual/cinemática con comando `arsenal` |
| Chile | Solo disclaimer legal general, sin agregar sitios o fuentes chilenas específicas |

## Componentes del repositorio

| Ruta | Propósito |
|---|---|
| `Dockerfile` | Construye la imagen Kali OSINT con perfiles de instalación. |
| `scripts/install-tools.sh` | Instalador no interactivo e idempotente, adaptado a Docker. |
| `scripts/entrypoint.sh` | Punto de entrada que prepara entorno, rutas y consola. |
| `scripts/arsenal` | Menú cinematográfico, ayuda operacional y quick-start. |
| `scripts/healthcheck.sh` | Validación ligera de herramientas base disponibles. |
| `config/bashrc` | Prompt Bash visual y alias útiles. |
| `README.md` | Documentación de build, ejecución, perfiles, disclaimer y troubleshooting. |
| `AGENTS.md` | Guía operativa para futuros agentes o mantenedores. |
| `.dockerignore`, `.gitignore` | Control de contexto y artefactos locales. |

## Perfil `core`

El perfil `core` instalará utilidades OSINT, recon, DNS, web recon y forense razonables para una imagen Docker reproducible. Evitará por defecto herramientas de phishing, RAT, Wi-Fi que requieran hardware, servicios `systemd`, interfaces GUI pesadas o flujos claramente ofensivos que puedan hacer inestable la build.

## Perfil `full`

El perfil `full` intentará instalar el conjunto más amplio del instalador original, manteniendo la ejecución no interactiva. Se documentará como perfil experimental y de uso autorizado. El instalador deberá tolerar fallos parciales porque algunos paquetes o repositorios externos pueden cambiar, desaparecer o requerir interacción.

## Consola

El contenedor abrirá en `/workspace` con una consola Bash configurada. El comando `arsenal` mostrará un banner cinematográfico, disclaimer legal chileno general, estado de herramientas, rutas importantes y comandos rápidos como `sherlock`, `username-scan`, `theHarvester`, `subfinder`, `nuclei`, `amass`, `recon-ng` y `spiderfoot` cuando estén disponibles. `username-scan` usa el dataset local de WhatsMyName para evitar conflictos de instalación de Maigret en entornos Kali/Debian.

## Consideraciones Docker

La imagen no dependerá de `systemd`. Tor se podrá iniciar manualmente desde la consola cuando sea necesario. El uso de herramientas que requieran red avanzada, interfaces inalámbricas o capacidades especiales deberá ejecutarse con flags Docker explícitos, documentando que `--network host`, `--cap-add`, dispositivos o volúmenes son decisiones del operador y no valores por defecto.
