# Prepara a pasta de trabalho a partir do jogo instalado pela Steam (Git Bash).
# O repositório não traz nada do jogo: este script copia os originais para backup/ e extrai deles
# o texto em inglês (texto/en), os dados das fontes (analise/fonts) e a textura do HUD (analise/tex).
# Uso: bash scripts/prepara.sh ["pasta do jogo"]
# Se a tradução já estiver instalada, os originais são pegos de PTBR_Traducao/original.
cd "$(dirname "$0")/.."
G="${1:-/c/Program Files (x86)/Steam/steamapps/common/Dust An Elysian Tail}"
O="$G"; [ -f "$G/PTBR_Traducao/original/DustAET.exe" ] && O="$G/PTBR_Traducao/original"
mkdir -p backup/Fonts backup/gfx/ui backup/de backup/content
cp "$O/DustAET.exe" backup/
for f in SmallFont SmallFontNoKern BigFont; do cp "$O/content/Fonts/$f.xnb" backup/Fonts/; done
cp "$O/content/gfx/ui/hud_elements_1.xnb" backup/gfx/ui/
cp "$G/de/DustAET.resources.dll" backup/de/
sha1sum -c --quiet <<SHA || { echo "ATENÇÃO: os originais não batem com a versão traduzida (jogo atualizado?)"; exit 1; }
$(grep -o "Lista\[[0-9]\] := '[^']*'; ShaO\[[0-9]\] := '[0-9a-f]*'" instalador/Dust_PTBR.iss | sed -E "s/.*:= '([^']*)'; ShaO.*:= '([0-9a-f]*)'/\2  \1/" | sed -e 's#\\#/#g' -e 's#  DustAET.exe#  backup/DustAET.exe#' -e 's#  content/Fonts/#  backup/Fonts/#' -e 's#  content/gfx/#  backup/gfx/#')
SHA
ferramentas/resx.exe dump backup/DustAET.exe analise/en_bruto
mkdir -p texto/en; for f in analise/en_bruto/*.tsv; do n=$(basename $f); n=${n#Dust.Strings.}; cp $f texto/en/$n; done
# a textura e as fontes são lidas pelo XNA, a partir de uma pasta content com os originais
mkdir -p backup/content/Fonts backup/content/gfx/ui; cp backup/Fonts/*.xnb backup/content/Fonts/; cp backup/gfx/ui/hud_elements_1.xnb backup/content/gfx/ui/
mkdir -p imagens/fontes imagens/hud
ferramentas/xnbfont.exe dump "$(cygpath -w "$PWD/backup/content/Fonts")" analise/fonts BigFont SmallFont SmallFontNoKern
ferramentas/xnbfont.exe tex "$(cygpath -w "$PWD/backup/content")" analise/tex gfx/ui/hud_elements_1
echo "pronto: backup/, texto/en/, analise/fonts/, analise/tex/"
