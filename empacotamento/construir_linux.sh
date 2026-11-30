#!/usr/bin/env bash
# Constrói o Véu para Linux: dist/Veu/ e dist/Veu-<versão>-linux-<arquitetura>.tar.gz
#
# Uso, a partir da raiz do projeto:
#   bash empacotamento/construir_linux.sh                 # completo
#   bash empacotamento/construir_linux.sh --pular-testes
#
# O programa gerado roda na mesma arquitetura da máquina que o construiu e em
# distribuições com glibc igual ou mais nova que a dela. Por isso o build oficial
# é feito no Ubuntu 22.04 (glibc 2.35); veja .github/workflows/linux.yml.
#
# Sem tela (servidor, CI), o teste da interface usa o xvfb-run, se instalado.
set -euo pipefail

PULAR_TESTES=0
for arg in "$@"; do
    case "$arg" in
        --pular-testes) PULAR_TESTES=1 ;;
        *) echo "Opção desconhecida: $arg" >&2; exit 2 ;;
    esac
done

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"
PY="$RAIZ/.venv/bin/python"
[ -x "$PY" ] || { echo "Ambiente .venv não encontrado. Veja o README (Instalação)." >&2; exit 1; }

passo() { printf '\n\033[36m=== %s\033[0m\n' "$1"; }

passo "Modelos offline (OCR)"
"$PY" empacotamento/baixar_modelos.py

passo "Dependências de construção"
"$PY" -m pip install -q "pyinstaller>=6.10" pillow

if [ "$PULAR_TESTES" -eq 0 ]; then
    passo "Testes automatizados"
    "$PY" -m pytest -q -p no:cacheprovider
fi

passo "Ícone"
"$PY" empacotamento/gerar_icone.py

passo "PyInstaller"
"$PY" -m PyInstaller empacotamento/veu.spec --noconfirm --distpath dist --workpath build

PASTA="$RAIZ/dist/Veu"
[ -x "$PASTA/Veu" ] && [ -x "$PASTA/anonimizar" ] || { echo "PyInstaller não gerou $PASTA/Veu e $PASTA/anonimizar" >&2; exit 1; }

passo "Teste do executável empacotado"
TESTE="$(mktemp -d -t veu_teste.XXXXXX)"
trap 'rm -rf "$TESTE"' EXIT
"$PY" -m tests.fixtures.gerar_pdfs "$TESTE"
export VEU_AUDITORIA="$TESTE/auditoria"
export VEU_POLITICA="$TESTE/sem_politica.yaml"

"$PASTA/anonimizar" "$TESTE/prontuario_completo.pdf" "$TESTE/prontuario_escaneado.pdf" \
    --pasta-saida "$TESTE/saida" --sem-revisao \
    || { echo "anonimizar falhou ($?)" >&2; exit 1; }

# Testa com a plataforma de janelas de verdade (xcb), não a "offscreen":
# assim falta de biblioteca do sistema aparece aqui, e não no computador do usuário.
GUI=("$PASTA/Veu" "$TESTE/prontuario_completo.pdf")
if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || { echo "Sem tela e sem xvfb-run: instale o pacote xvfb." >&2; exit 1; }
    GUI=(xvfb-run -a "${GUI[@]}")
fi
VEU_TESTE_INICIALIZACAO=1 QT_QPA_PLATFORM=xcb "${GUI[@]}" \
    || { echo "Veu não passou no teste de inicialização ($?)" >&2; exit 1; }
echo "Veu: ok"
unset VEU_AUDITORIA VEU_POLITICA

passo "Pacote .tar.gz"
VERSAO="$("$PY" -c 'import veu; print(veu.__version__)')"
ARQ="$(uname -m)"
NOME="Veu-$VERSAO-linux-$ARQ"
cp LEIA-ME.md docs/politica_exemplo.yaml "$PASTA/"
cp empacotamento/veu.png "$PASTA/veu.png"
install -m 755 empacotamento/linux/instalar.sh "$PASTA/instalar.sh"
PACOTE="$RAIZ/dist/$NOME.tar.gz"
rm -f "$PACOTE"
# tar (e não zip) preserva os links simbólicos e as permissões de execução.
tar -C "$RAIZ/dist" -czf "$PACOTE" Veu
PASTA_MB="$(du -sm "$PASTA" | cut -f1)"
TAR_MB="$(du -sm "$PACOTE" | cut -f1)"
printf '\n\033[32mPronto: dist/Veu (%s MB) e dist/%s.tar.gz (%s MB)\033[0m\n' "$PASTA_MB" "$NOME" "$TAR_MB"
