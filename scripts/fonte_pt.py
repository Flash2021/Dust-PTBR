"""Acrescenta ã õ Ã Ô Õ às fontes do jogo, montadas com as letras originais
(til do ñ, circunflexo do Â), e grava XNB SpriteFont sem compressão.

Uso: python fonte_pt.py   (precisa de analise/fonts/*.txt/.png de: xnbfont dump)
Saída: saida/content/Fonts/<nome>.xnb e imagens/fontes/<nome>_novas.png
"""
import os, struct, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fonte_lib import ler, R

FONTES = ['SmallFontNoKern', 'SmallFont', 'BigFont']
SAIDA = os.path.join(R, 'saida', 'content', 'Fonts')
PREV = os.path.join(R, 'imagens', 'fontes')


def tinta(a):
    """linhas/colunas com alfa > 0 de um recorte (array HxWx4)."""
    m = a[:, :, 3] > 0
    rows = np.where(m.any(1))[0]; cols = np.where(m.any(0))[0]
    return rows, cols


def recorte(img, gl, ch):
    x, y, w, h = gl[ch]['g']
    return np.array(img.crop((x, y, x + w, y + h)))


def acento(img, gl, comp, base):
    """parte de 'comp' acima do topo do corpo de 'base' (mesma origem de linha).
    Devolve (array do acento, linha absoluta do topo, centro x absoluto)."""
    a = recorte(img, gl, comp); cy = gl[comp]['c'][1]; cx = gl[comp]['c'][0]
    b = recorte(img, gl, base); by = gl[base]['c'][1]
    corte = by - cy  # linhas do composto acima do corpo
    acc = a[:max(corte, 0)]
    rows, cols = tinta(acc)
    acc = acc[rows[0]:rows[-1] + 1, cols[0]:cols[-1] + 1]
    # centro do corpo do composto, para alinhar o acento a ele
    corpo = a[corte:]
    _, ccols = tinta(corpo)
    centro_corpo = (ccols[0] + ccols[-1]) / 2.0
    centro_acc = (cols[0] + cols[-1]) / 2.0
    return acc, cy + rows[0], centro_acc - centro_corpo


def compor(img, gl, base, acc, topo_acc, desloc):
    """põe 'acc' sobre a letra 'base'; topo_acc = linha absoluta (na célula) do topo do acento."""
    b = recorte(img, gl, base); bx, by = gl[base]['c'][0], gl[base]['c'][1]
    _, bcols = tinta(b)
    centro_b = (bcols[0] + bcols[-1]) / 2.0
    ah, aw = acc.shape[:2]
    ax = int(round(centro_b + desloc - (aw - 1) / 2.0))  # coluna do acento no sistema da base
    left = min(0, ax); right = max(b.shape[1], ax + aw)
    top = min(by, topo_acc)
    H = max(by + b.shape[0], topo_acc + ah) - top
    W = right - left
    out = np.zeros((H, W, 4), np.uint8)
    out[by - top:by - top + b.shape[0], -left:-left + b.shape[1]] = b
    reg = out[topo_acc - top:topo_acc - top + ah, ax - left:ax - left + aw]
    np.maximum(reg, acc, out=reg)
    cx = bx + left
    return out, cx, top


def novas_letras(img, gl):
    novos = {}
    # til minúsculo (do ñ) e circunflexo maiúsculo (do Â), na posição original
    til, til_top, til_d = acento(img, gl, 'ñ', 'n')
    circ, circ_top, circ_d = acento(img, gl, 'Â', 'A')
    # topo do acento maiúsculo: o mesmo do circunflexo do Â; o til ocupa a parte de baixo dessa faixa
    circ_bot = circ_top + circ.shape[0]
    til_up_top = circ_bot - til.shape[0]
    for ch, base, acc, top, d in [('ã', 'a', til, til_top, til_d), ('õ', 'o', til, til_top, til_d),
                                  ('Ã', 'A', til, til_up_top, 0.0), ('Õ', 'O', til, til_up_top, 0.0),
                                  ('Ô', 'O', circ, circ_top, circ_d)]:
        arr, cx, cy = compor(img, gl, base, acc, top, d)
        k = list(gl[base]['k'])
        c = [cx, cy, arr.shape[1], gl[base]['c'][3]]
        # mantém o avanço da letra base: k = (antes, largura, depois); compensa se o recorte cresceu
        dw = arr.shape[1] - gl[base]['g'][2]
        k = [k[0], k[1] + dw, k[2] - dw] if dw else k
        novos[ch] = dict(arr=arr, c=c, k=k)
    return novos


def w7(n):
    b = bytearray()
    while True:
        x = n & 0x7f; n >>= 7
        b.append(x | (0x80 if n else 0))
        if not n: return bytes(b)


def wstr(s):
    e = s.encode('utf-8'); return w7(len(e)) + e


PK = 'Version=4.0.0.0, Culture=neutral, PublicKeyToken=842cf8be1de50553'
READERS = [
    'Microsoft.Xna.Framework.Content.SpriteFontReader, Microsoft.Xna.Framework.Graphics, ' + PK,
    'Microsoft.Xna.Framework.Content.Texture2DReader, Microsoft.Xna.Framework.Graphics, ' + PK,
    'Microsoft.Xna.Framework.Content.ListReader`1[[Microsoft.Xna.Framework.Rectangle, Microsoft.Xna.Framework, ' + PK + ']]',
    'Microsoft.Xna.Framework.Content.RectangleReader',
    'Microsoft.Xna.Framework.Content.ListReader`1[[System.Char, mscorlib, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089]]',
    'Microsoft.Xna.Framework.Content.CharReader',
    'Microsoft.Xna.Framework.Content.ListReader`1[[Microsoft.Xna.Framework.Vector3, Microsoft.Xna.Framework, ' + PK + ']]',
    'Microsoft.Xna.Framework.Content.Vector3Reader',
]


def gravar_xnb(path, tex, ordem, glyph, crop, kern, linesp, spacing, default):
    body = bytearray()
    body += w7(len(READERS))
    for r in READERS: body += wstr(r) + struct.pack('<i', 0)
    body += w7(0)          # recursos compartilhados
    body += w7(1)          # SpriteFontReader
    h, w = tex.shape[:2]
    body += w7(2) + struct.pack('<iIII', 0, w, h, 1) + struct.pack('<I', w * h * 4) + tex.tobytes()  # Color, 1 mip
    body += w7(3) + struct.pack('<i', len(ordem))
    for ch in ordem: body += struct.pack('<4i', *glyph[ch])
    body += w7(3) + struct.pack('<i', len(ordem))
    for ch in ordem: body += struct.pack('<4i', *crop[ch])
    body += w7(5) + struct.pack('<i', len(ordem))
    for ch in ordem: body += ch.encode('utf-8')
    body += struct.pack('<i', linesp) + struct.pack('<f', spacing)
    body += w7(7) + struct.pack('<i', len(ordem))
    for ch in ordem: body += struct.pack('<3f', *kern[ch])
    if default is None: body += b'\x00'
    else: body += b'\x01' + default.encode('utf-8')
    head = b'XNBw' + bytes([5, 0x01])
    data = head + struct.pack('<I', len(head) + 4 + len(body)) + body
    open(path, 'wb').write(data)


def processa(nome):
    info, gl, ordem, img = ler(nome)
    novos = novas_letras(img, gl)
    a = np.array(img)
    H, W = a.shape[:2]
    # faixa nova embaixo da textura
    alt = max(n['arr'].shape[0] for n in novos.values()) + 4
    tex = np.zeros((H + alt, W, 4), np.uint8); tex[:H] = a
    glyph = {ch: gl[ch]['g'] for ch in ordem}; crop = {ch: gl[ch]['c'] for ch in ordem}; kern = {ch: gl[ch]['k'] for ch in ordem}
    x = 2
    for ch, n in novos.items():
        arr = n['arr']; h, w = arr.shape[:2]
        tex[H + 2:H + 2 + h, x:x + w] = arr
        glyph[ch] = [x, H + 2, w, h]; crop[ch] = n['c']; kern[ch] = n['k']
        x += w + 3
    todos = sorted(set(ordem) | set(novos), key=ord)
    d = info.get('Default', 'none')
    default = None if d == 'none' else chr(int(d))
    os.makedirs(SAIDA, exist_ok=True)
    gravar_xnb(os.path.join(SAIDA, nome + '.xnb'), tex, todos, glyph, crop, kern,
               int(info['LineSpacing']), float(info['Spacing']), default)
    # prévia: letras base e novas, ampliadas
    os.makedirs(PREV, exist_ok=True)
    pares = [('a', 'ã'), ('o', 'õ'), ('A', 'Ã'), ('O', 'Õ'), ('O', 'Ô'), ('Â', 'Ê'), ('ñ', 'á')]
    tiles = []
    src = Image.fromarray(tex)
    for p in pares:
        for ch in p:
            gx, gy, gw, gh = glyph[ch]; cy = crop[ch][1]
            t = Image.new('RGBA', (gw + 4, int(info['LineSpacing']) + 10), (40, 40, 60, 255))
            t.alpha_composite(src.crop((gx, gy, gx + gw, gy + gh)), (2, cy))
            tiles.append(t)
    Wt = sum(t.size[0] + 4 for t in tiles); Ht = tiles[0].size[1]
    sheet = Image.new('RGBA', (Wt, Ht), (0, 0, 0, 255)); xx = 0
    for t in tiles: sheet.paste(t, (xx, 0)); xx += t.size[0] + 4
    sheet.resize((Wt * 3, Ht * 3), Image.NEAREST).save(os.path.join(PREV, nome + '_novas.png'))
    print(nome, 'letras novas:', ''.join(novos), 'textura', tex.shape[1], 'x', tex.shape[0])


if __name__ == '__main__':
    for f in FONTES: processa(f)
