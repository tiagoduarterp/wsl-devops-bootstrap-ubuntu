#!/bin/bash

# -----------------------------------------------------------------------------
# aws.sh
# Instalador da AWS CLI
# -----------------------------------------------------------------------------

install_aws() {
    if command -v aws &>/dev/null; then
        echo -e "${COLOR_YELLOW}AWS CLI já está instalado. Versão: $(aws --version)${COLOR_NC}\n"
        return 0
    fi

    echo -e "${COLOR_BLUE}Instalando AWS CLI...${COLOR_NC}"

    local temp_dir
    temp_dir=$(mktemp -d)
    
    trap 'rm -rf "$temp_dir"' RETURN

    (
        cd "$temp_dir" && \
        curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
        unzip -q awscliv2.zip && \
        sudo ./aws/install
    )

    if [ $? -eq 0 ]; then
        echo -e "${COLOR_GREEN}AWS CLI instalado com sucesso. Versão: $(aws --version)${COLOR_NC}\n"
    else
        echo -e "\033[0;31mFalha na instalação do AWS CLI.${COLOR_NC}\n"
        return 1
    fi
}
