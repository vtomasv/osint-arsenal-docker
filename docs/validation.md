# Reporte de validación

## Resultado

La implementación fue validada a nivel de sintaxis Bash, estructura mínima del repositorio y preparación de archivos ejecutables. El sandbox actual no incluye motor de contenedores (`docker`, `podman`, `nerdctl` o `buildah`), por lo que la build local real de la imagen no pudo ejecutarse dentro de este entorno.

| Validación | Estado | Evidencia |
|---|---:|---|
| `bash -n scripts/install-tools.sh` | OK | Sintaxis corregida y verificada. |
| `bash -n scripts/entrypoint.sh` | OK | Sin errores de sintaxis. |
| `bash -n scripts/arsenal` | OK | Sin errores de sintaxis. |
| `bash -n scripts/healthcheck.sh` | OK | Sin errores de sintaxis. |
| Estructura mínima | OK | `Dockerfile`, `docker-compose.yml`, `AGENTS.md` y scripts presentes. |
| Build Docker local | Bloqueada | El sandbox no tiene `docker`, `podman`, `nerdctl` ni `buildah`. |

## Comandos de validación ejecutados

```bash
cd /home/ubuntu/osint-arsenal-docker
bash -n scripts/install-tools.sh
bash -n scripts/entrypoint.sh
bash -n scripts/arsenal
bash -n scripts/healthcheck.sh
docker --version || echo 'Docker no disponible'
(command -v podman && podman --version) || \
(command -v nerdctl && nerdctl --version) || \
(command -v buildah && buildah --version) || \
echo 'Sin motor de contenedores disponible para build local en el sandbox.'
```

## Comandos recomendados para validación en una máquina con Docker

```bash
docker build --build-arg INSTALL_PROFILE=core -t osint-arsenal-docker:core .
docker run --rm -it osint-arsenal-docker:core arsenal tools
docker run --rm -it -v "$PWD/workspace:/workspace" -v "$PWD/cases:/cases" -v "$PWD/loot:/loot" osint-arsenal-docker:core
```

Para el perfil amplio y experimental:

```bash
docker build --build-arg INSTALL_PROFILE=full -t osint-arsenal-docker:full .
```

## Actualización: sustitución de Maigret por `username-scan`

Se retiró `maigret` del perfil `core` porque su instalación mediante `pip` puede fallar en Kali/Debian al intentar modificar paquetes Python administrados por el sistema, como `networkx`, que no siempre incluyen metadatos `RECORD` compatibles con desinstalación desde `pip`.

La alternativa incorporada es `username-scan`, una herramienta local incluida en `scripts/username-scan` que usa únicamente librerías estándar de Python y el dataset clonado de `WebBreacher/WhatsMyName` en `/opt/osint-arsenal/WhatsMyName/wmn-data.json`. Esta sustitución evita el conflicto de dependencias observado y mantiene una segunda fuente de enumeración de usernames complementaria a `sherlock`.

Validaciones ejecutadas localmente después del cambio:

```bash
bash -n scripts/install-tools.sh
bash -n scripts/arsenal
bash -n scripts/entrypoint.sh
bash -n scripts/healthcheck.sh
python3 -m py_compile scripts/username-scan
python3 scripts/username-scan --help
```

También se verificó que no queden comandos recomendados de `maigret` en `README.md`, `docs/` ni `scripts/arsenal`.
