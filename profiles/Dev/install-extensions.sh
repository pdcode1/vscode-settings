#!/usr/bin/env bash
# Instala todas as extensoes listadas em extensions.json (perfil Dev).
# Uso: ./install-extensions.sh  (rode a partir de profiles/Dev, ou passe o caminho do json como $1)

set -euo pipefail

JSON_FILE="${1:-$(dirname "$0")/extensions.json}"

if ! command -v code >/dev/null 2>&1; then
  echo "Comando 'code' nao encontrado no PATH. Abra o VS Code e rode 'Shell Command: Install code command in PATH'." >&2
  exit 1
fi

grep -oE '"[a-zA-Z0-9.-]+@[0-9][^"]*"' "$JSON_FILE" | tr -d '"' | while read -r ext; do
  echo "Instalando $ext..."
  code --install-extension "$ext"
done
