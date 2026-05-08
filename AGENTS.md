# AGENTS.md

Este repositorio mantiene una dockerización de `rawfilejson/awesome-osint-arsenal` sobre `kalilinux/kali-rolling`. Cualquier agente o mantenedor debe preservar el diseño de perfiles y la separación entre instalación OSINT defensiva por defecto y herramientas ofensivas experimentales bajo opt-in explícito.

## Principios de mantenimiento

| Regla | Descripción |
|---|---|
| Perfil seguro por defecto | `INSTALL_PROFILE=core` debe seguir siendo el perfil predeterminado. |
| Full experimental | `INSTALL_PROFILE=full` puede intentar instalar herramientas amplias, pero debe tolerar fallos parciales. |
| No systemd | El contenedor no debe depender de `systemctl`; servicios como Tor se inician manualmente. |
| No secretos | No agregar API keys, credenciales, tokens ni casos reales al repositorio. |
| Uso autorizado | Mantener disclaimers y ejemplos orientados a OSINT, defensa y auditorías autorizadas. |
| Idempotencia | Los scripts deben poder ejecutarse de forma repetible tanto en build como manualmente. |

## Validación recomendada

Antes de publicar cambios, ejecuta las siguientes comprobaciones desde la raíz del repositorio. Si Docker no está disponible en el entorno, deja constancia del bloqueo y valida al menos sintaxis Bash y estructura.

```bash
bash -n scripts/install-tools.sh
bash -n scripts/entrypoint.sh
bash -n scripts/arsenal
bash -n scripts/healthcheck.sh
docker build --build-arg INSTALL_PROFILE=core -t osint-arsenal-docker:core .
docker run --rm -it osint-arsenal-docker:core arsenal tools
```

## Criterio de documentación

El README debe explicar con claridad cómo construir la imagen, cómo montar volúmenes, cómo iniciar la consola, cómo activar Tor y qué limitaciones existen en Docker para Wi-Fi, GUI, kernel, privilegios y herramientas que dependen de terceros.
