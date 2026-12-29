"""Gera instalador/Dust_PTBR.iss (modelo comum dos instaladores Flash21, com lista de arquivos e SHA-1) e o LEIAME;
copia 6 arquivos de saida/ para instalador/arquivos/; o DustAET.exe NÃO vai no instalador:
ele é gerado no PC do jogador por borda_patch.exe (com dnlib.dll) a partir do exe original (o resultado é sempre igual, conferido por SHA-1).
Compilar: ISCC.exe Dust_PTBR.iss  (e /DTeste para o teste em cópia).  Opção: --versao X.Y
Arquivos sem original (pt\\DustAET.resources.dll e DustBorda.dll são novos) levam ShaO = '-': a desinstalação apaga."""
import hashlib, os, re, shutil, argparse

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(R)
_ap = argparse.ArgumentParser(); _ap.add_argument('--versao', default='1.0'); VERSAO = _ap.parse_args().versao
sha = lambda p: hashlib.sha1(open(p, 'rb').read()).hexdigest()

# destino no jogo, arquivo pronto, original (None = arquivo novo)
ARQS = [
    ('DustAET.exe', 'saida/borda/DustAET.exe', 'backup/DustAET.exe'),
    ('DustBorda.dll', 'saida/borda/DustBorda.dll', None),
    ('pt/DustAET.resources.dll', 'saida/pt/DustAET.resources.dll', None),
    ('content/Fonts/SmallFont.xnb', 'saida/content/Fonts/SmallFont.xnb', 'backup/Fonts/SmallFont.xnb'),
    ('content/Fonts/SmallFontNoKern.xnb', 'saida/content/Fonts/SmallFontNoKern.xnb', 'backup/Fonts/SmallFontNoKern.xnb'),
    ('content/Fonts/BigFont.xnb', 'saida/content/Fonts/BigFont.xnb', 'backup/Fonts/BigFont.xnb'),
    ('content/gfx/ui/hud_elements_1.xnb', 'saida/content/gfx/ui/hud_elements_1.xnb', 'backup/gfx/ui/hud_elements_1.xnb'),
]

if os.path.isdir('instalador/arquivos'): shutil.rmtree('instalador/arquivos')
lista = []
for a, p, o in ARQS:
    lista.append((a.replace('/', '\\'), sha(o) if o else '-', sha(p)))
    assert lista[-1][1] != lista[-1][2], a
    if a == 'DustAET.exe': continue
    os.makedirs(os.path.dirname('instalador/arquivos/' + a) or 'instalador/arquivos', exist_ok=True)
    shutil.copyfile(p, 'instalador/arquivos/' + a)
os.makedirs('instalador/patch', exist_ok=True)
for f in ('borda_patch.exe', 'dnlib.dll'): shutil.copyfile('ferramentas/' + f, 'instalador/patch/' + f)

s = open('instalador/modelo/modelo_base.iss', encoding='utf-8-sig').read()
s = s.replace('#define AppVer "1.0"', f'#define AppVer "{VERSAO}"')


def t(a, b):
    global s
    assert a in s, a
    s = s.replace(a, b)


def corta(a, b, novo=''):
    global s
    i = s.index(a); j = s.index(b, i)
    s = s[:i] + novo + s[j:]


corta('; Instalador da', '\n#define AppVer', """; Instalador da tradução PT-BR de Dust: An Elysian Tail (Steam)
; Compilar: ISCC.exe Dust_PTBR.iss   (antes: scripts\\monta_instalador.py)
; Grava 7 arquivos: pt\\DustAET.resources.dll (todo o texto PT-BR, novo), 3 fontes com ã/õ, a textura do HUD,
; e a correção da tela cheia: DustAET.exe (tela cheia vira janela sem borda) + DustBorda.dll (novo).
; Originais em PTBR_Traducao\\original. Desinstalar devolve os originais e apaga os arquivos novos.
""")
t('"CharlieMurder-PTBR"', '"Dust-PTBR"')
t('53B9EC45-0000-4C9B-A1EC-6D13F43130AA', '7D05A1E2-0000-4F3B-8C61-29A4D7E1C0AA')
t('53B9EC45-6370-4C9B-A1EC-6D13F4313614', '7D05A1E2-5A3C-4F3B-8C61-29A4D7E1C2D9')
t('CharlieMurder_Traducao', 'Dust_Traducao')
FIM = ('É só abrir o jogo pela Steam. Com o Windows em português, o jogo já abre em português.%n%n'
       'A opção Tela Cheia agora usa uma janela sem borda do tamanho do monitor (a tela cheia antiga ficava toda branca em PCs atuais). '
       'Alt direito + Enter alterna entre tela cheia e janela.%n%n'
       'O jogo salvo e as conquistas da Steam não são afetados. Se a Steam restaurar os arquivos, execute este instalador de novo.')
corta('WelcomeLabel2=', 'BeveledLabel=', f"""WelcomeLabel2=Este assistente vai instalar em Dust: An Elysian Tail (versão Steam) a tradução para português do Brasil, feita a partir do inglês, o idioma original do jogo.%n%nTextos: falas, legendas das cenas, missões, itens, bilhetes, menus, tutoriais e conquistas, além do HUD de combate (CORRENTE!!!, DANO TOTAL!!!). Inclui também a correção da tela cheia, que ficava toda branca em PCs atuais.%n%nFeche o jogo antes de continuar.
FinishedHeadingLabel=Tradução instalada!
FinishedLabel={FIM}
FinishedLabelNoIcons={FIM}
""")
linhas = ''.join(f"  Lista[{i}] := '{a}'; ShaO[{i}] := '{o}'; ShaP[{i}] := '{p}';\n" for i, (a, o, p) in enumerate(lista))
corta('procedure InitLista;', 'function JogoEm(Dir: String): Boolean;', f"""procedure InitLista;
begin
  if GetArrayLength(Lista) > 0 then exit;
  SetArrayLength(Lista, {len(lista)}); SetArrayLength(ShaO, {len(lista)}); SetArrayLength(ShaP, {len(lista)});
{linhas}end;

""")
corta('  GAMEDIR =', '  GUARDA =', "  GAMEDIR = 'Dust An Elysian Tail';\n  GAMEEXE = 'DustAET.exe';\n  PASTA = '';\n  GAM = 'content\\Fonts\\SmallFont.xnb';\n")
t("FileExists(AddBackslash(Dir) + 'FNA.dll');", "DirExists(AddBackslash(Dir) + 'data\\dialogue');")
t("'Selecione o executável de Charlie Murder.'", "'Selecione o executável de Dust: An Elysian Tail.'")
t("'Charlie Murder|'", "'Dust: An Elysian Tail|'")
t('Não encontrei os arquivos do jogo (FNA.dll e a pasta Content) na pasta do executável escolhido.',
  'Não encontrei os arquivos do jogo (pastas content e data) na pasta do executável escolhido.')

# arquivos novos (ShaO = '-'): podem não existir; a desinstalação apaga em vez de devolver
t("""    if Result then Result := PodeGravar(G + PASTA + Lista[I]);""",
  """    if Result and FileExists(G + PASTA + Lista[I]) then Result := PodeGravar(G + PASTA + Lista[I]);""")
t("""  S := Sha(G + PASTA + N);
  if S = ShaOrig then
    Result := (Sha(G + GUARDA + N) = ShaOrig) or""",
  """  S := Sha(G + PASTA + N);
  if ShaOrig = '-' then begin
    Result := (S = '?') or (S = ShaPT) or (S = GetIniString('sha1', N, '-', G + MARCA));
    exit;
  end;
  if S = ShaOrig then
    Result := (Sha(G + GUARDA + N) = ShaOrig) or""")
t("""  Result := True;
  S := Sha(G + PASTA + N);
  if S = ShaOrig then exit;""",
  """  Result := True;
  S := Sha(G + PASTA + N);
  if ShaOrig = '-' then begin
    if S = '?' then exit;
    if Sempre or (S = ShaPT) or (S = GetIniString('sha1', N, '-', G + MARCA)) then begin
      DeleteFile(G + PASTA + N);
      Result := not FileExists(G + PASTA + N);
      RemoveDir(ExtractFileDir(G + PASTA + N));   { só some se ficou vazia (a pasta pt) }
    end;
    exit;
  end;
  if S = ShaOrig then exit;""")
t('''Source: "imagens\\creditos.bmp"''', '''Source: "patch\\borda_patch.exe"; DestDir: "{tmp}"; Flags: dontcopy
Source: "patch\\dnlib.dll"; DestDir: "{tmp}"; Flags: dontcopy
Source: "imagens\\creditos.bmp"''')
# o exe com a correção da tela cheia é feito aqui, a partir do original guardado
t('''  G := ExpandConstant('{app}\\');
  InitLista;
  Ok := True;''', '''  G := ExpandConstant('{app}\\');
  InitLista;
  ExtractTemporaryFile('borda_patch.exe');
  ExtractTemporaryFile('dnlib.dll');
  if not Exec(ExpandConstant('{tmp}\\borda_patch.exe'), '"' + G + GUARDA + GAMEEXE + '" "' + G + 'DustBorda.dll" "' + G + GAMEEXE + '"',
              ExpandConstant('{tmp}'), SW_HIDE, ewWaitUntilTerminated, I) or (I <> 0) then
    Log('borda_patch falhou: ' + IntToStr(I));
  Ok := True;''')
t('Charlie Murder', 'Dust: An Elysian Tail')
assert not re.search(r'Charlie|Murder|FNA|Squ|lang pt', s), re.findall(r'.*(?:Charlie|Murder|FNA|Squ|lang pt).*', s)
open('instalador/Dust_PTBR.iss', 'w', encoding='utf-8-sig').write(s)

mb = sum(os.path.getsize(o) for _, _, o in ARQS if o) / 1e6
open('instalador/LEIAME.txt', 'w', encoding='utf-8-sig').write(f"""DUST: AN ELYSIAN TAIL - TRADUÇÃO PT-BR v{VERSAO}
===============================================

Tradução PT-BR: Flash21
Apoie o tradutor (opcional): https://livepix.gg/flash21
Arquivos da tradução: https://github.com/Flash2021/Dust-PTBR

Jogo original: Dust: An Elysian Tail, da Humble Hearts (versão Steam).

O QUE É INSTALADO
Todos os textos do jogo em português: falas da história e dos
personagens, legendas das cenas em vídeo, missões, itens, receitas,
bilhetes, mapa, lojas, menus, opções, controles, tutoriais, avisos e
conquistas. As fontes do jogo ganharam as letras ã, õ, Ã, Õ e Ô, e o
HUD de combate (CORRENTE!!!, DANO TOTAL!!!, INIMIGO, +BÔNUS) foi
refeito com a mesma letra do original.

Foi feita a partir do inglês, o idioma original, sem cortes nem
suavizações. As vozes continuam em inglês, com todas as falas
legendadas em português.

Continuam no original: o logotipo, os créditos e o que a Steam mostra
fora do jogo.

O jogo salvo e as conquistas da Steam não são afetados.

CORREÇÃO DA TELA CHEIA
Em PCs atuais, a tela cheia original do jogo fica toda branca. O
instalador corrige isso: a opção Tela Cheia passa a usar uma janela
sem borda do tamanho do monitor, que fica igual a uma tela cheia.
Alt direito + Enter e a opção Tela Cheia em Configurações (confirmando
com o botão de ok) alternam entre tela cheia e janela, como antes.
Para isso o DustAET.exe é trocado por uma versão modificada e é
acrescentado o arquivo DustBorda.dll.

COMO ESCOLHER O PORTUGUÊS
O jogo usa o idioma do Windows: com o Windows em português, ele já abre
em português.

COMO INSTALAR
1. Feche o jogo.
2. Execute o instalador. Ele procura o jogo sozinho; confira o caminho
   do "DustAET.exe" (ou clique em Procurar e selecione o executável na
   pasta do jogo) e clique em Avançar.
3. Abra o jogo pela Steam.

O instalador confere se os arquivos do jogo são da versão esperada
antes de mexer em qualquer coisa. Ele guarda uma cópia dos arquivos
originais (cerca de {mb:.0f} MB) para poder desinstalar.

COMO DESINSTALAR
Painel de Controle > Programas > "Dust: An Elysian Tail - Tradução PT-BR".
Os arquivos do jogo voltam a ser os originais, e os arquivos novos
(a pasta pt e o DustBorda.dll) são apagados.

SE A STEAM ATUALIZAR O JOGO
Se a Steam restaurar os arquivos, basta executar o instalador de novo.
Se ele disser que um arquivo não é da versão esperada, o jogo recebeu
uma atualização e a tradução precisa ser ajustada.
""")
print('ok', len(lista), 'arquivo(s)')
