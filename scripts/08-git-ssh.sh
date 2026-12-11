#!/usr/bin/env bash
# Passo 08: identidade do Git, Git Credential Manager (HTTPS) e chave SSH para o GitHub.
# Nome e e-mail são perguntados na execução: nada pessoal fica gravado no repositório.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

load_brew || die "Homebrew não encontrado. Rode o passo 01."

# --- Identidade ---
current_name="$(git config --global user.name || true)"
current_email="$(git config --global user.email || true)"
read -r -p "Nome para o Git [${current_name}]: " git_name
read -r -p "E-mail para o Git [${current_email}]: " git_email
git_name="${git_name:-$current_name}"
git_email="${git_email:-$current_email}"
[[ -n "$git_name" && -n "$git_email" ]] || die "Nome e e-mail são obrigatórios."

git config --global user.name "$git_name"
git config --global user.email "$git_email"
git config --global core.autocrlf input      # macOS usa LF
git config --global init.defaultBranch main
git config --global pull.rebase false
ok "Git configurado para $git_name <$git_email>."

# --- HTTPS: Git Credential Manager (login pelo navegador no primeiro clone/push) ---
if command -v git-credential-manager >/dev/null 2>&1; then
    git-credential-manager configure
    ok "Git Credential Manager configurado."
else
    warn "git-credential-manager não encontrado. Rode o passo 03 (Brewfile)."
fi

# --- SSH (opcional) ---
key="$HOME/.ssh/id_ed25519_github"
if [[ -f "$key" ]]; then
    ok "Chave SSH já existe: $key"
elif confirm "Gerar uma chave SSH para o GitHub?"; then
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    info "Defina uma frase-senha. Guarde-a no seu gerenciador de senhas."
    ssh-keygen -t ed25519 -C "$git_email (macbook)" -f "$key"
fi

if [[ -f "$key" ]]; then
    write_managed_block "$HOME/.ssh/config" "github" "$(cat <<EOF
Host github.com
  User git
  IdentityFile $key
  IdentitiesOnly yes
  AddKeysToAgent yes
  UseKeychain yes
EOF
)"
    chmod 600 "$HOME/.ssh/config"
    ssh-add --apple-use-keychain "$key" || true
    pbcopy < "$key.pub"
    ok "Chave pública copiada para a área de transferência."
    info "Cadastre-a em GitHub > Settings > SSH and GPG keys e teste com: ssh -T git@github.com"
fi
