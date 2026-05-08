# Análisis inicial del repositorio fuente

Repositorio fuente: https://github.com/rawfilejson/awesome-osint-arsenal

El repositorio contiene un README extenso con una colección OSINT orientada a Kali Linux, un archivo `install_osint_arsenal.sh`, licencia MIT y recursos gráficos. El README presenta el proyecto como un arsenal OSINT con más de 1100 herramientas y más de 50 categorías, aunque el instalador automatizado instala un subconjunto de herramientas de sistema, paquetes Python, binarios Go, gems Ruby y repositorios clonados bajo `/opt/osint-arsenal`.

El instalador original fue escrito para Kali Linux y espera ejecución interactiva con privilegios root. Hace `apt-get update` y `apt-get upgrade`, instala paquetes mediante APT, usa `pip3 --break-system-packages`, compila/instala herramientas Go con `go install`, instala la gem `wpscan`, clona múltiples repositorios GitHub y ejecuta pasos especiales como Metasploit, PhoneInfoga, AnonSurf, actualización de templates de Nuclei y servicios Tor mediante `systemctl`.

Categorías visibles en el README incluyen usuario y redes sociales, email OSINT, teléfono, dominios e IP, geolocalización, imagen y video, reconocimiento facial, monitoreo social, brechas y filtraciones, dark web, credenciales, privacidad, web application OSINT, ingeniería social, explotación autorizada, red/wireless, móvil, IA, inteligencia financiera/corporativa, registros públicos, metadata/forense, cámaras IP, dorking, APIs, extensiones y recursos de aprendizaje.

Riesgos técnicos para Docker: el script usa interacción `read`, servicios `systemctl`, paquetes potencialmente no disponibles en cada snapshot de Kali, herramientas GUI como Wireshark/Burp/Maltego, dependencias pesadas como deepface/face_recognition, herramientas que requieren kernel/capacidades especiales, y herramientas de phishing/RAT/explotación que conviene aislar por perfiles y documentar solo para uso autorizado.

Decisión preliminar: usar `kalilinux/kali-rolling` como imagen base por compatibilidad con el instalador original. Crear un instalador Docker no interactivo, idempotente, con variables de build para perfiles `core`, `full` y `unsafe/legacy` si se confirma. Crear un entrypoint de consola que muestre comandos útiles, rutas, advertencias legales y arranque opcional de Tor sin depender de systemd.
