#!/bin/bash

# -----------------------------------------------------------------------------
# azure.sh
# Instalador da Azure CLI
# -----------------------------------------------------------------------------

install_azure_cli() {
    if command -v az &>/dev/null; then
        echo -e "${COLOR_YELLOW}Azure CLI (az) já está instalado. Pulando.${COLOR_NC}\n"
    else
        echo -e "${COLOR_BLUE}Instalando Azure CLI...${COLOR_NC}"
        if command -v apt-get &>/dev/null; then
            curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
            echo -e "${COLOR_GREEN}Azure CLI instalado com sucesso.${COLOR_NC}\n"
        else
            echo -e "${COLOR_YELLOW}A instalação automática do Azure CLI é suportada apenas para sistemas baseados em Debian/Ubuntu. Por favor, instale manualmente.${COLOR_NC}"
        fi
    fi
}
