# Guía simple de uso: OSINT sobre `vtomasv` y `vtomasv.net`

Autor: **Manus AI**  
Contexto: uso autorizado sobre identificadores propios de Tom.

> **Disclaimer breve:** ejecuta esta guía solo sobre activos propios o autorizados. El objetivo es recolectar información pública, ordenar evidencias y detectar exposición. Evita acciones intrusivas, explotación, fuerza bruta, evasión, phishing o acceso a sistemas sin permiso.

## 1. Preparar el entorno

Primero clona o entra al repositorio `osint-arsenal-docker` y construye la imagen base. El perfil recomendado es `core`, porque instala herramientas OSINT y de reconocimiento defensivo sin intentar instalar todo el arsenal experimental.

```bash
git clone https://github.com/vtomasv/osint-arsenal-docker.git
cd osint-arsenal-docker

docker build --build-arg INSTALL_PROFILE=core -t osint-arsenal-docker:core .
```

Luego inicia el contenedor con carpetas persistentes para no perder resultados.

```bash
docker run --rm -it \
  -v "$PWD/workspace:/workspace" \
  -v "$PWD/cases:/cases" \
  -v "$PWD/loot:/loot" \
  osint-arsenal-docker:core
```

Dentro del contenedor deberías ver la consola cinematográfica. Si quieres revisar comandos rápidos, ejecuta:

```bash
arsenal
arsenal tools
arsenal paths
```

## 2. Crear un caso de investigación

Crea un caso para separar resultados del username y del dominio. Esto ayuda a mantener trazabilidad y evita mezclar evidencias.

```bash
arsenal cases vtomasv-self-osint
cd /cases/vtomasv-self-osint
```

Si el comando `arsenal cases` no está disponible por alguna razón, crea la estructura manualmente:

```bash
mkdir -p /cases/vtomasv-self-osint/{raw,processed,reports,notes,evidence}
cd /cases/vtomasv-self-osint
```

Registra el alcance autorizado.

```bash
cat > notes/scope.md <<'EOF'
# Alcance autorizado

Investigación OSINT propia sobre:

- Username: vtomasv
- Dominio: vtomasv.net

Objetivo: identificar exposición pública, perfiles asociados, subdominios, metadatos, tecnologías visibles y posibles riesgos defensivos.

Restricciones: no explotación, no fuerza bruta, no phishing, no acceso sin autorización, no pruebas destructivas.
EOF
```

## 3. Rastrear el nombre de usuario `vtomasv`

Empieza con herramientas pasivas que buscan coincidencias públicas del username en plataformas abiertas. Guarda siempre la salida en `raw/` para poder revisar después. Se recomienda usar `sherlock` como primera pasada y `username-scan` como segunda fuente basada en el dataset de WhatsMyName; esta alternativa reemplaza a `maigret`, que puede fallar en Kali por conflictos de `pip` con paquetes Python administrados por Debian.

| Objetivo | Comando | Salida sugerida |
|---|---|---|
| Buscar perfiles por username | `sherlock vtomasv` | `raw/sherlock-vtomasv.txt` |
| Buscar perfiles ampliados con dataset WhatsMyName | `username-scan vtomasv --limit 250` | `raw/username-scan-vtomasv.md` |
| Revisar herramientas disponibles | `arsenal tools` | `raw/arsenal-tools.txt` |

Ejecuta:

```bash
sherlock vtomasv | tee raw/sherlock-vtomasv.txt
username-scan vtomasv --limit 250 | tee raw/username-scan-vtomasv.md
arsenal tools | tee raw/arsenal-tools.txt
```

Después crea un resumen manual de hallazgos confirmados. No des por válido todo resultado automáticamente; muchas herramientas devuelven falsos positivos por redirecciones, páginas genéricas o usernames reservados.

```bash
cat > processed/username-findings.md <<'EOF'
# Hallazgos del username vtomasv

| Plataforma | URL | Estado | Nota |
|---|---|---|---|
| Pendiente | Pendiente | Pendiente | Verificar manualmente antes de reportar. |
EOF
```

## 4. Revisar exposición de correos si tienes correos propios

Si quieres revisar exposición de correos asociados a tu identidad, reemplaza `tu-correo@example.com` por un correo tuyo. No uses correos de terceros.

```bash
holehe tu-correo@example.com | tee raw/holehe-correo.txt
h8mail -t tu-correo@example.com | tee raw/h8mail-correo.txt
```

Si no quieres investigar correos, omite este paso.

## 5. Rastrear el dominio `vtomasv.net`

Para el dominio, parte con recolección pasiva y enumeración liviana. Estos comandos están orientados a identificar tecnologías, subdominios públicos, rutas históricas y metadatos expuestos.

| Objetivo | Comando | Salida sugerida |
|---|---|---|
| Información DNS básica | `dig vtomasv.net any` | `raw/dig-any-vtomasv.net.txt` |
| Registros DNS específicos | `dig A/AAAA/MX/TXT/NS` | `raw/dns-records-vtomasv.net.txt` |
| WHOIS | `whois vtomasv.net` | `raw/whois-vtomasv.net.txt` |
| Tecnologías web visibles | `whatweb https://vtomasv.net` | `raw/whatweb-vtomasv.net.txt` |
| Subdominios pasivos | `subfinder -d vtomasv.net` | `raw/subfinder-vtomasv.net.txt` |
| URLs históricas públicas | `waybackurls vtomasv.net` | `raw/waybackurls-vtomasv.net.txt` |

Ejecuta:

```bash
{
  echo "## A"; dig vtomasv.net A +short;
  echo "## AAAA"; dig vtomasv.net AAAA +short;
  echo "## MX"; dig vtomasv.net MX +short;
  echo "## TXT"; dig vtomasv.net TXT +short;
  echo "## NS"; dig vtomasv.net NS +short;
} | tee raw/dns-records-vtomasv.net.txt

whois vtomasv.net | tee raw/whois-vtomasv.net.txt
whatweb https://vtomasv.net | tee raw/whatweb-vtomasv.net.txt
subfinder -d vtomasv.net -silent | tee raw/subfinder-vtomasv.net.txt
waybackurls vtomasv.net | tee raw/waybackurls-vtomasv.net.txt
```

Si quieres comprobar qué subdominios responden por HTTP/HTTPS, usa `httpx` sobre el resultado de `subfinder`.

```bash
cat raw/subfinder-vtomasv.net.txt | httpx -silent -title -tech-detect -status-code | tee processed/httpx-subdomains-vtomasv.net.txt
```

## 6. Revisión web no intrusiva del sitio

Puedes hacer una revisión básica del sitio sin explotación. Esto ayuda a ver headers, título, tecnologías y rutas públicas.

```bash
curl -I https://vtomasv.net | tee raw/headers-vtomasv.net.txt
whatweb -v https://vtomasv.net | tee raw/whatweb-vtomasv.net-verbose.txt
```

Si tienes autorización sobre tu propio sitio y quieres un escaneo web defensivo de baja intensidad, puedes usar `nikto`. Úsalo con prudencia porque genera tráfico activo.

```bash
nikto -h https://vtomasv.net -output raw/nikto-vtomasv.net.txt
```

## 7. Analizar URLs históricas

Las URLs históricas pueden revelar rutas antiguas, archivos, endpoints o parámetros. Empieza normalizando y ordenando.

```bash
cat raw/waybackurls-vtomasv.net.txt \
  | sort -u \
  | tee processed/urls-historicas-vtomasv.net.txt

cat processed/urls-historicas-vtomasv.net.txt \
  | grep -Ei '\.(pdf|doc|docx|xls|xlsx|ppt|pptx|zip|tar|gz|7z|sql|bak|old|env)(\?|$)' \
  | tee processed/archivos-interes-vtomasv.net.txt

cat processed/urls-historicas-vtomasv.net.txt \
  | grep -Ei '(token|key|apikey|secret|password|passwd|pwd|auth|login|admin)' \
  | tee processed/patrones-sensibles-vtomasv.net.txt
```

Interpreta estos resultados con cuidado. Una coincidencia por palabra clave no significa necesariamente una exposición real.

## 8. Generar un reporte corto

Cuando termines, crea un reporte simple con resumen, hallazgos confirmados y acciones recomendadas.

```bash
cat > reports/reporte-vtomasv-osint.md <<'EOF'
# Reporte OSINT defensivo: vtomasv / vtomasv.net

## Alcance

- Username: vtomasv
- Dominio: vtomasv.net
- Tipo de revisión: OSINT defensivo sobre activos propios.

## Hallazgos confirmados

| ID | Hallazgo | Evidencia | Riesgo | Recomendación |
|---|---|---|---|---|
| 1 | Pendiente | Pendiente | Pendiente | Pendiente |

## Hallazgos descartados o falsos positivos

| Fuente | Motivo de descarte |
|---|---|
| Pendiente | Pendiente |

## Acciones recomendadas

1. Revisar perfiles asociados al username y cerrar cuentas no usadas.
2. Verificar que DNS, TXT y registros públicos no expongan información innecesaria.
3. Revisar URLs históricas con documentos o backups antiguos.
4. Confirmar headers de seguridad del sitio web.
5. Guardar evidencias y repetir revisión periódicamente.
EOF
```

## 9. Checklist final

| Control | Estado esperado |
|---|---|
| Caso creado en `/cases/vtomasv-self-osint` | Completo |
| Salidas crudas guardadas en `raw/` | Completo |
| Resultados deduplicados en `processed/` | Completo |
| Hallazgos confirmados manualmente | Completo antes de reportar |
| Reporte final en `reports/` | Completo |

## 10. Comandos resumidos

Si quieres una ejecución rápida, usa este bloque dentro del contenedor:

```bash
arsenal cases vtomasv-self-osint || mkdir -p /cases/vtomasv-self-osint/{raw,processed,reports,notes,evidence}
cd /cases/vtomasv-self-osint

sherlock vtomasv | tee raw/sherlock-vtomasv.txt
username-scan vtomasv --limit 250 | tee raw/username-scan-vtomasv.md

{
  echo "## A"; dig vtomasv.net A +short;
  echo "## AAAA"; dig vtomasv.net AAAA +short;
  echo "## MX"; dig vtomasv.net MX +short;
  echo "## TXT"; dig vtomasv.net TXT +short;
  echo "## NS"; dig vtomasv.net NS +short;
} | tee raw/dns-records-vtomasv.net.txt

whois vtomasv.net | tee raw/whois-vtomasv.net.txt
whatweb https://vtomasv.net | tee raw/whatweb-vtomasv.net.txt
subfinder -d vtomasv.net -silent | tee raw/subfinder-vtomasv.net.txt
waybackurls vtomasv.net | sort -u | tee processed/urls-historicas-vtomasv.net.txt
cat raw/subfinder-vtomasv.net.txt | httpx -silent -title -tech-detect -status-code | tee processed/httpx-subdomains-vtomasv.net.txt
curl -I https://vtomasv.net | tee raw/headers-vtomasv.net.txt
```

## Referencias

[^1]: [Repositorio OSINT Arsenal Docker](https://github.com/vtomasv/osint-arsenal-docker).
[^2]: [Repositorio fuente rawfilejson/awesome-osint-arsenal](https://github.com/rawfilejson/awesome-osint-arsenal).
[^3]: [Kali Linux — Official Kali Linux Docker Images](https://www.kali.org/docs/containers/official-kalilinux-docker-images/).
[^4]: [WhatsMyName — WebBreacher/WhatsMyName](https://github.com/WebBreacher/WhatsMyName).
