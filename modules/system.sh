#!/bin/bash

# -----------------------------------------------------------------------------
# system.sh
# Funções para dependências do sistema e configuração de aliases/atalhos
# -----------------------------------------------------------------------------

# cores (export não é necessário, mas garante disponibilidade se script for chamado isoladamente)
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[0;33m'
COLOR_BLUE='\033[0;34m'
COLOR_NC='\033[0m'

# determina o arquivo de perfil do shell (bash ou zsh)
if [ -n "$ZSH_VERSION" ]; then
    SHELL_PROFILE="$HOME/.zshrc"
else
    SHELL_PROFILE="$HOME/.bashrc"
fi

# instala pacotes e utilitários de sistema
install_system_dependencies() {
    echo -e "${COLOR_BLUE}Verificando e instalando dependências do sistema...${COLOR_NC}"
    if command -v apt-get &>/dev/null; then
        sudo apt-get update
        sudo apt-get install -y git curl wget gpg gnupg unzip ca-certificates lsb-release build-essential libssl-dev zlib1g-dev libbz2-dev \
        libreadline-dev libsqlite3-dev llvm libncurses-dev xz-utils tk-dev libxml2-dev fzf libxmlsec1-dev libffi-dev liblzma-dev git-crypt \
        zoxide autojump thefuck bat eza

        if ! command -v kubens &>/dev/null; then
            echo -e "${COLOR_BLUE}Instalando kubens...${COLOR_NC}"
            sudo git clone https://github.com/ahmetb/kubectx /opt/kubectx || true
            sudo ln -sf /opt/kubectx/kubens /usr/local/bin/kubens
            sudo ln -sf /opt/kubectx/kubectx /usr/local/bin/kubectx
        fi

        if ! command -v k9s &>/dev/null; then
            echo -e "${COLOR_BLUE}Instalando k9s...${COLOR_NC}"
            curl -sS https://webi.sh/k9s | sh
            if [ -f "$HOME/.local/bin/k9s" ] && [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
                echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_PROFILE"
                source "$SHELL_PROFILE"
            fi
        fi

    elif command -v dnf &>/dev/null; then
        sudo dnf check-update
        sudo dnf install -y git curl wget gpg gnupg unzip ca-certificates "Development Tools" openssl-devel zlib-devel bzip2-devel \
        readline-devel sqlite-devel ncurses-devel xz-devel tk-devel libxml2-devel libxmlsec1-devel libffi-devel xz-devel git-crypt \
        zoxide autojump thefuck bat eza
    else
        echo -e "${COLOR_YELLOW}Gerenciador de pacotes não suportado. Por favor, instale as dependências manualmente.${COLOR_NC}"
        exit 1
    fi
    echo -e "${COLOR_GREEN}Dependências do sistema instaladas com sucesso.${COLOR_NC}\n"
    echo -e "${COLOR_YELLOW}Dicas de uso dos utilitários instalados:${COLOR_NC}"
    echo -e "- zoxide (z): navegue rapidamente entre diretórios com 'z <nome-parcial-do-diretório>'"
    echo -e "- autojump: use 'j <nome-parcial-do-diretório>' para pular para diretórios usados frequentemente"
    echo -e "- thefuck: corrija comandos digitados errado digitando 'fuck' após um erro"
    echo -e "- bat: visualize arquivos com syntax highlight usando 'bat <arquivo>' (substitui 'cat')"
    echo -e "- eza: liste arquivos de forma aprimorada com 'eza' (substitui 'ls')"
    echo -e "- kubens: troque rapidamente de namespace com 'kubens <namespace>'"
    echo -e "- k9s: interface interativa para Kubernetes, execute 'k9s'"
    echo -e ""
}

# adiciona aliases, funções e configurações de prompt/histórico
setup_aliases() {
    echo -e "${COLOR_BLUE}Configurando aliases e funções no $SHELL_PROFILE...${COLOR_NC}"
    
    ALIAS_MARKER="# DEV_ALIASES_CONFIGURED_BY_SCRIPT"

    if grep -q "$ALIAS_MARKER" "$SHELL_PROFILE"; then
        echo -e "${COLOR_YELLOW}Aliases já parecem estar configurados. Pulando.${COLOR_NC}\n"
    else
    
    cat << 'EOF' >> "$SHELL_PROFILE"

# DEV_ALIASES_CONFIGURED_BY_SCRIPT
# ==========================================================
# Atalhos para Terraform, AWS, e outros utilitários

# --- PRODUTIVIDADE ---
alias produtividade='echo "\
zoxide (z): navegue rapidamente entre diretórios com \"z <nome-parcial-do-diretório>\"\n\
autojump: use \"j <nome-parcial-do-diretório>\" para pular para diretórios usados frequentemente\n\
thefuck: corrija comandos digitados errado digitando \"fuck\" após um erro\n\
bat: visualize arquivos com syntax highlight usando \"bat <arquivo>\" (substitui \"cat\")\n\
eza: liste arquivos de forma aprimorada com \"eza\" (substitui \"ls\")\n\
kubens: troque rapidamente de namespace com \"kubens <namespace>\"\n\
k9s: interface interativa para Kubernetes, execute \"k9s\"\n\
"'

# --- TERRAFORM ---
alias tfwdev="terraform workspace select dev"
alias tfwstg="terraform workspace select stg"
alias tfwuat="terraform workspace select uat"
alias tfwprd="terraform workspace select prd"

alias tfwl="terraform workspace list"

alias tfidev="terraform init -backend-config=dev-backend.hcl"
alias tfistg="terraform init -backend-config=stg-backend.hcl"
alias tfiuat="terraform init -backend-config=uat-backend.hcl"
alias tfiprd="terraform init -backend-config=prd-backend.hcl"

alias tfpdev="terraform plan -var-file=environments/dev.tfvars"
alias tfpstg="terraform plan -var-file=environments/stg.tfvars"
alias tfpuat="terraform plan -var-file=environments/uat.tfvars"
alias tfpprd="terraform plan -var-file=environments/prd.tfvars"

alias tfadev="terraform apply -var-file=environments/dev.tfvars"
alias tfastg="terraform apply -var-file=environments/stg.tfvars"
alias tfauat="terraform apply -var-file=environments/uat.tfvars"
alias tfaprd="terraform apply -var-file=environments/prd.tfvars"

# ntpdate é obsoleto, mas mantido conforme solicitado.
# Em sistemas modernos, considere usar 'sudo chronyc -a makestep' ou 'sudo timedatectl set-ntp true'
alias dateu="sudo ntpdate pool.ntp.org"

alias cd-iz='cd ~/development/izio'
alias cd-ya='cd ~/development/yandev'
alias cd-hi='cd ~/development/hindiana-yhub'
alias tf='terraform'
alias awsl='cat ~/.aws/config | grep profile'

# --- AWS ---
alias prof="echo \$AWS_PROFILE"
alias awssso="aws sso login --profile"

profaws() {
    export AWS_PROFILE="\$1"
    echo "Perfil AWS_PROFILE AWS definido como: $AWS_PROFILE"
}

# --- KUBECTL ---
alias kc="kubectl"

# --- HELP ---
alias alh='echo "
awssso      - Faz login no AWS SSO com o perfil (ex: awssso my-profile).
profaws     - Seta o profile na variável de ambiente AWS_PROFILE (ex: profaws my-profile).
prof        - Mostra o profile AWS atualmente setado.

tfwdev      - Seleciona o workspace Terraform para dev.
tfwstg      - Seleciona o workspace Terraform para stg.
tfwuat      - Seleciona o workspace Terraform para uat.
tfwprd      - Seleciona o workspace Terraform para prd.
tfwl        - Lista os workspaces Terraform disponíveis.

tfidev      - Inicializa o backend Terraform para dev.
tfistg      - Inicializa o backend Terraform para stg.
tfiuat      - Inicializa o backend Terraform para uat.
tfiprd      - Inicializa o backend Terraform para prd.

tfpdev      - Executa terraform plan usando dev.tfvars.
tfpstg      - Executa terraform plan usando stg.tfvars.
tfpuat      - Executa terraform plan usando uat.tfvars.
tfpprd      - Executa terraform plan usando prd.tfvars.

tfadev      - Aplica o terraform usando dev.tfvars.
tfastg      - Aplica o terraform usando stg.tfvars.
tfauat      - Aplica o terraform usando uat.tfvars.
tfaprd      - Aplica o terraform usando prd.tfvars.

kc          - Atalho para kubectl.
dateu       - Sincroniza a data e hora do sistema (pode exigir sudo).
"'
# ==========================================================

# aliases com run() para verificação automática de erros
alias runtfwdev='run terraform workspace select dev'
alias runtfwstg='run terraform workspace select stg'
alias runtfwuat='run terraform workspace select uat'
alias runtfwprd='run terraform workspace select prd'

alias rundocker='run docker'
alias rundc='run docker compose'

alias runkc='run kubectl'

# lista atalhos adicionados:
echo -e "${COLOR_YELLOW}Atalhos com 'run' criados: runtfwdev runtfwstg runtfwuat runtfwprd rundocker rundc runkc${COLOR_NC}"
# ==========================================================

# --- Função para mostrar a branch do Git no prompt ---
parse_git_branch() {
    # Busca o nome da branch e formata a saída
    git branch --show-current 2>/dev/null | sed 's#^# (#' | sed 's#$#)#'
}

# --- Configurações do histórico do Bash ---
# Append history instead of overwriting
shopt -s histappend

# Append each command to the history file as soon as it's run
PROMPT_COMMAND='history -a'

# --- Função para buscar no histórico ---
his() {
    local term="$1"
    local limit="${2:-0}"

    if [ -z "$term" ]; then
        echo "Uso: his <termo> [limite]"
        return 1
    fi

    local results
    results=$(grep -i -n "$term" "$HOME/.bash_history")

    if [ -z "$results" ]; then
        echo "Nenhum resultado encontrado para: $term"
        return 0
    fi

    if [ "$limit" -gt 0 ]; then
        results=$(echo "$results" | tail -n "$limit")
    fi

    echo "$results" | awk -F: '{printf "\033[1;34m%-6s\033[0m %s\n", $1, $2}' | grep --color=always -i "$term"
}

# --- Define a aparência do prompt (PS1) ---
# Adiciona cores e chama a função parse_git_branch
# \u = usuário, \h = nome da máquina, \w = diretório atual
export PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\W\[\033[00m\]\[\033[33m\]$(parse_git_branch)\[\033[00m\]$ '

EOF
        echo -e "${COLOR_GREEN}Aliases e funções configurados com sucesso.${COLOR_NC}\n"
        echo -e "${COLOR_BLUE}Atalhos com 'run' também foram adicionados ao perfil:${COLOR_NC}"
        echo "  runtfwdev runtfwstg runtfwuat runtfwprd rundocker rundc runkc"
    fi
}
