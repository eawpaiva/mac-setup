# mac-setup

Instalação automatizada de um ambiente de desenvolvimento de firmware (ESP-IDF e sistemas embarcados) num MacBook com Apple Silicon. O alvo é um MacBook Pro M1 (2020), 16 GB de RAM e 512 GB de SSD.

Este repositório não guarda nenhuma credencial nem dado pessoal. Nome e e-mail do Git são perguntados durante a instalação.

## O que é instalado

| Categoria | Itens | Como |
| --- | --- | --- |
| Base | Xcode Command Line Tools, Rosetta 2, Homebrew | `scripts/01-base.sh` |
| Disco (opcional) | Volume APFS criptografado `Work` com `/work` (SDKs), `/softwares` (instaladores) e `/projects` (projetos) | `scripts/02-work-volume.sh` |
| Git | git, Git Credential Manager | `Brewfile` + `scripts/08-git-ssh.sh` |
| Build de firmware | cmake, ninja, ccache, dfu-util, wget | `Brewfile` |
| Python | Python 3.11 do python.org (exclusivo da ESP-IDF v4.2.5), Python 3.13 via uv | `scripts/04-python.sh` |
| SDKs | ESP-IDF v4.2.5 oficial (sandbox), ESP-IDF v6.0.1 (EIM) | `scripts/05-…`, `scripts/06-…` |
| Embarcados | tio (terminal serial), MQTTX, nRF Connect for Desktop | `Brewfile` |
| Editor | VS Code + extensões, Claude Code | `Brewfile` |
| Utilitários | Keka | `Brewfile` |

Ficam de fora: J-Link, nRF Connect SDK, IAR, Altium, Docker, Office.

## Como usar

1. Num Mac recém-configurado, instale as Command Line Tools. Elas trazem o `git`:

   ```bash
   xcode-select --install
   ```

2. Baixe este repositório:

   ```bash
   git clone https://github.com/<seu-usuario>/mac-setup.git ~/mac-setup
   cd ~/mac-setup
   ```

   Se o repositório for privado, o `git` pede usuário e senha. Use um *personal access token* do GitHub como senha.

3. Rode a instalação:

   ```bash
   bash setup.sh            # todos os passos
   bash setup.sh --list     # lista os passos
   bash setup.sh 05 07      # só os passos indicados
   ```

   Os passos podem ser repetidos: o que já estiver instalado é mantido. Se o passo 02 criar os atalhos e pedir para reiniciar, reinicie e rode `bash setup.sh 03 04 05 06 07 08`.

Sem o volume `Work`, o setup usa `~/work`, `~/softwares` e `~/projects`, e grava essa escolha em `~/.config/mac-setup/paths.env`.

## Passos manuais depois do script

- [ ] Abrir o VS Code e entrar na sua conta para a Sincronização de Configurações, se quiser.
- [ ] Abrir o Claude Code (`claude`) e fazer login.
- [ ] Conectar cada placa e conferir a porta com `ports`. Só instale drivers do fabricante (Silicon Labs CP210x, WCH CH34x) se a porta não aparecer.
- [ ] Testar a v4.2.5: `idf425`, depois `idf.py --version`. Compile uma cópia descartável de um projeto, não o repositório original.
- [ ] Testar a v6.0.1: `idf60`, depois `idf.py --version`.
- [ ] Recuperar a conta do Passbolt no navegador com o `passbolt-recovery-kit.txt` e apagar o arquivo do Mac em seguida (veja abaixo).

## Passbolt: recovery kit

O `passbolt-recovery-kit.txt` contém a chave privada da conta do Passbolt. Junto com a frase-senha, ele dá acesso a todas as senhas.

- Leve o arquivo para o Mac por um meio controlado (pendrive criptografado ou AirDrop). Nunca por e-mail, chat ou nuvem.
- Use-o só para recuperar a conta na extensão do Passbolt e depois apague-o (Downloads, Área de Trabalho e Lixeira).
- Nunca coloque o kit neste repositório. O `.gitignore` bloqueia `passbolt-recovery-kit*.txt` como proteção extra.

## Atalhos criados no terminal

| Atalho | Função |
| --- | --- |
| `idf425` | Ativa a ESP-IDF v4.2.5 (sandbox, compiladores x86_64 via Rosetta 2) |
| `idf60` | Ativa a ESP-IDF v6.0.1 (EIM, compiladores arm64) |
| `ports` | Lista as portas seriais (`/dev/cu.*`) |
| `serial <porta> [baud]` | Abre um terminal serial com o `tio` (padrão 115200) |

Use um terminal por versão da ESP-IDF. Nunca ative as duas no mesmo terminal.

## Notas técnicas

- A ESP-IDF v4.2.5 trata o Apple Silicon como Mac Intel (`'Darwin-arm64': PLATFORM_MACOS` em `tools/idf_tools.py`) e baixa compiladores x86_64. Por isso, o Rosetta 2 é obrigatório.
- O instalador da v4.2.5 roda `pip install --user virtualenv` e se recusa a rodar dentro de um ambiente virtual. Os Pythons do Homebrew e do uv bloqueiam esse uso (PEP 668). Por isso, a sandbox usa o Python 3.11.9 do python.org, o último instalador 3.11 publicado para macOS. Plano B, se a 3.11 falhar: Python 3.8.10 do python.org.
- A v4.2.5 usa o CMake 3.16.4 que ela mesma instala, e não o do Homebrew.
- Os scripts foram escritos no Windows e verificados só quanto à sintaxe. A primeira execução real acontece no Mac.
