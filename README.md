# Dust: An Elysian Tail — Tradução PT-BR

**Tradução PT-BR: Flash21** · versão 1.0 · para a versão Steam do jogo

## Baixar

👉 **[Baixe o instalador na página de Releases](https://github.com/Flash2021/Dust-PTBR/releases/latest)** (`Dust_Traducao_PTBR_v1.0.exe`).

1. Feche o jogo.
2. Execute o instalador. Ele encontra o jogo sozinho (ou selecione o `DustAET.exe` na pasta do jogo).
3. Abra o jogo pela Steam. Com o Windows em português, ele já abre em português.

Se a Steam restaurar os arquivos do jogo, é só executar o instalador de novo. Para remover, desinstale pelo Windows (Configurações > Aplicativos). Mais detalhes no [LEIAME](instalador/LEIAME.txt).

## Sobre a tradução

Tradução completa para português do Brasil, feita a partir do **inglês**, o idioma original do jogo, sem cortes nem suavizações.

- Falas da história e dos personagens, legendas das cenas em vídeo, missões, itens, receitas, bilhetes, mapa e lojas
- Menus, opções, controles, tutoriais, avisos e conquistas de dentro do jogo
- Letras ã, õ, Ã, Õ e Ô acrescentadas às fontes do jogo
- HUD de combate (CORRENTE!!!, DANO TOTAL!!!, INIMIGO, +BÔNUS) refeito com a mesma letra do original

As vozes continuam em inglês, com todas as falas legendadas em português. Continuam no original: o logotipo, os créditos e o que a Steam mostra fora do jogo.

### Correção da tela cheia

Em PCs atuais, a tela cheia original do jogo fica toda branca. O instalador corrige isso: a opção **Tela Cheia** passa a usar uma janela sem borda do tamanho do monitor, que fica igual a uma tela cheia. **Alt direito + Enter** e a opção em Configurações continuam alternando entre tela cheia e janela. O instalador aplica a correção no próprio `DustAET.exe` do jogador e acrescenta o `DustBorda.dll`; desinstalar devolve o exe original.

## Apoie o tradutor

A tradução é **gratuita**. Se ela te ajudou e você quiser apoiar o trabalho (totalmente opcional):

**LivePix: https://livepix.gg/flash21**

<img src="apoio_livepix.png" alt="QR code do LivePix de Flash21" width="220">

## O que tem neste repositório

Tudo o que é preciso para refazer ou corrigir a tradução, menos os arquivos do jogo: o texto original, as fontes e a textura do HUD são tirados do jogo instalado pela Steam por `scripts/prepara.sh`.

| Pasta | Conteúdo |
|---|---|
| `texto/pt/` | A tradução: um arquivo por recurso do jogo, `chave=valor` (`\n` e `\r\n` literais = quebra de linha) |
| `scripts/` | Conferência (`checar.py`, `censura.py`, `lado.py`), fontes (`fonte_pt.py`), HUD (`hud_textura.py`), correção da tela cheia (`DustBorda.cs`, `borda_patch.cs`), instalador e teste, e o código-fonte das ferramentas em C# |
| `ferramentas/` | `resx.exe` (lê os textos e monta o satélite pt), `xnbfont.exe` (lê fontes e texturas pelo XNA), `borda_patch.exe` (correção da tela cheia) e `dnlib.dll` (MIT) |
| `docs/` | Notas técnicas e, em `steam/`, o texto do guia da Steam |
| `instalador/` | Script do Inno Setup, modelo, LEIAME, ícone e faixa de créditos |

Encontrou um erro? Abra uma *issue* dizendo onde aparece e como está.

Guia na Steam: https://steamcommunity.com/sharedfiles/filedetails/?id=3866137582

## Como refazer a tradução a partir daqui

Requer Windows, Git Bash, Python 3.12 (`pip install -r requirements.txt`), Inno Setup 6, o XNA Framework 4.0 (vem com o jogo) e o jogo instalado pela Steam.

1. `bash scripts/prepara.sh` (ou com a pasta do jogo como argumento) — copia os originais para `backup/`, confere as assinaturas e extrai `texto/en/`, `analise/fonts/` e `analise/tex/`. Se a Steam tiver atualizado o jogo, ele avisa.
2. Corrija o que precisar em `texto/pt/` e rode `python scripts/checar.py`.
3. Satélite: `ferramentas/resx.exe sat backup/DustAET.exe backup/de/DustAET.resources.dll texto/pt pt saida/pt/DustAET.resources.dll`.
4. Fontes e HUD: `python scripts/fonte_pt.py` e `python scripts/hud_textura.py` (saem em `saida/content/`).
5. Tela cheia: `bash scripts/compila.sh` (gera `saida/borda/DustBorda.dll`; com `-todas` recompila também as ferramentas) e rode `ferramentas/borda_patch.exe backup/DustAET.exe saida/borda/DustBorda.dll saida/borda/DustAET.exe` (veja `docs/notas_tecnicas.md`).
6. `python scripts/imagens_instalador.py` (imagens do instalador, a partir da arte do jogo na biblioteca da Steam) e `python scripts/monta_instalador.py` (com `--versao 1.1` para mudar a versão) — atualiza as assinaturas no `.iss` e o LEIAME.
7. Compile `instalador/Dust_PTBR.iss` no Inno Setup 6 (`ISCC.exe`); o instalador sai em `instalador/saida/`. Para testar numa cópia do jogo, compile também com `/DTeste` e rode `bash scripts/testa.sh`.

Para voltar ao original, desinstale ou use "Verificar integridade dos arquivos" na Steam.

## Aviso

Tradução feita por fã, gratuita e sem vínculo com os autores do jogo.
Dust: An Elysian Tail é um jogo da Humble Hearts (Dean Dodrill); os direitos do jogo, dos textos e das imagens originais pertencem a eles.
Este repositório não contém o jogo nem arquivos dele: é preciso ter a versão Steam original.
