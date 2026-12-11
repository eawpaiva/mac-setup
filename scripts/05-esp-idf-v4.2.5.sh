#!/usr/bin/env bash
# Passo 05: ESP-IDF v4.2.5 oficial em sandbox (fora do EIM).
#
# A v4.2.5 trata o Apple Silicon como Mac Intel ('Darwin-arm64': PLATFORM_MACOS em
# tools/idf_tools.py) e baixa compiladores x86_64, que rodam pelo Rosetta 2.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_work_dirs

IDF_DIR="$WORK_DIR/esp/esp-idf-$IDF_LEGACY_VERSION"
export IDF_TOOLS_PATH="$WORK_DIR/espressif-$IDF_LEGACY_VERSION"
ACTIVATE="$WORK_DIR/esp/idf-$IDF_LEGACY_VERSION.sh"

arch -x86_64 /usr/bin/true >/dev/null 2>&1 || die "Rosetta 2 ausente. Rode o passo 01."
[[ -x "$PY311_BIN" ]] || die "Python 3.11 do python.org ausente. Rode o passo 04."

# O instalador da v4.2.5 procura um comando "python", que o macOS não tem.
mkdir -p "$IDF_TOOLS_PATH/bin" "$WORK_DIR/esp"
ln -sf "$PY311_BIN" "$IDF_TOOLS_PATH/bin/python"
ln -sf "$PY311_BIN" "$IDF_TOOLS_PATH/bin/python3"

# --- Código-fonte oficial ---
if [[ -d "$IDF_DIR/.git" ]]; then
    ok "ESP-IDF já clonada em $IDF_DIR ($(git -C "$IDF_DIR" describe --tags --always))."
else
    info "Clonando a ESP-IDF $IDF_LEGACY_VERSION com submódulos (alguns minutos)."
    git clone -b "$IDF_LEGACY_VERSION" --recursive https://github.com/espressif/esp-idf.git "$IDF_DIR"
fi

# --- Ferramentas e ambiente Python (só ESP32) ---
info "Instalando as ferramentas da ESP-IDF $IDF_LEGACY_VERSION para ESP32."
(
    cd "$IDF_DIR"
    PATH="$IDF_TOOLS_PATH/bin:$PATH" ./install.sh esp32
)

# --- Script de ativação ---
cat > "$ACTIVATE" <<EOF
# Ativa a ESP-IDF $IDF_LEGACY_VERSION (sandbox). Uso: idf425
# Não ative outra versão da ESP-IDF no mesmo terminal.
export IDF_PATH="$IDF_DIR"
export IDF_TOOLS_PATH="$IDF_TOOLS_PATH"
export PATH="\$IDF_TOOLS_PATH/bin:\$PATH"
. "\$IDF_PATH/export.sh"
EOF
ok "Script de ativação criado: $ACTIVATE"

# --- Verificação ---
info "Verificando o ambiente em um shell separado."
bash -c ". '$ACTIVATE' >/dev/null && idf.py --version && file \"\$(command -v xtensa-esp32-elf-gcc)\""
ok "ESP-IDF $IDF_LEGACY_VERSION pronta. Abra um terminal novo e use: idf425"
