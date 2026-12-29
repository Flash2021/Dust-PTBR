# Notas técnicas — Dust: An Elysian Tail PT-BR

## Texto
- O jogo é XNA 4 / .NET (x86). Os textos ficam em recursos `.resources` dentro do `DustAET.exe`.
- A tradução vai num assembly satélite **novo**, `pt\DustAET.resources.dll` (cultura `pt`), feito a partir do satélite alemão (`de\`) com dnlib, trocando os textos:
  `ferramentas/resx.exe sat backup/DustAET.exe backup/de/DustAET.resources.dll texto/pt pt saida/pt/DustAET.resources.dll`
- O .NET carrega sozinho o satélite `pt` quando o Windows está em português. Em culturas diferentes do inglês, o jogo usa as fontes `SmallFontNoKern` e `BigFont`.
- `texto/pt/<recurso>.txt`: `chave=valor` (`\n`/`\r\n` literais = quebra de linha). `python scripts/checar.py` compara com `texto/en/` (chaves, códigos `[X]`, quebras, letras sem desenho na fonte).
- Quem fala cada linha: em `data/dialogue/*.dsc` do jogo, depois de `\x07` + chave (`003_130`) vem o byte do retrato (0 = Ahrah, 10–19 = Dust, 20–29 = Fidget).

## Fontes e HUD
- `scripts/fonte_pt.py` acrescenta ã õ Ã Õ Ô às 3 fontes (til do ñ, circunflexo do Â) → `saida/content/Fonts/*.xnb` (sem compressão, Color).
- `scripts/hud_textura.py` refaz `content/gfx/ui/hud_elements_1.xnb` (CORRENTE!!!, DANO TOTAL!!!, INIMIGO, +BÔNUS) em Arial Bold Italic, a mesma letra do original.

## Correção da tela cheia
- A tela cheia exclusiva do XNA fica toda branca em PCs atuais. A opção passa a usar uma janela sem borda do tamanho do monitor.
- `scripts/DustBorda.cs` → `DustBorda.dll` (tira a borda com SetWindowLong e cobre o monitor com SetWindowPos).
- `scripts/borda_patch.cs` → `ferramentas/borda_patch.exe exe_original DustBorda.dll exe_saida`: troca no exe as chamadas `ToggleFullScreen` (6), `get_IsFullScreen` (6) e `ApplyChanges` (3) do `GraphicsDeviceManager` pelas do DustBorda. O resultado é sempre o mesmo arquivo (SHA-1 conferido pelo instalador).
- O instalador **não** leva o exe do jogo: ele roda o `borda_patch.exe` no PC do jogador, em cima do exe original guardado.

## Compilar as ferramentas
`C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -platform:x86`, com referência a `ferramentas\dnlib.dll` (resx, borda_patch) e às DLLs do XNA 4 em `C:\Windows\Microsoft.NET\assembly\GAC_32\Microsoft.Xna.Framework*\v4.0_4.0.0.0__842cf8be1de50553\` (DustBorda, xnbfont).
- Recompilar `DustBorda.dll` muda o SHA-1 dela (o `csc` antigo grava data e GUID); o exe corrigido continua igual. `monta_instalador.py` pega a assinatura nova sozinho.
