#!/usr/bin/env bash
# Funções e variáveis comuns aos scripts de instalação.
# Este arquivo deve ser carregado com "source", não executado.

# Raiz do repositório mac-setup.
SETUP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Caminhos de trabalho. Ordem de prioridade: variáveis de ambiente, arquivo de
# configuração gravado pelo setup (quando o volume Work é pulado), valores padrão.
PATHS_ENV="$HOME/.config/mac-setup/paths.env"
if [[ -f "$PATHS_ENV" ]]; then
    # shellcheck source=/dev/null
    source "$PATHS_ENV"
fi
WORK_DIR="${WORK_DIR:-/work}"            # SDKs e toolchains
SOFTWARES_DIR="${SOFTWARES_DIR:-/softwares}"  # instaladores baixados
PROJECTS_DIR="${PROJECTS_DIR:-/projects}"    # repositórios e projetos

# Versões fixadas.
IDF_LEGACY_VERSION="v4.2.5"
IDF_CURRENT_VERSION="v6.0.1"
IDF_CURRENT_TARGETS="esp32,esp32s3,esp32c6"
PY311_VERSION="3.11.9"   # último instalador 3.11 publicado para macOS no python.org
PY311_BIN="/Library/Frameworks/Python.framework/Versions/3.11/bin/python3.11"

info()  { printf '\033[1;34m[INFO]\033[0m %s\n' "$*"; }
ok()    { printf '\033[1;32m[ OK ]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[AVISO]\033[0m %s\n' "$*" >&2; }
die()   { printf '\033[1;31m[ERRO]\033[0m %s\n' "$*" >&2; exit 1; }

# Pergunta sim/não. Padrão: não.
confirm() {
    local answer
    read -r -p "$1 [s/N] " answer
    [[ "$answer" =~ ^[sSyY]$ ]]
}

require_macos_arm64() {
    [[ "$(uname -s)" == "Darwin" ]] || die "Este script é só para macOS."
    [[ "$(uname -m)" == "arm64" ]] || warn "Arquitetura $(uname -m): os passos foram pensados para Apple Silicon (arm64)."
}

# Carrega o Homebrew no shell atual, se instalado.
load_brew() {
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    command -v brew >/dev/null 2>&1
}

# Garante que os diretórios de trabalho existem e são graváveis.
require_work_dirs() {
    local d
    for d in "$WORK_DIR" "$SOFTWARES_DIR" "$PROJECTS_DIR"; do
        if [[ ! -d "$d" ]]; then
            die "Diretório $d não existe. Rode o passo 02 (volume Work) e reinicie, ou defina WORK_DIR, SOFTWARES_DIR e PROJECTS_DIR (ex.: export WORK_DIR=\$HOME/work)."
        fi
        [[ -w "$d" ]] || die "Sem permissão de escrita em $d."
    done
}

# Acrescenta um bloco gerenciado a um arquivo, substituindo a versão anterior do mesmo bloco.
# Uso: write_managed_block <arquivo> <nome> <conteúdo>
write_managed_block() {
    local file="$1" name="$2" content="$3"
    local begin="# >>> mac-setup: $name >>>"
    local end="# <<< mac-setup: $name <<<"
    touch "$file"
    if grep -qF "$begin" "$file"; then
        # Remove o bloco antigo.
        local tmp
        tmp="$(mktemp)"
        awk -v b="$begin" -v e="$end" '
            $0 == b { skip = 1; next }
            $0 == e { skip = 0; next }
            !skip
        ' "$file" > "$tmp"
        cat "$tmp" > "$file"
        rm -f "$tmp"
    fi
    printf '\n%s\n%s\n%s\n' "$begin" "$content" "$end" >> "$file"
}
