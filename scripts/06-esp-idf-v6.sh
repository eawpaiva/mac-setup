#!/usr/bin/env bash
# Passo 06: ESP-IDF v6.0.1 via ESP-IDF Installation Manager (EIM), com compiladores arm64 nativos.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_work_dirs
load_brew || die "Homebrew não encontrado. Rode o passo 01."
command -v eim >/dev/null 2>&1 || die "eim não encontrado. Rode o passo 03 (Brewfile)."

EIM_DIR="$WORK_DIR/eim"
ACTIVATE="$WORK_DIR/esp/idf-$IDF_CURRENT_VERSION.sh"
mkdir -p "$EIM_DIR" "$WORK_DIR/esp"

if eim list 2>/dev/null | grep -qF "$IDF_CURRENT_VERSION"; then
    ok "ESP-IDF $IDF_CURRENT_VERSION já instalada pelo EIM."
else
    info "Instalando a ESP-IDF $IDF_CURRENT_VERSION em $EIM_DIR (alvos: $IDF_CURRENT_TARGETS)."
    eim install -i "$IDF_CURRENT_VERSION" -p "$EIM_DIR" -t "$IDF_CURRENT_TARGETS"
fi

# Localiza o script de ativação gerado pelo EIM.
eim_activate="$(find "$EIM_DIR" "$HOME/.espressif" -maxdepth 4 -type f \
    -name "activate_idf_${IDF_CURRENT_VERSION}*.sh" 2>/dev/null | head -1 || true)"

if [[ -z "$eim_activate" ]]; then
    warn "Script de ativação do EIM não encontrado. Rode 'eim list' e ajuste $ACTIVATE à mão."
    exit 1
fi

cat > "$ACTIVATE" <<EOF
# Ativa a ESP-IDF $IDF_CURRENT_VERSION (EIM). Uso: idf60
# Não ative outra versão da ESP-IDF no mesmo terminal.
source "$eim_activate"
EOF
ok "Script de ativação criado: $ACTIVATE (aponta para $eim_activate)"

info "Verificando o ambiente em um shell separado."
bash -c "source '$ACTIVATE' >/dev/null && idf.py --version"
ok "ESP-IDF $IDF_CURRENT_VERSION pronta. Abra um terminal novo e use: idf60"
