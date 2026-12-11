#!/usr/bin/env bash
# Passo 02 (opcional): volume APFS criptografado "Work" e os atalhos /work, /softwares e /projects.
#
# O volume novo divide o espaço livre do contêiner APFS do sistema. Nada é apagado
# nem reparticionado. Ainda assim, o script pede confirmação antes de cada mudança.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_macos_arm64

VOLUME_NAME="${VOLUME_NAME:-Work}"
VOLUME_QUOTA="${VOLUME_QUOTA:-150g}"
VOLUME_PATH="/Volumes/$VOLUME_NAME"

# --- Volume ---
if [[ -d "$VOLUME_PATH" ]]; then
    ok "Volume $VOLUME_PATH já existe."
else
    container="$(diskutil info / | awk -F': *' '/APFS Container:/ { print $2; exit }')"
    [[ -n "$container" ]] || die "Não foi possível descobrir o contêiner APFS do sistema. Crie o volume pelo Utilitário de Disco."
    info "Contêiner APFS do sistema: $container"
    diskutil apfs list "$container" | sed -n '1,25p'
    echo
    info "Será criado o volume \"$VOLUME_NAME\" (APFS criptografado, cota $VOLUME_QUOTA) em $container."
    confirm "Criar o volume agora?" || die "Cancelado. Nada foi alterado."
    diskutil apfs addVolume "$container" APFS "$VOLUME_NAME" -quota "$VOLUME_QUOTA" -passprompt
    [[ -d "$VOLUME_PATH" ]] || die "O volume não apareceu em $VOLUME_PATH."
    ok "Volume criado. Na próxima montagem, marque \"Lembrar senha nas Chaves\"."
fi

# Permissões de proprietário valem neste volume (outros usuários do Mac não leem os projetos).
sudo diskutil enableOwnership "$VOLUME_PATH" >/dev/null
mkdir -p "$VOLUME_PATH"/{work,softwares,projects}
chmod 700 "$VOLUME_PATH"/{work,softwares,projects}
ok "Pastas work, softwares e projects prontas em $VOLUME_PATH."

# --- Atalhos na raiz via /etc/synthetic.conf (a raiz do macOS é somente leitura) ---
changed=0
for name in work softwares projects; do
    line="$(printf '%s\t%s' "$name" "Volumes/$VOLUME_NAME/$name")"
    if [[ -f /etc/synthetic.conf ]] && grep -qxF "$line" /etc/synthetic.conf; then
        ok "/$name já está no /etc/synthetic.conf."
    else
        printf '%s\n' "$line" | sudo tee -a /etc/synthetic.conf >/dev/null
        changed=1
        ok "/$name adicionado ao /etc/synthetic.conf."
    fi
done

if [[ "$changed" -eq 1 ]]; then
    # Tenta criar os atalhos sem reiniciar. Se não der, eles aparecem no próximo boot.
    sudo /System/Library/Filesystems/apfs.fs/Contents/Resources/apfs.util -t >/dev/null 2>&1 || true
fi

if [[ -L /work && -L /softwares && -L /projects ]]; then
    ok "Atalhos /work, /softwares e /projects ativos."
    rm -f "$PATHS_ENV"   # volta aos caminhos padrão, caso o passo tenha sido pulado antes
else
    warn "Os atalhos só aparecem depois de reiniciar o Mac. Reinicie e rode o setup de novo a partir do passo 03."
    exit 2
fi
