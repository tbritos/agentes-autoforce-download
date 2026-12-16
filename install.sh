#!/bin/bash
# AutoForce Agentes: instala ou atualiza o app no Mac.
#   curl -fsSL https://tbritos.github.io/agentes-autoforce-download/install.sh | bash
set -euo pipefail

REPO="tbritos/agentes-autoforce-releases"
ASSET="AutoForce-Agentes-mac.dmg"
APP="/Applications/AutoForce Agentes.app"

say() { printf '\033[1;34m›\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31m✗\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "Este instalador é para Mac. No Windows, use o install.ps1."
[ "$(uname -m)" = "arm64" ] || fail "O AutoForce Agentes precisa de um Mac com chip Apple (M1 ou mais novo)."
major=$(sw_vers -productVersion | cut -d. -f1)
[ "$major" -ge 26 ] || fail "Precisa do macOS 26 ou mais novo (este Mac está no $(sw_vers -productVersion))."

tmp=$(mktemp -d)
cleanup() { [ -n "${mnt:-}" ] && hdiutil detach "$mnt" -quiet 2>/dev/null || true; rm -rf "$tmp"; }
trap cleanup EXIT

say "Baixando a versão mais nova…"
curl -fL --progress-bar "https://github.com/$REPO/releases/latest/download/$ASSET" -o "$tmp/$ASSET" || fail "O download falhou. Confira a internet e tente de novo."

if pgrep -f "AutoForce Agentes.app/Contents/MacOS" >/dev/null; then
  say "Fechando o AutoForce Agentes para atualizar…"
  osascript -e 'quit app "AutoForce Agentes"' >/dev/null 2>&1 || true
  for _ in $(seq 1 60); do pgrep -f "AutoForce Agentes.app/Contents/MacOS" >/dev/null || break; sleep 1; done
fi

say "Instalando em Aplicativos…"
mnt=$(hdiutil attach -nobrowse -readonly "$tmp/$ASSET" | awk -F'\t' '/\/Volumes\//{print $NF; exit}')
[ -d "$mnt/AutoForce Agentes.app" ] || fail "O instalador baixado não tem o app."
if [ -d "$APP" ]; then
  backup="$HOME/AgentesAutoForce/instaladores/antigo"
  mkdir -p "$backup"
  rm -rf "$backup/AutoForce-anterior.app-backup"
  mv "$APP" "$backup/AutoForce-anterior.app-backup"
  say "A versão anterior ficou guardada em ~/AgentesAutoForce/instaladores/antigo."
fi
ditto "$mnt/AutoForce Agentes.app" "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

say "Pronto! Abrindo o AutoForce Agentes."
open "$APP"
printf '\n  Na primeira vez, escolha \033[1m“Este computador”\033[0m e crie sua conta.\n  As próximas versões chegam sozinhas pelo app.\n\n'
