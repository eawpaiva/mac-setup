#!/usr/bin/env bash
# Instalação do ambiente de desenvolvimento de firmware no macOS (Apple Silicon).
#
# Uso:
#   bash setup.sh            roda todos os passos, em ordem
#   bash setup.sh 05 07      roda só os passos indicados
#   bash setup.sh --list     lista os passos
#
# Todos os passos podem ser repetidos: o que já estiver instalado é mantido.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/scripts/lib.sh"

STEPS=(
    "01-base.sh:Xcode Command Line Tools, Rosetta 2 e Homebrew"
    "02-work-volume.sh:Volume APFS Work e atalhos /work, /softwares, /projects (opcional)"
    "03-brew-bundle.sh:Programas, CLIs e extensões do VS Code (Brewfile)"
    "04-python.sh:Python 3.11 (python.org) e Python 3.13 (uv)"
    "05-esp-idf-v4.2.5.sh:ESP-IDF v4.2.5 oficial em sandbox"
    "06-esp-idf-v6.sh:ESP-IDF v6.0.1 via EIM"
    "07-shell.sh:Atalhos do terminal (idf425, idf60, ports, serial)"
    "08-git-ssh.sh:Identidade do Git, login HTTPS e chave SSH do GitHub"
)

list_steps() {
    local s
    for s in "${STEPS[@]}"; do
        printf '  %s  %s\n' "${s:0:2}" "${s#*:}"
    done
}

run_step() {
    local file="$1" desc="$2" rc=0
    echo
    info "=== Passo ${file:0:2}: $desc ==="
    if [[ "$file" == "02-work-volume.sh" && "${#SELECTED[@]}" -eq 0 ]]; then
        if ! confirm "Criar o volume Work e os atalhos /work, /softwares, /projects?"; then
            # Sem volume próprio: usa pastas na conta do usuário e grava a escolha.
            WORK_DIR="$HOME/work"; SOFTWARES_DIR="$HOME/softwares"; PROJECTS_DIR="$HOME/projects"
            mkdir -p "$WORK_DIR" "$SOFTWARES_DIR" "$PROJECTS_DIR" "$(dirname "$PATHS_ENV")"
            printf 'WORK_DIR="%s"\nSOFTWARES_DIR="%s"\nPROJECTS_DIR="%s"\n' \
                "$WORK_DIR" "$SOFTWARES_DIR" "$PROJECTS_DIR" > "$PATHS_ENV"
            export WORK_DIR SOFTWARES_DIR PROJECTS_DIR
            warn "Passo 02 pulado. Usando $WORK_DIR, $SOFTWARES_DIR e $PROJECTS_DIR (gravado em $PATHS_ENV)."
            return 0
        fi
    fi
    bash "$SETUP_ROOT/scripts/$file" || rc=$?
    if [[ "$rc" -eq 2 ]]; then
        warn "Reinicie o Mac e rode: bash setup.sh 03 04 05 06 07 08"
        exit 0
    elif [[ "$rc" -ne 0 ]]; then
        die "Passo ${file:0:2} falhou (código $rc). Corrija e rode: bash setup.sh ${file:0:2}"
    fi
}

if [[ "${1:-}" == "--list" || "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    echo "Passos disponíveis:"
    list_steps
    exit 0
fi

require_macos_arm64
SELECTED=("$@")

for s in "${STEPS[@]}"; do
    file="${s%%:*}"
    desc="${s#*:}"
    if [[ "${#SELECTED[@]}" -gt 0 ]]; then
        match=0
        for n in "${SELECTED[@]}"; do
            [[ "${file:0:2}" == "$n" ]] && match=1
        done
        [[ "$match" -eq 1 ]] || continue
    fi
    run_step "$file" "$desc"
done

echo
ok "Concluído. Abra um terminal novo e veja o README para os passos manuais."
