# Brewfile: programas, CLIs e extensões do VS Code, por categoria.
# Instalação: brew bundle --file Brewfile
# Conferência: brew bundle check --file Brewfile

# ---------------------------------------------------------------------------
# Git
# ---------------------------------------------------------------------------
brew "git"
cask "git-credential-manager"          # login HTTPS (GitHub) pelo navegador

# ---------------------------------------------------------------------------
# Build de firmware (ESP-IDF e CMake em geral)
# ---------------------------------------------------------------------------
brew "cmake"
brew "ninja"
brew "ccache"
brew "dfu-util"
brew "wget"

# Pré-requisitos da ESP-IDF v6 (inclui as bibliotecas do QEMU)
brew "libgcrypt"
brew "glib"
brew "pixman"
brew "sdl2-compat"                     # substitui a fórmula "sdl2"
brew "libslirp"
brew "python"                          # Python do Homebrew, usado pelo EIM (>= 3.11)

# ---------------------------------------------------------------------------
# SDKs: ESP-IDF Installation Manager (EIM)
# A ESP-IDF v4.2.5 não usa o EIM: ela é instalada em sandbox pelo passo 05.
# ---------------------------------------------------------------------------
tap "espressif/eim"
brew "espressif/eim/eim"               # linha de comando
cask "espressif/eim/eim-gui"           # aplicativo gráfico

# ---------------------------------------------------------------------------
# Python
# O Python 3.11 da sandbox da v4.2.5 vem do python.org (passo 04), não daqui.
# ---------------------------------------------------------------------------
brew "uv"                              # versões de Python e ambientes virtuais

# ---------------------------------------------------------------------------
# Serial, rede e ferramentas de sistemas embarcados
# ---------------------------------------------------------------------------
brew "tio"                             # terminal serial (substitui PuTTY)
cask "mqttx"                           # cliente MQTT
cask "nrf-connect"                     # nRF Connect for Desktop (sem SDK e sem J-Link)

# ---------------------------------------------------------------------------
# Editor e assistente
# ---------------------------------------------------------------------------
cask "visual-studio-code"
cask "claude-code"

# ---------------------------------------------------------------------------
# Utilitários
# ---------------------------------------------------------------------------
cask "keka"                            # descompactador (.rar, .7z, .zip)

# ---------------------------------------------------------------------------
# Extensões do VS Code (exigem o cask visual-studio-code acima)
# ---------------------------------------------------------------------------
# Assistente
vscode "anthropic.claude-code"
# Firmware
vscode "espressif.esp-idf-extension"
vscode "ms-vscode.cpptools-extension-pack"
vscode "ms-vscode.vscode-serial-monitor"
vscode "cschlosser.doxdocgen"
vscode "jeff-hykin.better-cpp-syntax"
vscode "trond-snekvik.gnu-mapfiles"
# Git
vscode "eamodio.gitlens"
vscode "mhutchie.git-graph"
# Python
vscode "ms-python.python"
vscode "ms-python.vscode-pylance"
vscode "ms-python.debugpy"
# Arquivos e documentação
vscode "redhat.vscode-yaml"
vscode "davidanson.vscode-markdownlint"
# Produtividade
vscode "alefragnani.bookmarks"
vscode "vscode-icons-team.vscode-icons"
vscode "ms-vscode-remote.remote-ssh"
