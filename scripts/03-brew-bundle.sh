#!/usr/bin/env bash
# Passo 03: instala tudo o que está no Brewfile (CLIs, aplicativos e extensões do VS Code).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

load_brew || die "Homebrew não encontrado. Rode o passo 01."

info "Atualizando o Homebrew."
brew update

info "Instalando o Brewfile. Alguns aplicativos podem pedir a senha de administrador."
brew bundle --file "$SETUP_ROOT/Brewfile"

ok "Brewfile instalado. Para conferir depois: brew bundle check --file \"$SETUP_ROOT/Brewfile\""
