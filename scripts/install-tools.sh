#!/usr/bin/env bash
set -Eeuo pipefail

PROFILE="${1:-core}"
OSINT_HOME="${OSINT_HOME:-/opt/osint-arsenal}"
GOPATH="${GOPATH:-/opt/go}"
LOG_FILE="/var/log/osint-arsenal-docker-build.log"
export DEBIAN_FRONTEND=noninteractive
export PIP_BREAK_SYSTEM_PACKAGES=1
export GO111MODULE=on
export GOPATH
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${GOPATH}/bin:${OSINT_HOME}/bin:${PATH:-}"

mkdir -p "${OSINT_HOME}" "${GOPATH}/bin" /var/log
exec > >(tee -a "${LOG_FILE}") 2>&1

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'; BOLD='\033[1m'
ok() { echo -e "${GREEN}[OK]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
info() { echo -e "${CYAN}[INFO]${NC} $*"; }
fail() { echo -e "${RED}[FAIL]${NC} $*"; }

FAILED_ITEMS=()
record_fail() {
  FAILED_ITEMS+=("$*")
  warn "$*"
}

case "${PROFILE}" in
  core|full|none) ;;
  *)
    fail "Perfil inválido: ${PROFILE}. Usa core, full o none."
    exit 2
    ;;
esac

banner() {
  cat <<'EOF'

  ____  ____ ___ _   _ _____      _    ____  ____  _____ _   _    _    _
 / ___|/ ___|_ _| \ | |_   _|    / \  |  _ \/ ___|| ____| \ | |  / \  | |
 \___ \ |    | ||  \| | | |     / _ \ | |_) \___ \|  _| |  \| | / _ \ | |
  ___) | |___ | || |\  | | |    / ___ \|  _ < ___) | |___| |\  |/ ___ \| |___
 |____/ \____|___|_| \_| |_|   /_/   \_\_| \_\____/|_____|_| \_/_/   \_\_____|

  Docker build installer for authorized OSINT and security research.
EOF
}

install_apt_packages() {
  local packages=("$@")
  for pkg in "${packages[@]}"; do
    if apt-get install -y --no-install-recommends "${pkg}"; then
      ok "apt: ${pkg}"
    else
      record_fail "apt: ${pkg}"
    fi
  done
}

install_pip_packages() {
  local packages=("$@")
  python3 -m pip install --no-cache-dir --break-system-packages --upgrade pip setuptools wheel || record_fail "pip bootstrap"
  for pkg in "${packages[@]}"; do
    if python3 -m pip install --no-cache-dir --break-system-packages "${pkg}"; then
      ok "pip: ${pkg}"
    else
      record_fail "pip: ${pkg}"
    fi
  done
}

install_go_tools() {
  local tools=("$@")
  if ! command -v go >/dev/null 2>&1; then
    record_fail "go toolchain unavailable"
    return 0
  fi
  for spec in "${tools[@]}"; do
    local name
    name="$(basename "${spec%%@*}")"
    if go install "${spec}"; then
      ok "go: ${name}"
    else
      record_fail "go: ${name}"
    fi
  done
}

clone_repos() {
  local repos=("$@")
  mkdir -p "${OSINT_HOME}"
  cd "${OSINT_HOME}"
  for entry in "${repos[@]}"; do
    local name="${entry%%|*}"
    local url="${entry#*|}"
    if [[ -d "${name}/.git" ]]; then
      ok "git: ${name} already present"
      continue
    fi
    if git clone --depth=1 "${url}" "${name}"; then
      ok "git: ${name}"
    else
      record_fail "git: ${name}"
    fi
  done
}

install_repo_requirements() {
  local dirs=("$@")
  for dir in "${dirs[@]}"; do
    local req="${OSINT_HOME}/${dir}/requirements.txt"
    if [[ -f "${req}" ]]; then
      if python3 -m pip install --no-cache-dir --break-system-packages -r "${req}"; then
        ok "requirements: ${dir}"
      else
        record_fail "requirements: ${dir}"
      fi
    fi
  done
}

configure_runtime() {
  mkdir -p /workspace /loot /cases "${OSINT_HOME}/bin"
  chmod 0777 /workspace /loot /cases || true

  if [[ -f /etc/proxychains4.conf ]] && ! grep -q 'socks5 127.0.0.1 9050' /etc/proxychains4.conf; then
    printf '\nsocks5 127.0.0.1 9050\n' >> /etc/proxychains4.conf || true
  fi

  cat >/etc/osint-arsenal.profile <<EOF
export OSINT_HOME="${OSINT_HOME}"
export OSINT_PROFILE="${PROFILE}"
export GOPATH="${GOPATH}"
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${GOPATH}/bin:${OSINT_HOME}/bin"
EOF
}

APT_BASE=(
  apt-transport-https bash bash-completion ca-certificates curl wget git gnupg lsb-release
  sudo locales tzdata nano vim-tiny less jq unzip zip tar gzip file procps psmisc net-tools
  make gcc g++ build-essential pkg-config ruby ruby-dev python3 python3-pip python3-venv python3-dev
  golang-go dnsutils whois traceroute netcat-openbsd openssh-client
)

APT_CORE=(
  nmap masscan tcpdump dnsrecon fierce whatweb nikto dirb gobuster wfuzz ffuf feroxbuster
  sqlmap theharvester recon-ng spiderfoot amass nuclei subfinder tor proxychains4 torsocks
  libimage-exiftool-perl exiv2 binwalk foremost bulk-extractor scalpel steghide stegseek
  john cewl hydra hashid macchanger apktool jadx
)

PIP_CORE=(
  sherlock-project holehe h8mail socialscan osrframework shodan censys waybackpy
  dnstwist git-dumper trufflehog instaloader metagoofil mailto-analyzer
)

GO_CORE=(
  github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
  github.com/projectdiscovery/httpx/cmd/httpx@latest
  github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
  github.com/projectdiscovery/katana/cmd/katana@latest
  github.com/projectdiscovery/dnsx/cmd/dnsx@latest
  github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
  github.com/OJ/gobuster/v3@latest
  github.com/tomnomnom/waybackurls@latest
  github.com/tomnomnom/unfurl@latest
  github.com/tomnomnom/anew@latest
)

GIT_CORE=(
  "SecLists|https://github.com/danielmiessler/SecLists.git"
  "Photon|https://github.com/s0md3v/Photon.git"
  "LinkFinder|https://github.com/GerbenJavado/LinkFinder.git"
  "FinalRecon|https://github.com/thewhiteh4t/FinalRecon.git"
  "EyeWitness|https://github.com/RedSiege/EyeWitness.git"
  "theHarvester-src|https://github.com/laramies/theHarvester.git"
  "recon-ng-src|https://github.com/lanmaster53/recon-ng.git"
  "spiderfoot-src|https://github.com/smicallef/spiderfoot.git"
  "EmailAnalyzer|https://github.com/keraattin/EmailAnalyzer.git"
  "WhatMail|https://github.com/z0m31en7/WhatMail.git"
  "WhatsMyName|https://github.com/WebBreacher/WhatsMyName.git"
)

APT_FULL=(
  wireshark tshark medusa hashcat crunch aircrack-ng kismet wifite reaver hcxtools bettercap
  ettercap-common burpsuite metasploit-framework exploitdb set openvas beef-xss maltego
)

PIP_FULL=(
  blackbird-osint nexfil social-analyzer socid-extractor gitrecon ignorant sublist3r
  snscrape twayback toutatis telethon volatility3 deepface opencv-python paramspider
  frida-tools objection xeuledoc redditsfinder linkedin2username phoneinfoga
)

GO_FULL=(
  github.com/owasp-amass/amass/v4/...@master
  github.com/s-rah/onionscan@latest
  github.com/kgretzky/evilginx2@latest
  github.com/drk1wi/Modlishka@latest
)

GIT_FULL=(
  "userrecon|https://github.com/wishihab/userrecon.git"
  "MailHeaderDetective|https://github.com/akajhon/MailHeaderDetective.git"
  "Infoga|https://github.com/m4ll0k/Infoga.git"
  "IPGeoLocation|https://github.com/maldevel/IPGeoLocation.git"
  "Depix|https://github.com/beurtschipper/Depix.git"
  "Osintgram|https://github.com/Datalux/Osintgram.git"
  "TeleGram-OSINTer|https://github.com/Alb-310/TeleGram-OSINTer.git"
  "LaZagne|https://github.com/AlessandroZ/LaZagne.git"
  "Responder|https://github.com/lgandx/Responder.git"
  "OSINT-SPY|https://github.com/SharadKumar97/OSINT-SPY.git"
  "pwndb|https://github.com/coj337/pwndb.git"
  "kali-anonsurf|https://github.com/Und3rf10w/kali-anonsurf.git"
  "Anon-SMS|https://github.com/HACK3RY2J/Anon-SMS.git"
  "URLCADIZ|https://github.com/PerezMascato/URLCADIZ.git"
  "webhack|https://github.com/yan4ikyt/webhack.git"
  "zphisher|https://github.com/htr-tech/zphisher.git"
  "nexphisher|https://github.com/htr-tech/nexphisher.git"
  "Storm-Breaker|https://github.com/ultrasecurity/Storm-Breaker.git"
  "shorturl|https://github.com/htr-tech/shorturl.git"
  "SocialFish|https://github.com/UndeadSec/SocialFish.git"
  "AdvPhishing|https://github.com/Ignitetch/AdvPhishing.git"
  "commix|https://github.com/commixproject/commix.git"
  "fluxion|https://github.com/FluxionNetwork/fluxion.git"
  "bluemaho|https://github.com/pysec/bluemaho.git"
  "PhoneSploit|https://github.com/aerosol-can/PhoneSploit.git"
  "AhMyth-Android-RAT|https://github.com/AhMyth/AhMyth-Android-RAT.git"
  "msfpc|https://github.com/g0tmi1k/msfpc.git"
  "Orbit|https://github.com/s0md3v/Orbit.git"
  "fsociety|https://github.com/Manisso/fsociety.git"
  "hackingtool|https://github.com/Z4nzu/hackingtool.git"
  "lscript|https://github.com/arismelachroinos/lscript.git"
  "cupp|https://github.com/Mebus/cupp.git"
  "pagodo|https://github.com/opsdisk/pagodo.git"
  "GooFuzz|https://github.com/m3n0sd0n4ld/GooFuzz.git"
  "dorkScanner|https://github.com/madhavmehndiratta/dorkScanner.git"
  "ReconAIzer|https://github.com/hisxo/ReconAIzer.git"
  "gitrob|https://github.com/michenriksen/gitrob.git"
  "GitLeaks|https://github.com/gitleaks/gitleaks.git"
  "crosslinked|https://github.com/m8sec/CrossLinked.git"
  "osmedeus|https://github.com/j3ssie/osmedeus.git"
  "URLextractor|https://github.com/eschultze/URLextractor.git"
  "phoneinfoga-web|https://github.com/sundowndev/phoneinfoga.git"
)

banner
info "Perfil solicitado: ${PROFILE}"

if [[ "${PROFILE}" == "none" ]]; then
  info "Perfil none: solo se configura runtime base."
  configure_runtime
  exit 0
fi

info "Actualizando índice APT de Kali Linux."
apt-get update -y

info "Instalando paquetes base."
install_apt_packages "${APT_BASE[@]}"

info "Instalando herramientas del perfil core."
install_apt_packages "${APT_CORE[@]}"
install_pip_packages "${PIP_CORE[@]}"
install_go_tools "${GO_CORE[@]}"
clone_repos "${GIT_CORE[@]}"
install_repo_requirements Photon LinkFinder FinalRecon EmailAnalyzer WhatMail

if command -v gem >/dev/null 2>&1; then
  gem install wpscan || record_fail "gem: wpscan"
fi

if [[ "${PROFILE}" == "full" ]]; then
  info "Perfil full activado: instalación amplia y experimental."
  printf 'wireshark-common wireshark-common/install-setuid boolean false\n' | debconf-set-selections || true
  install_apt_packages "${APT_FULL[@]}"
  install_pip_packages "${PIP_FULL[@]}"
  install_go_tools "${GO_FULL[@]}"
  clone_repos "${GIT_FULL[@]}"
  install_repo_requirements IPGeoLocation Osintgram OSINT-SPY webhack commix crosslinked spiderfoot-src recon-ng-src
fi

if command -v nuclei >/dev/null 2>&1; then
  nuclei -update-templates || record_fail "nuclei templates"
fi

configure_runtime

info "Limpiando cachés para reducir el tamaño de la imagen."
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /root/.cache/go-build || true

printf '\n%s\n' "${BOLD}Resumen de build:${NC}"
printf '  Perfil: %s\n' "${PROFILE}"
printf '  OSINT_HOME: %s\n' "${OSINT_HOME}"
printf '  Log: %s\n' "${LOG_FILE}"
printf '  Fallos tolerados: %s\n' "${#FAILED_ITEMS[@]}"
if (( ${#FAILED_ITEMS[@]} > 0 )); then
  printf '%s\n' "Herramientas no instaladas o con instalación parcial:"
  printf '  - %s\n' "${FAILED_ITEMS[@]}"
fi

ok "Instalación Docker finalizada. Los fallos parciales quedan documentados en ${LOG_FILE}."
