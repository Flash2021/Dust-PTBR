; Instalador da tradução PT-BR de Charlie Murder (Steam)
; Compilar: ISCC.exe CharlieMurder_PTBR.iss   (antes: scripts\montar.py e scripts\monta_instalador.py)
; Troca 5 arquivos: CharlieMurder.exe (textos fixos passam a vir do recurso), pt\CharlieMurder.resources.dll
; (todo o texto PT-BR) e 3 texturas em Content\gfx (faixas, pichação, painéis do final).
; Originais em PTBR_Traducao\original. Desinstalar devolve os originais.

#define AppVer "1.0"
#define Repo "CharlieMurder-PTBR"

#ifdef Teste
  #define MeuId "{{53B9EC45-0000-4C9B-A1EC-6D13F43130AA}"
#else
  #define MeuId "{{53B9EC45-6370-4C9B-A1EC-6D13F4313614}"
#endif

[Setup]
AppId={#MeuId}
AppName=Charlie Murder - Tradução PT-BR
AppVersion={#AppVer}
AppVerName=Charlie Murder - Tradução PT-BR {#AppVer}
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
UninstallDisplayName=Charlie Murder - Tradução PT-BR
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
OutputBaseFilename=CharlieMurder_Traducao_PTBR_v{#AppVer}
#endif
ShowLanguageDialog=no

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
WelcomeLabel2=Este assistente vai instalar em Charlie Murder (versão Steam) a tradução para português do Brasil, feita a partir do inglês, o idioma original do jogo. Ela substitui o português antigo que vinha com o jogo.%n%nTextos: falas, e-mails, posts dos fãs no Squ.iddl.us, itens, habilidades, menus, tutoriais e conquistas, além das faixas das lutas (LIBERADO, BRIGA!, OBLITERADOS!...), da pichação CHARLIE / CULPADO e dos painéis do final.%n%nFeche o jogo antes de continuar.
FinishedHeadingLabel=Tradução instalada!
FinishedLabel=É só abrir o jogo pela Steam. Com o Windows em português, o jogo já abre em português.%n%nWindows em outro idioma: na Steam, clique com o botão direito no jogo > Propriedades > Opções de inicialização e escreva: -lang pt%n%nO jogo salvo e as conquistas da Steam não são afetados. Se a Steam restaurar os arquivos, execute este instalador de novo.
FinishedLabelNoIcons=É só abrir o jogo pela Steam. Com o Windows em português, o jogo já abre em português.%n%nWindows em outro idioma: na Steam, clique com o botão direito no jogo > Propriedades > Opções de inicialização e escreva: -lang pt%n%nO jogo salvo e as conquistas da Steam não são afetados. Se a Steam restaurar os arquivos, execute este instalador de novo.
BeveledLabel=Tradução PT-BR: Flash21

[Files]
Source: "arquivos\*"; DestDir: "{app}"; Flags: ignoreversion uninsneveruninstall overwritereadonly recursesubdirs createallsubdirs
Source: "imagens\creditos.bmp"; DestDir: "{tmp}"; Flags: dontcopy
Source: "LEIAME.txt"; DestDir: "{app}\PTBR_Traducao"; Flags: ignoreversion isreadme

[UninstallDelete]
Type: filesandordirs; Name: "{app}\PTBR_Traducao"

[Code]
const
  GAMEDIR = 'Charlie Murder';
  GAMEEXE = 'CharlieMurder.exe';
  PASTA = '';
  GAM = 'Content\gfx\text.xnb';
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
  SetArrayLength(Lista, 5); SetArrayLength(ShaO, 5); SetArrayLength(ShaP, 5);
  Lista[0] := 'CharlieMurder.exe'; ShaO[0] := '34cfd635371b3524631f4a5bb6b223085e7bc8ff'; ShaP[0] := 'a248e34ad1fba87d5c972570986515fa8ddfe429';
  Lista[1] := 'pt\CharlieMurder.resources.dll'; ShaO[1] := '891aee4cea0db33b2055c19006e7977e46f4487b'; ShaP[1] := '47095ec9ab887587e391dc9628665a503dcc60a1';
  Lista[2] := 'Content\gfx\text.xnb'; ShaO[2] := '2f8fb450ae3bc913bdd9ae2ab63a857667d9fee0'; ShaP[2] := 'f2f106f61dec3d5b49c70ed08e2ba4742f445a40';
  Lista[3] := 'Content\gfx\mapblood.xnb'; ShaO[3] := 'e9c392540d4f0a14381e16b17bd48ad749b20c3c'; ShaP[3] := 'f7f3b69aa649539a3738d6d5202bc12baef48b9f';
  Lista[4] := 'Content\gfx\credits_good.xnb'; ShaO[4] := 'c8dcb20b34bba9cfca4317a6625adcacfa6ac3ff'; ShaP[4] := 'da097e10c86dcb221d7980cd14352cfe83be110e';
end;

function JogoEm(Dir: String): Boolean;
begin
  Result := FileExists(AddBackslash(Dir) + GAMEEXE) and
            FileExists(AddBackslash(Dir) + PASTA + GAM) and
            FileExists(AddBackslash(Dir) + 'FNA.dll');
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
    'Selecione o executável de Charlie Murder.',
    'Selecione o arquivo "' + GAMEEXE + '" que fica na pasta do jogo.' + #13#10 +
    'Na Steam: clique com o botão direito no jogo > Gerenciar > Ver arquivos locais.');
  ExePage.Add('Executável do jogo:', 'Charlie Murder|' + GAMEEXE + '|Executáveis (*.exe)|*.exe', '.exe');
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
      MsgBox('Não encontrei os arquivos do jogo (FNA.dll e a pasta Content) na pasta do executável escolhido.', mbError, MB_OK);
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
    if Result then Result := PodeGravar(G + PASTA + Lista[I]);
end;

// guarda o original; aceita: arquivo original, ou tradução já instalada com o original guardado
function Guarda1(G, N, ShaOrig, ShaPT: String): Boolean;
var
  S: String;
begin
  S := Sha(G + PASTA + N);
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
