#!/usr/bin/env bash
# Passo 04: Python.
#  - Python 3.11 do python.org: exclusivo da sandbox da ESP-IDF v4.2.5. O instalador da v4.2.5
#    roda "pip install --user virtualenv" e não aceita rodar dentro de um ambiente virtual;
#    os Pythons do Homebrew e do uv bloqueiam esse uso (PEP 668).
#  - Python 3.13 via uv: scripts e projetos do dia a dia.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_work_dirs
load_brew || die "Homebrew não encontrado. Rode o passo 01."

# --- Python 3.11 (python.org) ---
if [[ -x "$PY311_BIN" ]]; then
    ok "Python 3.11 do python.org já instalado ($("$PY311_BIN" --version))."
else
    pkg="$SOFTWARES_DIR/python-$PY311_VERSION-macos11.pkg"
    url="https://www.python.org/ftp/python/$PY311_VERSION/python-$PY311_VERSION-macos11.pkg"
    if [[ ! -f "$pkg" ]]; then
        info "Baixando $url"
        curl -fL --progress-bar -o "$pkg" "$url"
    fi
    info "Conferindo a assinatura do instalador."
    pkgutil --check-signature "$pkg" | grep -q "Python Software Foundation" \
        || die "Assinatura inesperada em $pkg. Apague o arquivo e baixe de novo."
    info "Instalando o Python $PY311_VERSION (pede a senha de administrador)."
    sudo installer -pkg "$pkg" -target /
    ok "Python $PY311_VERSION instalado."
fi

# Certificados raiz para o Python do python.org (evita erros de SSL nos downloads da IDF).
certs="/Applications/Python 3.11/Install Certificates.command"
if [[ -f "$certs" ]]; then
    info "Instalando os certificados raiz do Python 3.11."
    /bin/sh "$certs"
fi

# --- Python do dia a dia (uv) ---
command -v uv >/dev/null 2>&1 || die "uv não encontrado. Rode o passo 03 (Brewfile)."
uv python install 3.13
ok "Python 3.13 disponível via uv (ex.: uv run --python 3.13 python)."
