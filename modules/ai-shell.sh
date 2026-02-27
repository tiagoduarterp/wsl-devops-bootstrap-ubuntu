#!/bin/bash

# -----------------------------------------------------------------------------
# ai-shell.sh
# Configuração do analisador de erros AI e função run()
# -----------------------------------------------------------------------------

setup_ai_shell() {
    echo -e "${COLOR_BLUE}Configurando AI Shell Analyzer...${COLOR_NC}"

    AI_MARKER="# DEV_AI_SHELL_CONFIGURED"
    TARGET_BIN="$HOME/.local/bin"
    TARGET_SCRIPT="$TARGET_BIN/ai_error_analyzer"

    mkdir -p "$TARGET_BIN"

    # Copia script do projeto para ~/.local/bin
    # usa SCRIPT_DIR (definido pelo script principal) para localizar o arquivo
    cp "$SCRIPT_DIR/scripts/ai_error_analyzer.py" "$TARGET_SCRIPT"
    chmod +x "$TARGET_SCRIPT"

    echo -e "${COLOR_GREEN}Script AI copiado para $TARGET_SCRIPT${COLOR_NC}"

    # Instalar dependência OpenAI se necessário
    if ! python3 -c "import openai" &>/dev/null; then
        echo -e "${COLOR_BLUE}Instalando dependência openai...${COLOR_NC}"
        pip install --user openai
    fi

    # Garantir ~/.local/bin no PATH
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_PROFILE"
    fi

    # Adicionar função run() ao shell se não existir
    if ! grep -q "$AI_MARKER" "$SHELL_PROFILE"; then
        cat << EOF >> "$SHELL_PROFILE"

# $AI_MARKER
# ==========================================================
run() {
  LOGFILE=$(mktemp)

  "\$@" 2>&1 | tee "\$LOGFILE"
  STATUS=\${PIPESTATUS[0]}

  if [ \$STATUS -ne 0 ]; then
    echo
    echo "🤖 Analisando erro com AI..."
    tail -n 200 "\$LOGFILE" | ai_error_analyzer
  fi

  rm -f "\$LOGFILE"
  return \$STATUS
}
# ==========================================================

EOF
        echo -e "${COLOR_GREEN}Função run() adicionada ao $SHELL_PROFILE${COLOR_NC}"
    else
        echo -e "${COLOR_YELLOW}Configuração AI já existente.${COLOR_NC}"
    fi

    echo -e "${COLOR_GREEN}AI Shell Analyzer configurado com sucesso.${COLOR_NC}\n"
}
