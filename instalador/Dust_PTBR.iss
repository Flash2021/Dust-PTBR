; Instalador da tradução PT-BR de Dust: An Elysian Tail (Steam)
; Compilar: ISCC.exe Dust_PTBR.iss   (antes: scripts\monta_instalador.py)
; Grava 7 arquivos: pt\DustAET.resources.dll (todo o texto PT-BR, novo), 3 fontes com ã/õ, a textura do HUD,
; e a correção da tela cheia: DustAET.exe (tela cheia vira janela sem borda) + DustBorda.dll (novo).
; Originais em PTBR_Traducao\original. Desinstalar devolve os originais e apaga os arquivos novos.

#define AppVer "1.0"
#define Repo "Dust-PTBR"

#ifdef Teste
  #define MeuId "{{7D05A1E2-0000-4F3B-8C61-29A4D7E1C0AA}"
#else
  #define MeuId "{{7D05A1E2-5A3C-4F3B-8C61-29A4D7E1C2D9}"
#endif

[Setup]
AppId={#MeuId}
AppName=Dust: An Elysian Tail - Tradução PT-BR
AppVersion={#AppVer}
AppVerName=Dust: An Elysian Tail - Tradução PT-BR {#AppVer}
AppPublisher=Flash21
DefaultDirName={code:GetGameDir}
AppendDefaultDirName=no
DirExistsWarning=no
DisableProgramGroupPage=yes
UsePreviousAppDir=no
DisableWelcomePage=no
DisableDirPage=yes
DisableReadyPage=no
UninstallFilesDir={app}\PTBR_Traducao
UninstallDisplayName=Dust: An Elysian Tail - Tradução PT-BR
#ifdef Teste
PrivilegesRequired=lowest
#else
PrivilegesRequired=admin
#endif
WizardStyle=modern
WizardImageFile=imagens\wizard.bmp
WizardSmallImageFile=imagens\wizard_pequena.bmp
SetupIconFile=imagens\icone.ico
UninstallDisplayIcon={uninstallexe}
Compression=lzma2/max
SolidCompression=yes
LZMANumBlockThreads=4
OutputDir=saida
#ifdef Teste
OutputBaseFilename=teste
#else
OutputBaseFilename=Dust_Traducao_PTBR_v{#AppVer}
#endif
ShowLanguageDialog=no

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
WelcomeLabel2=Este assistente vai instalar em Dust: An Elysian Tail (versão Steam) a tradução para português do Brasil, feita a partir do inglês, o idioma original do jogo.%n%nTextos: falas, legendas das cenas, missões, itens, bilhetes, menus, tutoriais e conquistas, além do HUD de combate (CORRENTE!!!, DANO TOTAL!!!). Inclui também a correção da tela cheia, que ficava toda branca em PCs atuais.%n%nFeche o jogo antes de continuar.
FinishedHeadingLabel=Tradução instalada!
FinishedLabel=É só abrir o jogo pela Steam. Com o Windows em português, o jogo já abre em português.%n%nA opção Tela Cheia agora usa uma janela sem borda do tamanho do monitor (a tela cheia antiga ficava toda branca em PCs atuais). Alt direito + Enter alterna entre tela cheia e janela.%n%nO jogo salvo e as conquistas da Steam não são afetados. Se a Steam restaurar os arquivos, execute este instalador de novo.
FinishedLabelNoIcons=É só abrir o jogo pela Steam. Com o Windows em português, o jogo já abre em português.%n%nA opção Tela Cheia agora usa uma janela sem borda do tamanho do monitor (a tela cheia antiga ficava toda branca em PCs atuais). Alt direito + Enter alterna entre tela cheia e janela.%n%nO jogo salvo e as conquistas da Steam não são afetados. Se a Steam restaurar os arquivos, execute este instalador de novo.
BeveledLabel=Tradução PT-BR: Flash21

[Files]
Source: "arquivos\*"; DestDir: "{app}"; Flags: ignoreversion uninsneveruninstall overwritereadonly recursesubdirs createallsubdirs
Source: "patch\borda_patch.exe"; DestDir: "{tmp}"; Flags: dontcopy
Source: "patch\dnlib.dll"; DestDir: "{tmp}"; Flags: dontcopy
Source: "imagens\creditos.bmp"; DestDir: "{tmp}"; Flags: dontcopy
Source: "LEIAME.txt"; DestDir: "{app}\PTBR_Traducao"; Flags: ignoreversion isreadme

[UninstallDelete]
Type: filesandordirs; Name: "{app}\PTBR_Traducao"

[Code]
const
  GAMEDIR = 'Dust An Elysian Tail';
  GAMEEXE = 'DustAET.exe';
  PASTA = '';
  GAM = 'content\Fonts\SmallFont.xnb';
  GUARDA = 'PTBR_Traducao\original\';
  MARCA = 'PTBR_Traducao\instalado.ini';

var
  Lista, ShaO, ShaP: TArrayOfString;
  ExePage: TInputFileWizardPage;
  StatusLabel: TNewStaticText;
  Mexeu, Pronto: Boolean;

procedure InitLista;
begin
  if GetArrayLength(Lista) > 0 then exit;
  SetArrayLength(Lista, 7); SetArrayLength(ShaO, 7); SetArrayLength(ShaP, 7);
  Lista[0] := 'DustAET.exe'; ShaO[0] := 'ec68f212f4e5e64a4717da4a01727ebd5fbada53'; ShaP[0] := '6bf224d714b9ea8258292547462a49aa8629bea0';
  Lista[1] := 'DustBorda.dll'; ShaO[1] := '-'; ShaP[1] := '468f66b922745192d824347eaf57541223352e93';
  Lista[2] := 'pt\DustAET.resources.dll'; ShaO[2] := '-'; ShaP[2] := '8f1acba97e1cb0747757c9b413309f7354bdef7a';
  Lista[3] := 'content\Fonts\SmallFont.xnb'; ShaO[3] := 'f34e6bb0c826bc7640e4da7fa296613c72ecce8c'; ShaP[3] := '07ddc42db83a5dd23154feabd523bcd847c882c6';
  Lista[4] := 'content\Fonts\SmallFontNoKern.xnb'; ShaO[4] := 'bc132e6afe7ba96d6a764e468302b4be7e6a47c4'; ShaP[4] := '757fa4cf4ece3fe92200cea906a0471e9bacb2f7';
  Lista[5] := 'content\Fonts\BigFont.xnb'; ShaO[5] := '2c6aa78ceab5ad36f07acbaf1eadcdf91cefe938'; ShaP[5] := '15eafee753297c8a4c33fc83afe4f8a9d7ebd399';
  Lista[6] := 'content\gfx\ui\hud_elements_1.xnb'; ShaO[6] := '157ed722106356183067e3807270a668f12c25cc'; ShaP[6] := '440b0591eb27eae518ecf5d7d1a8c3a51ed32e71';
end;

function JogoEm(Dir: String): Boolean;
begin
  Result := FileExists(AddBackslash(Dir) + GAMEEXE) and
            FileExists(AddBackslash(Dir) + PASTA + GAM) and
            DirExists(AddBackslash(Dir) + 'data\dialogue');
end;

function SteamLibDir(Lib: String): String;
begin
  Result := AddBackslash(Lib) + 'steamapps\common\' + GAMEDIR;
end;

// procura nas bibliotecas da Steam e em caminhos comuns de todas as unidades
function BuscaJogo: String;
var
  Steam, Line, P: String;
  Lines: TArrayOfString;
  I, A, B: Integer;
  L: Char;
begin
  Result := '';
  if not RegQueryStringValue(HKCU, 'Software\Valve\Steam', 'SteamPath', Steam) then
    if not RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Valve\Steam', 'InstallPath', Steam) then
      Steam := '';
  StringChangeEx(Steam, '/', '\', True);
  if (Steam <> '') and JogoEm(SteamLibDir(Steam)) then begin
    Result := SteamLibDir(Steam); exit;
  end;
  if (Steam <> '') and LoadStringsFromFile(AddBackslash(Steam) + 'steamapps\libraryfolders.vdf', Lines) then
    for I := 0 to GetArrayLength(Lines) - 1 do begin
      Line := Trim(Lines[I]);
      if Pos('"path"', Line) = 1 then begin
        P := Copy(Line, 7, Length(Line));
        A := Pos('"', P);
        if A > 0 then begin
          P := Copy(P, A + 1, Length(P));
          B := Pos('"', P);
          if B > 0 then begin
            P := Copy(P, 1, B - 1);
            StringChangeEx(P, '\\', '\', True);
            if JogoEm(SteamLibDir(P)) then begin
              Result := SteamLibDir(P); exit;
            end;
          end;
        end;
      end;
    end;
  for I := Ord('C') to Ord('Z') do begin
    L := Chr(I);
    if not DirExists(L + ':\') then continue;
    if JogoEm(SteamLibDir(L + ':\Program Files (x86)\Steam')) then Result := SteamLibDir(L + ':\Program Files (x86)\Steam')
    else if JogoEm(SteamLibDir(L + ':\Program Files\Steam')) then Result := SteamLibDir(L + ':\Program Files\Steam')
    else if JogoEm(SteamLibDir(L + ':\SteamLibrary')) then Result := SteamLibDir(L + ':\SteamLibrary')
    else if JogoEm(SteamLibDir(L + ':\Steam')) then Result := SteamLibDir(L + ':\Steam')
    else if JogoEm(SteamLibDir(L + ':\Games\SteamLibrary')) then Result := SteamLibDir(L + ':\Games\SteamLibrary')
    else if JogoEm(SteamLibDir(L + ':\Games\Steam')) then Result := SteamLibDir(L + ':\Games\Steam')
    else if JogoEm(SteamLibDir(L + ':\Jogos\SteamLibrary')) then Result := SteamLibDir(L + ':\Jogos\SteamLibrary')
    else if JogoEm(SteamLibDir(L + ':\Jogos\Steam')) then Result := SteamLibDir(L + ':\Jogos\Steam');
    if Result <> '' then exit;
  end;
end;

function GetGameDir(Param: String): String;
begin
  Result := BuscaJogo;
  if Result = '' then Result := ExpandConstant('{commonpf32}\Steam\steamapps\common\') + GAMEDIR;
end;

procedure AtualizaStatus(Achou: Boolean);
begin
  if Achou then
    StatusLabel.Caption := 'Jogo encontrado automaticamente. Confira o caminho acima e clique em Avançar.'
  else
    StatusLabel.Caption := 'Não encontrei o jogo automaticamente. Clique em Procurar e selecione o "' + GAMEEXE + '".';
end;

procedure BuscaClick(Sender: TObject);
var
  D: String;
begin
  StatusLabel.Caption := 'Procurando...';
  D := BuscaJogo;
  if D <> '' then ExePage.Values[0] := AddBackslash(D) + GAMEEXE;
  AtualizaStatus(D <> '');
end;

procedure FaixaCreditos(Pagina: TNewNotebookPage; Texto: TNewStaticText);
var
  Img: TBitmapImage;
begin
  Img := TBitmapImage.Create(WizardForm);
  Img.Parent := Pagina;
  Img.Stretch := True;
  Img.Left := Texto.Left;
  Img.Width := Texto.Width;
  Img.Height := Img.Width * 120 div 760;
  Img.Top := Pagina.Height - Img.Height - ScaleY(14);
  Img.Bitmap.LoadFromFile(ExpandConstant('{tmp}\creditos.bmp'));
  if Texto.Top + Texto.Height > Img.Top - ScaleY(6) then
    Texto.Height := Img.Top - ScaleY(6) - Texto.Top;
end;

procedure AbreApoio(Sender: TObject);
var
  Err: Integer;
begin
  ShellExecAsOriginalUser('open', 'https://livepix.gg/flash21', '', '', SW_SHOWNORMAL, ewNoWait, Err);
end;

procedure AbreRepo(Sender: TObject);
var
  Err: Integer;
begin
  ShellExecAsOriginalUser('open', 'https://github.com/Flash2021/{#Repo}', '', '', SW_SHOWNORMAL, ewNoWait, Err);
end;

function CriaLink(Y: Integer; Texto: String): TNewStaticText;
begin
  Result := TNewStaticText.Create(WizardForm);
  Result.Parent := WizardForm.FinishedPage;
  Result.Left := WizardForm.FinishedLabel.Left;
  Result.Top := Y;
  Result.Caption := Texto;
  Result.Font.Color := clBlue;
  Result.Font.Style := [fsUnderline];
  Result.Cursor := crHand;
end;

procedure LinksApoio;
var
  Y: Integer;
  L: TNewStaticText;
begin
  { logo acima da faixa de créditos (mesma conta de FaixaCreditos) }
  Y := WizardForm.FinishedPage.Height - (WizardForm.FinishedLabel.Width * 120 div 760) - ScaleY(14) - ScaleY(8) - ScaleY(34);
  L := CriaLink(Y, 'Apoie o tradutor (opcional): livepix.gg/flash21');
  L.OnClick := @AbreApoio;
  L := CriaLink(Y + ScaleY(17), 'Arquivos da tradução no GitHub');
  L.OnClick := @AbreRepo;
  if WizardForm.FinishedLabel.Top + WizardForm.FinishedLabel.Height > Y - ScaleY(6) then
    WizardForm.FinishedLabel.Height := Y - ScaleY(6) - WizardForm.FinishedLabel.Top;
end;

procedure InitializeWizard;
var
  D: String;
  Btn: TNewButton;
begin
  ExtractTemporaryFile('creditos.bmp');
  FaixaCreditos(WizardForm.WelcomePage, WizardForm.WelcomeLabel2);
  FaixaCreditos(WizardForm.FinishedPage, WizardForm.FinishedLabel);
  LinksApoio;
  WizardForm.BeveledLabel.Font.Color := $8C3A22;
  WizardForm.BeveledLabel.Font.Style := [fsBold];
  ExePage := CreateInputFilePage(wpWelcome, 'Localizar o jogo',
    'Selecione o executável de Dust: An Elysian Tail.',
    'Selecione o arquivo "' + GAMEEXE + '" que fica na pasta do jogo.' + #13#10 +
    'Na Steam: clique com o botão direito no jogo > Gerenciar > Ver arquivos locais.');
  ExePage.Add('Executável do jogo:', 'Dust: An Elysian Tail|' + GAMEEXE + '|Executáveis (*.exe)|*.exe', '.exe');
  Btn := TNewButton.Create(ExePage);
  Btn.Parent := ExePage.Surface;
  Btn.Caption := 'Busca automática';
  Btn.Width := ScaleX(140);
  Btn.Height := WizardForm.NextButton.Height;
  Btn.Top := ExePage.Edits[0].Top + ExePage.Edits[0].Height + ScaleY(12);
  Btn.Left := 0;
  Btn.OnClick := @BuscaClick;
  StatusLabel := TNewStaticText.Create(ExePage);
  StatusLabel.Parent := ExePage.Surface;
  StatusLabel.Top := Btn.Top + Btn.Height + ScaleY(10);
  StatusLabel.Left := 0;
  StatusLabel.Width := ExePage.SurfaceWidth;
  StatusLabel.AutoSize := False;
  StatusLabel.WordWrap := True;
  StatusLabel.Height := ScaleY(40);
  D := WizardForm.DirEdit.Text;          // /DIR= da linha de comando, ou o padrão (busca automática)
  if not JogoEm(D) then D := BuscaJogo;
  if D <> '' then ExePage.Values[0] := AddBackslash(D) + GAMEEXE;
  AtualizaStatus(D <> '');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Exe: String;
begin
  Result := True;
  if CurPageID = ExePage.ID then begin
    Exe := Trim(ExePage.Values[0]);
    if (Exe = '') or not FileExists(Exe) then begin
      MsgBox('Selecione o arquivo "' + GAMEEXE + '".', mbError, MB_OK);
      Result := False;
    end else if CompareText(ExtractFileName(Exe), GAMEEXE) <> 0 then begin
      MsgBox('O arquivo escolhido não é o "' + GAMEEXE + '".' + #13#10 +
             'Selecione o executável que fica na pasta do jogo.', mbError, MB_OK);
      Result := False;
    end else if not JogoEm(ExtractFileDir(Exe)) then begin
      MsgBox('Não encontrei os arquivos do jogo (pastas content e data) na pasta do executável escolhido.', mbError, MB_OK);
      Result := False;
    end else
      WizardForm.DirEdit.Text := ExtractFileDir(Exe);
  end;
end;

function Sha(F: String): String;
begin
  Result := '?';
  try
    if FileExists(F) then Result := Lowercase(GetSHA1OfFile(F));
  except
    Result := '?';
  end;
end;

function PodeGravar(F: String): Boolean;
var
  D: TFileStream;
begin
  Result := False;
  try
    D := TFileStream.Create(F, fmOpenReadWrite or fmShareExclusive);
    D.Free;
    Result := True;
  except
    Log('PodeGravar: ' + F + ': ' + GetExceptionMessage);
  end;
end;

function JogoFechado(G: String): Boolean;
var
  I: Integer;
begin
  InitLista;
  Result := PodeGravar(G + GAMEEXE);
  for I := 0 to GetArrayLength(Lista) - 1 do
    if Result and FileExists(G + PASTA + Lista[I]) then Result := PodeGravar(G + PASTA + Lista[I]);
end;

// guarda o original; aceita: arquivo original, ou tradução já instalada com o original guardado
function Guarda1(G, N, ShaOrig, ShaPT: String): Boolean;
var
  S: String;
begin
  S := Sha(G + PASTA + N);
  if ShaOrig = '-' then begin
    Result := (S = '?') or (S = ShaPT) or (S = GetIniString('sha1', N, '-', G + MARCA));
    exit;
  end;
  if S = ShaOrig then
    Result := (Sha(G + GUARDA + N) = ShaOrig) or
              (ForceDirectories(ExtractFileDir(G + GUARDA + N)) and CopyFile(G + PASTA + N, G + GUARDA + N, False) and (Sha(G + GUARDA + N) = ShaOrig))
  else
    Result := (Sha(G + GUARDA + N) = ShaOrig) and ((S = ShaPT) or (S = GetIniString('sha1', N, '-', G + MARCA)));
end;

// só devolve por cima de arquivo que é da tradução; um arquivo trocado por atualização da Steam fica como está
function Devolve1(G, N, ShaOrig, ShaPT: String; Sempre: Boolean): Boolean;
var
  S: String;
begin
  Result := True;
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
  if S = ShaOrig then exit;
  if Sempre or (S = ShaPT) or (S = GetIniString('sha1', N, '-', G + MARCA)) then
    Result := (Sha(G + GUARDA + N) = ShaOrig) and CopyFile(G + GUARDA + N, G + PASTA + N, False) and (Sha(G + PASTA + N) = ShaOrig);
end;

function DevolveTudo(G: String; Sempre: Boolean): Boolean;
var
  I: Integer;
begin
  InitLista;
  Result := True;
  for I := 0 to GetArrayLength(Lista) - 1 do
    Result := Devolve1(G, Lista[I], ShaO[I], ShaP[I], Sempre) and Result;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  G, Ruim: String;
  I: Integer;
begin
  Result := '';
  G := AddBackslash(WizardDirValue);
  if not JogoFechado(G) then begin
    Result := 'Não consegui abrir os arquivos do jogo para gravar. Feche o jogo e tente de novo. Nada foi alterado.';
    exit;
  end;
  Ruim := '';
  InitLista;
  for I := 0 to GetArrayLength(Lista) - 1 do
    if (Ruim = '') and not Guarda1(G, Lista[I], ShaO[I], ShaP[I]) then Ruim := Lista[I];
  if Ruim <> '' then begin
    if not FileExists(G + MARCA) then DelTree(G + 'PTBR_Traducao', True, True, True);
    Result := 'O arquivo "' + ExtractFileName(Ruim) + '" não é da versão para a qual a tradução foi feita' +
              ' (o jogo pode ter sido atualizado ou ter outra modificação), ou falta espaço em disco.' + #13#10#13#10 +
              'Nada foi alterado. Na Steam, use "Verificar integridade dos arquivos" e execute o instalador de novo.' +
              ' Se o erro continuar, o jogo foi atualizado e a tradução precisa ser ajustada.';
    exit;
  end;
  Mexeu := True;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  G: String;
  I: Integer;
  Ok: Boolean;
begin
  if CurStep <> ssPostInstall then exit;
  G := ExpandConstant('{app}\');
  InitLista;
  ExtractTemporaryFile('borda_patch.exe');
  ExtractTemporaryFile('dnlib.dll');
  if not Exec(ExpandConstant('{tmp}\borda_patch.exe'), '"' + G + GUARDA + GAMEEXE + '" "' + G + 'DustBorda.dll" "' + G + GAMEEXE + '"',
              ExpandConstant('{tmp}'), SW_HIDE, ewWaitUntilTerminated, I) or (I <> 0) then
    Log('borda_patch falhou: ' + IntToStr(I));
  Ok := True;
  for I := 0 to GetArrayLength(Lista) - 1 do
    if Ok then Ok := Sha(G + PASTA + Lista[I]) = ShaP[I];
  if not Ok then begin
    DevolveTudo(G, True);
    SuppressibleMsgBox('A tradução não foi gravada corretamente, e os arquivos do jogo voltaram ao original. Execute o instalador de novo.', mbError, MB_OK, IDOK);
    exit;
  end;
  for I := 0 to GetArrayLength(Lista) - 1 do
    SetIniString('sha1', Lista[I], ShaP[I], G + MARCA);
  Pronto := True;
end;

// a caixa do LEIAME cobria a faixa de créditos
procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID = wpFinished then WizardForm.RunList.Height := ScaleY(24);
end;

// instalação cancelada ou interrompida no meio: volta ao original (se já havia tradução instalada, ela fica)
procedure DeinitializeSetup;
var
  G: String;
begin
  if not Mexeu or Pronto then exit;
  G := AddBackslash(WizardDirValue);
  if not FileExists(G + MARCA) then DevolveTudo(G, True);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  G: String;
begin
  if CurUninstallStep <> usUninstall then exit;
  G := ExpandConstant('{app}\');
  while not (JogoFechado(G) and DevolveTudo(G, False)) do
    if SuppressibleMsgBox('Não foi possível restaurar os arquivos do jogo (talvez ele esteja aberto).' + #13#10#13#10 +
              'Feche o jogo e clique em OK para tentar de novo.', mbError, MB_OKCANCEL, IDCANCEL) <> IDOK then Abort;
end;
