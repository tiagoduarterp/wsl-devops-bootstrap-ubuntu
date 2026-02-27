#!/bin/bash

# -----------------------------------------------------------------------------
# asdf.sh
# Função para instalar e configurar o asdf e seus plugins
# -----------------------------------------------------------------------------

install_asdf() {
    if [ -d "$HOME/.asdf" ]; then
        echo -e "${COLOR_YELLOW}Pasta do asdf já existe. Pulando a clonagem.${COLOR_NC}\n"
    else
        echo -e "${COLOR_BLUE}Instalando asdf...${COLOR_NC}"
        git clone https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.14.0
        
        echo -e '\n. $HOME/.asdf/asdf.sh' >> "$SHELL_PROFILE"
        echo -e '. $HOME/.asdf/completions/asdf.bash' >> "$SHELL_PROFILE"
        echo -e "${COLOR_GREEN}asdf instalado com sucesso.${COLOR_NC}\n"
    fi

    if [ -f "$HOME/.asdf/asdf.sh" ]; then
        source "$HOME/.asdf/asdf.sh"
        source "$HOME/.asdf/completions/asdf.bash"
    else
        echo -e "${COLOR_YELLOW}ERRO: Não foi possível encontrar o script asdf.sh para carregar.${COLOR_NC}"
        return 1
    fi

    echo -e "${COLOR_BLUE}Instalando plugins do asdf (python, nodejs, terraform, awscli)...${COLOR_NC}"
    asdf plugin-add nodejs https://github.com/asdf-vm/asdf-nodejs.git || true
    asdf plugin-add python || true
    asdf plugin-add terraform https://github.com/asdf-community/asdf-hashicorp.git || true

    echo -e "${COLOR_BLUE}Instalando as últimas versões estáveis...${COLOR_NC}"
    asdf install python latest
    asdf install nodejs latest
    asdf install terraform latest

    echo -e "${COLOR_BLUE}Definindo as versões globais...${COLOR_NC}"
    asdf global python latest
    asdf global nodejs latest
    asdf global terraform latest

    echo -e "${COLOR_GREEN}asdf e plugins configurados com sucesso.${COLOR_NC}\n"
}
