# teste do instalador em CÓPIA (teste_inst/jogo), nunca no jogo real
# antes: scripts/monta_instalador.py e ISCC /DTeste instalador/Dust_PTBR.iss
cd "$(dirname "$0")/.."
ORIG="DustAET.exe:backup/DustAET.exe content/Fonts/SmallFont.xnb:backup/Fonts/SmallFont.xnb content/Fonts/SmallFontNoKern.xnb:backup/Fonts/SmallFontNoKern.xnb content/Fonts/BigFont.xnb:backup/Fonts/BigFont.xnb content/gfx/ui/hud_elements_1.xnb:backup/gfx/ui/hud_elements_1.xnb"
NOVOS="DustBorda.dll pt/DustAET.resources.dll"
A=content/Fonts/BigFont.xnb; T=teste_inst/jogo; D="$(cygpath -w "$PWD/$T")"; I=instalador/arquivos
prep(){ rm -rf teste_inst; mkdir -p $T/data/dialogue $T/content/Fonts $T/content/gfx/ui $T/de; cp backup/de/DustAET.resources.dll $T/de/; for x in $ORIG; do cp ${x#*:} $T/${x%%:*}; done; }
est(){ o=0; p=0; x=0; for y in $ORIG; do f=${y%%:*}; if cmp -s $T/$f ${y#*:}; then o=$((o+1)); elif cmp -s $T/$f $I/$f || { [ $f = DustAET.exe ] && cmp -s $T/$f saida/borda/DustAET.exe; }; then p=$((p+1)); else x=$((x+1)); fi; done
       n=0; for f in $NOVOS; do if [ -e $T/$f ]; then cmp -s $T/$f $I/$f && n=$((n+1)) || n="$n(errado)"; fi; done
       echo "orig $o | PT $p | outro $x | novos $n/2 | pasta pt: $([ -d $T/pt ] && echo sim || echo nao) | guardados: $(find $T/PTBR_Traducao/original -type f 2>/dev/null | wc -l)"; }
ins(){ MSYS_NO_PATHCONV=1 instalador/saida/teste.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART "/DIR=$D" "/LOG=$(cygpath -w $PWD/teste_inst/log_$2.txt)"; echo -n "$1: codigo $? -> "; est; }
des(){ MSYS_NO_PATHCONV=1 $T/PTBR_Traducao/unins000.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART; c=$?; sleep 6; echo -n "$1: codigo $c -> "; est; }
prep; echo -n "inicio: "; est
ins instala 1; ins reinstala 2; des desinstala
powershell -NoProfile -Command "\$f=[IO.File]::Open('$D\\DustAET.exe','Open','Read','None'); Start-Sleep 25; \$f.Close()" & sleep 2; ins "jogo aberto" 3; wait; echo -n "depois do jogo fechar: "; est
printf x >> $T/$A; ins "versao diferente" 4; cp backup/Fonts/BigFont.xnb $T/$A
ins "instala de novo" 5; cp backup/Fonts/BigFont.xnb $T/$A; ins "Steam restaurou um arquivo" 6
printf x >> $T/$A; des "desinstala com um arquivo atualizado pela Steam"; c1=$(cmp -s $T/$A backup/Fonts/BigFont.xnb && echo igual || echo diferente); echo "  (arquivo atualizado ficou $c1 ao original; esperado: diferente, nao mexe)"; cp backup/Fonts/BigFont.xnb $T/$A
echo -n "final: "; est; echo "sobras:"; find $T -type f | grep -v -e "/de/" -e "/content/" -e "/DustAET.exe$"
