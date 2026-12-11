#!/usr/bin/env bash
# Passo 07: atalhos do terminal (zsh).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

write_managed_block "$HOME/.zshrc" "aliases" "$(cat <<EOF
# ESP-IDF: use um terminal por versão.
alias idf425='. "$WORK_DIR/esp/idf-$IDF_LEGACY_VERSION.sh"'
alias idf60='source "$WORK_DIR/esp/idf-$IDF_CURRENT_VERSION.sh"'
# Lista as portas seriais (use sempre /dev/cu.*, não /dev/tty.*).
alias ports='ls /dev/cu.* 2>/dev/null'
# Terminal serial: serial /dev/cu.usbserial-XXXX [baud]
serial() { tio -b "\${2:-115200}" "\$1"; }
EOF
)"

ok "Atalhos gravados no ~/.zshrc: idf425, idf60, ports, serial. Abra um terminal novo para usar."
