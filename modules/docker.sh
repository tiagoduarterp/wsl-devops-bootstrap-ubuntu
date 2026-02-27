#!/bin/bash

# -----------------------------------------------------------------------------
# docker.sh
# Instalação e configuração do Docker e Docker Compose
# -----------------------------------------------------------------------------

install_docker() {
    if command -v docker &>/dev/null; then
        echo -e "${COLOR_YELLOW}Docker já está instalado. Pulando.${COLOR_NC}\n"
    else
        echo -e "${COLOR_BLUE}Instalando Docker e Docker Compose...${COLOR_NC}"

        sudo install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
        sudo chmod a+r /etc/apt/keyrings/docker.gpg
        echo \
          "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
          $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
          sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
        sudo apt-get update

        sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
        echo -e "${COLOR_GREEN}Docker e Docker Compose instalados com sucesso.${COLOR_NC}\n"
    fi
    
    if ! getent group docker | grep -q "\b$USER\b"; then
        echo -e "${COLOR_BLUE}Adicionando usuário '$USER' ao grupo 'docker'...${COLOR_NC}"
        sudo usermod -aG docker $USER
        echo -e "${COLOR_YELLOW}Você precisa reiniciar seu terminal ou executar 'newgrp docker' para que as permissões do Docker tenham efeito.${COLOR_NC}\n"
    else
        echo -e "${COLOR_YELLOW}Usuário já pertence ao grupo docker.${COLOR_NC}\n"
    fi
}
