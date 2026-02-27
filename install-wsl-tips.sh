#!/bin/bash

# ====================================================================================
# Script para Configuração de Ambiente de Desenvolvimento (versão modular)
# este arquivo carrega os módulos que residem em modules/*.sh e chama a função
# principal.
# ====================================================================================

# --- Cores para uma saída mais legível ---
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[0;33m'
COLOR_BLUE='\033[0;34m'
COLOR_NC='\033[0m'

# --- Determina o arquivo de configuração do shell ---
if [ -n "$ZSH_VERSION" ]; then
    SHELL_PROFILE="$HOME/.zshrc"
else
    SHELL_PROFILE="$HOME/.bashrc"
fi

# --- Carrega os módulos do toolkit ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for mod in system asdf docker aws azure kubectl ai-shell; do
    # cada módulo define a(s) função(ões) correspondentes
    source "$SCRIPT_DIR/modules/${mod}.sh"
done

# ====================================================================================
# FUNÇÃO PRINCIPAL
# ====================================================================================
main() {
    echo -e "${COLOR_GREEN}=====================================================${COLOR_NC}"
    echo -e "${COLOR_GREEN}  Iniciando a Configuração do Ambiente de Dev       ${COLOR_NC}"
    echo -e "${COLOR_GREEN}=====================================================${COLOR_NC}\n"

    install_system_dependencies
    install_asdf
    install_docker
    install_azure_cli
    setup_aliases
    install_aws
    install_kubectl
    setup_ai_shell

    echo -e "${COLOR_GREEN}=====================================================${COLOR_NC}"
    echo -e "${COLOR_GREEN}      Configuração Concluída com Sucesso!            ${COLOR_NC}"
    echo -e "${COLOR_GREEN}=====================================================${COLOR_NC}\n"
    echo -e "${COLOR_YELLOW}AÇÃO NECESSÁRIA:${COLOR_NC}"
    echo -e "Para que todas as alterações tenham efeito, por favor, feche e reabra seu terminal,"
    echo -e "ou execute o seguinte comando:"
    echo -e "${COLOR_BLUE}source $SHELL_PROFILE${COLOR_NC}\n"
    echo -e "Para as permissões do Docker, pode ser necessário reiniciar a sessão (logout/login) ou rodar:"
    echo -e "${COLOR_BLUE}newgrp docker${COLOR_NC}\n"
}

main
