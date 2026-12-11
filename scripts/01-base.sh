#!/usr/bin/env bash
# Passo 01: Xcode Command Line Tools, Rosetta 2 e Homebrew.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_macos_arm64

# --- Xcode Command Line Tools (compilador, make, git da Apple) ---
if xcode-select -p >/dev/null 2>&1; then
    ok "Xcode Command Line Tools já instaladas ($(xcode-select -p))."
else
    info "Abrindo o instalador das Xcode Command Line Tools. Conclua a janela do sistema."
    xcode-select --install || true
    until xcode-select -p >/dev/null 2>&1; do
        sleep 15
    done
    ok "Xcode Command Line Tools instaladas."
fi

# --- Rosetta 2 (obrigatório para os compiladores x86_64 da ESP-IDF v4.2.5) ---
if arch -x86_64 /usr/bin/true >/dev/null 2>&1; then
    ok "Rosetta 2 já instalado."
else
    info "Instalando o Rosetta 2."
    sudo softwareupdate --install-rosetta --agree-to-license
    ok "Rosetta 2 instalado."
fi

# --- Homebrew ---
if load_brew; then
    ok "Homebrew já instalado ($(brew --version | head -1))."
else
    info "Instalando o Homebrew (instalador oficial de brew.sh)."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew || die "Homebrew não encontrado em /opt/homebrew após a instalação."
    ok "Homebrew instalado."
fi

# Deixa o Homebrew disponível em todo terminal novo.
write_managed_block "$HOME/.zprofile" "homebrew" 'eval "$(/opt/homebrew/bin/brew shellenv)"'
ok "Homebrew configurado no ~/.zprofile."
