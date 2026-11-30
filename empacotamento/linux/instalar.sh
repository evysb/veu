#!/usr/bin/env bash
# Cria o atalho do Véu no menu de aplicativos (só para o usuário atual, sem sudo).
#
# Uso: rode de dentro da pasta descompactada, depois de colocá-la onde vai ficar
# (por exemplo ~/Aplicativos/Veu):   ./instalar.sh
# Para remover o atalho:              ./instalar.sh --remover
#
# Se mover a pasta depois, rode este script de novo.
set -euo pipefail

PASTA="$(cd "$(dirname "$0")" && pwd)"
DADOS="${XDG_DATA_HOME:-$HOME/.local/share}"
ATALHO="$DADOS/applications/io.github.evysb.veu.desktop"
ICONE="$DADOS/icons/hicolor/512x512/apps/io.github.evysb.veu.png"

if [ "${1:-}" = "--remover" ]; then
    rm -f "$ATALHO" "$ICONE"
    echo "Atalho removido."
    exit 0
fi

[ -x "$PASTA/Veu" ] || { echo "Não achei $PASTA/Veu. Rode este script de dentro da pasta do Véu." >&2; exit 1; }

mkdir -p "$(dirname "$ATALHO")" "$(dirname "$ICONE")"
cp "$PASTA/veu.png" "$ICONE"
# Exec entre aspas: a pasta pode ter espaços no nome.
cat > "$ATALHO" <<EOF
[Desktop Entry]
Type=Application
Name=Véu
GenericName=Anonimizador de PDF
Comment=Anonimiza PDFs sem enviar nada para a internet
Exec="$PASTA/Veu" %f
Icon=io.github.evysb.veu
Terminal=false
Categories=Office;Utility;
MimeType=application/pdf;
Keywords=PDF;anonimizar;LGPD;tarja;
StartupWMClass=Veu
EOF
chmod 644 "$ATALHO"
command -v update-desktop-database >/dev/null && update-desktop-database -q "$(dirname "$ATALHO")" || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t "$DADOS/icons/hicolor" || true

echo "Pronto: o Véu aparece no menu de aplicativos e em \"Abrir com\" para PDFs."
echo "Linha de comando: $PASTA/anonimizar"
