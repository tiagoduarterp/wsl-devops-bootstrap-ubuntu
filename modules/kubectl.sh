#!/bin/bash

# -----------------------------------------------------------------------------
# kubectl.sh
# Instalador do kubectl
# -----------------------------------------------------------------------------

install_kubectl() {
    if command -v kubectl &>/dev/null; then
        echo -e "${COLOR_YELLOW}kubectl já está instalado. Versão: $(kubectl version --client --short)${COLOR_NC}\n"
        return 0
    fi

    echo -e "${COLOR_BLUE}Instalando kubectl...${COLOR_NC}"

    if curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"; then
        
        curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl.sha256"
        
        if echo "$(cat kubectl.sha256) kubectl" | sha256sum --check --strict; then
            
            sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
            
            if command -v kubectl &>/dev/null; then
                echo -e "${COLOR_GREEN}kubectl instalado com sucesso. Versão: $(kubectl version --client --short)${COLOR_NC}\n"
                rm kubectl kubectl.sha256
            else
                echo -e "\033[0;31mERRO: Falha ao mover o kubectl para /usr/local/bin/.${COLOR_NC}\n"
                rm kubectl kubectl.sha256
                return 1
            fi
        else
            echo -e "\033[0;31mERRO: Checksum do kubectl inválido! O arquivo pode estar corrompido ou ter sido adulterado. Abortando.${COLOR_NC}\n"
            rm kubectl kubectl.sha256
            return 1
        fi
    else
        echo -e "\033[0;31mERRO: Falha no download do kubectl.${COLOR_NC}\n"
        return 1
    fi
}
