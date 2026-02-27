#!/bin/bash

# ==========================================================
# AI Shell Analyzer - Standalone Installer
# ==========================================================

set -e

COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[0;33m'
COLOR_BLUE='\033[0;34m'
COLOR_RED='\033[0;31m'
COLOR_NC='\033[0m'

if [ -n "$ZSH_VERSION" ]; then
    SHELL_PROFILE="$HOME/.zshrc"
else
    SHELL_PROFILE="$HOME/.bashrc"
fi

AI_MARKER="# DEV_AI_SHELL_CONFIGURED"
TARGET_BIN="$HOME/.local/bin"
TARGET_SCRIPT="$TARGET_BIN/ai_error_analyzer"

echo -e "${COLOR_BLUE}Instalando AI Shell Analyzer...${COLOR_NC}"

# 1️⃣ Criar ~/.local/bin se não existir
mkdir -p "$TARGET_BIN"

# 2️⃣ Copiar script Python
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ! -f "$SCRIPT_DIR/scripts/ai_error_analyzer.py" ]; then
    echo -e "${COLOR_RED}Erro: scripts/ai_error_analyzer.py não encontrado.${COLOR_NC}"
    exit 1
fi

cp "$SCRIPT_DIR/scripts/ai_error_analyzer.py" "$TARGET_SCRIPT"
chmod +x "$TARGET_SCRIPT"

echo -e "${COLOR_GREEN}Script copiado para $TARGET_SCRIPT${COLOR_NC}"

# 3️⃣ Garantir ~/.local/bin no PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_PROFILE"
    echo -e "${COLOR_GREEN}PATH atualizado no $SHELL_PROFILE${COLOR_NC}"
fi

# 4️⃣ Instalar dependência OpenAI se necessário
if ! python3 -c "import openai" &>/dev/null; then
    echo -e "${COLOR_BLUE}Instalando dependência openai...${COLOR_NC}"
    pip install --user openai
else
    echo -e "${COLOR_YELLOW}Dependência openai já instalada.${COLOR_NC}"
fi

# 5️⃣ Adicionar função run() ao shell se não existir
if ! grep -q "$AI_MARKER" "$SHELL_PROFILE"; then
    cat << EOF >> "$SHELL_PROFILE"

# $AI_MARKER
# ==========================================================
run() {
  LOGFILE=\$(mktemp)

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
    echo -e "${COLOR_YELLOW}Função run() já configurada.${COLOR_NC}"
fi

echo
echo -e "${COLOR_GREEN}Instalação concluída.${COLOR_NC}"
echo -e "${COLOR_YELLOW}Execute:${COLOR_NC} source $SHELL_PROFILE"
echo -e "${COLOR_YELLOW}E configure sua API key:${COLOR_NC}"
echo -e "export OPENAI_API_KEY=\"SUA_CHAVE\""