"""Traduz os textos desenhados em gfx/ui/hud_elements_1 (HIT CHAIN!!!, TOTAL DAMAGE!!!, ENEMY, +BONUS).

Entrada: analise/tex/gfx__ui__hud_elements_1.png (dump exato da textura, RGBA premultiplicado: xnbfont tex)
Saída:   saida/content/gfx/ui/hud_elements_1.xnb  e  imagens/hud/ (prévias, comparação com o original)

Os textos são refeitos em Arial Bold Italic (o mesmo desenho das letras originais: confira em
imagens/hud/comparacao.png, onde o inglês é redesenhado pelo mesmo processo ao lado do original),
com o degradê de cor copiado linha a linha do original e o contorno preto de 1 px.
"""
import os, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFont

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(R, 'analise', 'tex', 'gfx__ui__hud_elements_1.png')
OUT = os.path.join(R, 'saida', 'content', 'gfx', 'ui', 'hud_elements_1.xnb')
PREV = os.path.join(R, 'imagens', 'hud')
FONTE = 'C:/Windows/Fonts/arialbi.ttf'
SS = 8  # supersampling


def cores_linhas(a, x0, x1, y0, y1, lim=110):
    """cor média das letras (pixels claros) em cada linha y0..y1-1."""
    out = []
    for y in range(y0, y1):
        row = a[y, x0:x1].astype(int)
        m = (row[:, :3].mean(1) > lim) & (row[:, 3] > 200)
        out.append(row[m][:, :3].mean(0) if m.any() else np.array([255, 255, 255]))
    return np.array(out)


def render(texto, cap, larg_max, condensar=1.0, forcar=0):
    """cobertura (float 0..1) do texto, altura de maiúscula = cap px; devolve (mask, topo_rel_baseline)."""
    f0 = ImageFont.truetype(FONTE, 100)
    hb = f0.getbbox('H')
    size = 100 * cap * SS / (hb[3] - hb[1])
    f = ImageFont.truetype(FONTE, int(round(size)))
    bb = f.getbbox(texto)
    W, H = bb[2] - bb[0] + 4 * SS, bb[3] - bb[1] + 4 * SS
    im = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(im)
    d.text((2 * SS - bb[0], 2 * SS - bb[1]), texto, font=f, fill=255)
    base = 2 * SS - bb[1] + f.getbbox('H')[3]  # linha de base no canvas grande
    a = np.array(im)
    cols = np.where(a.max(0) > 0)[0]
    a = a[:, cols[0]:cols[-1] + 1]
    w = a.shape[1] / SS * condensar
    if w > larg_max:
        w = larg_max
    if forcar:
        w = forcar
    # alinha a linha de base a um múltiplo de SS
    top_pad = (SS - base % SS) % SS
    a = np.pad(a, ((top_pad, (-(a.shape[0] + top_pad)) % SS), (0, 0)))
    base += top_pad
    h = a.shape[0] // SS
    small = Image.fromarray(a).resize((max(1, int(round(w))), h), Image.LANCZOS)
    m = np.array(small).astype(float) / 255.0
    return m, base // SS  # linha de base (índice da linha logo abaixo das letras)


def dilata(m, r=1):
    out = m.copy()
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            sh = np.zeros_like(m)
            ys = slice(max(0, dy), m.shape[0] + min(0, dy)); yd = slice(max(0, -dy), m.shape[0] + min(0, -dy))
            xs = slice(max(0, dx), m.shape[1] + min(0, dx)); xd = slice(max(0, -dx), m.shape[1] + min(0, -dx))
            sh[ys, xs] = m[yd, xd]
            out = np.maximum(out, sh)
    return out


def escreve(a, texto, x, base, cap, cores, larg_max, contorno=1, condensar=1.0, forcar=0):
    """desenha texto com contorno preto; base = linha logo abaixo das letras; cores = cor por linha (topo..base)."""
    m, b = render(texto, cap, larg_max, condensar, forcar)
    P = contorno + 1
    m = np.pad(m, P)
    b += P
    out = dilata(np.clip(m * 2.5, 0, 1), contorno)
    y0 = base - b; x0 = x - P
    h, w = m.shape
    reg = a[y0:y0 + h, x0:x0 + w].astype(float)
    # contorno preto (premultiplicado: rgb escurece, alfa sobe)
    al = out[..., None]
    reg[..., :3] = reg[..., :3] * (1 - al)
    reg[..., 3] = reg[..., 3] * (1 - out) + 255 * out
    # cor da letra por linha
    col = np.zeros((h, 3))
    for yy in range(h):
        i = yy - (b - cap)
        i = min(max(i, 0), len(cores) - 1)
        col[yy] = cores[i]
    reg[..., :3] = reg[..., :3] * (1 - m[..., None]) + col[:, None, :] * m[..., None]
    a[y0:y0 + h, x0:x0 + w] = np.clip(reg + 0.5, 0, 255).astype(np.uint8)
    return w - 2 * P


def gravar_tex_xnb(path, a):
    PK = 'Version=4.0.0.0, Culture=neutral, PublicKeyToken=842cf8be1de50553'
    rd = 'Microsoft.Xna.Framework.Content.Texture2DReader, Microsoft.Xna.Framework.Graphics, ' + PK
    e = rd.encode('utf-8')
    n = len(e); ln = bytearray()
    while True:
        x = n & 0x7f; n >>= 7; ln.append(x | (0x80 if n else 0))
        if not n: break
    body = bytes([1]) + bytes(ln) + e + struct.pack('<i', 0) + bytes([0]) + bytes([1])
    h, w = a.shape[:2]
    body += struct.pack('<iIII', 0, w, h, 1) + struct.pack('<I', w * h * 4) + a.tobytes()
    head = b'XNBw' + bytes([5, 0x01])
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'wb').write(head + struct.pack('<I', len(head) + 4 + len(body)) + body)


def zoom(a, box, s):
    c = Image.fromarray(a).crop(box)
    bg = Image.new('RGBA', c.size, (70, 70, 100, 255))
    # premultiplicado -> composição sobre o fundo
    arr = np.array(c).astype(float); bgc = np.array(bg).astype(float)
    comp = arr[..., :3] + bgc[..., :3] * (1 - arr[..., 3:] / 255.0)
    return Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8)).resize((c.size[0] * s, c.size[1] * s), Image.NEAREST)


def limpa_placa_inimigo(a):
    """apaga ENEMY repetindo uma coluna limpa da placa (a placa é igual na horizontal)."""
    col = a[124:138, 366].copy()
    for x in range(369, 413):
        a[124:138, x] = col


def circunflexo(a, x_centro, y_topo):
    """^ branco de 3 linhas com contorno preto, no estilo das letras de +BONUS."""
    m = np.zeros((3, 7))
    m[0, 3] = 1; m[0, 2] = .5; m[0, 4] = .5
    m[1, 2] = 1; m[1, 4] = 1; m[1, 1] = .4; m[1, 5] = .4
    m[2, 1] = 1; m[2, 5] = 1
    m = np.pad(m, 1)
    out = dilata(m, 1)
    y0, x0 = y_topo - 1, x_centro - 4
    h, w = m.shape
    reg = a[y0:y0 + h, x0:x0 + w].astype(float)
    reg[..., :3] *= (1 - out[..., None]); reg[..., 3] = reg[..., 3] * (1 - out) + 255 * out
    reg[..., :3] = reg[..., :3] * (1 - m[..., None]) + 235 * m[..., None]
    a[y0:y0 + h, x0:x0 + w] = np.clip(reg, 0, 255).astype(np.uint8)


def textos(a, en=False):
    """aplica os textos (en=True redesenha o inglês, só para comparar com o original)."""
    o = a.copy()
    ciano = cores_linhas(o, 100, 192, 290, 300)
    amarelo = cores_linhas(o, 100, 192, 306, 313)
    inimigo = cores_linhas(o, 372, 410, 128, 135)
    # apaga os textos antigos da asa (fundo preto, como o bloco original)
    o[288:302, 101:191, :3] = 0; o[288:302, 101:191, 3] = 255
    o[304:314, 99:190, :3] = 0; o[304:314, 99:190, 3] = 255
    t1, t2, t3 = ('HIT CHAIN!!!', 'TOTAL DAMAGE!!!', 'ENEMY') if en else ('CORRENTE!!!', 'DANO TOTAL!!!', 'INIMIGO')
    escreve(o, t1, 103, 300, 10, ciano, 86)
    escreve(o, t2, 101, 313, 7, amarelo, 88, forcar=0 if en else render('TOTAL DAMAGE!!!', 7, 88)[0].shape[1])
    limpa_placa_inimigo(o)
    w = render(t3, 7, 38)[0].shape[1]
    escreve(o, t3, 391 - w // 2, 135, 7, inimigo, 38)
    return o


def main():
    a = np.array(Image.open(SRC).convert('RGBA'))
    os.makedirs(PREV, exist_ok=True)
    pt = textos(a)
    # +BÔNUS: só o circunflexo sobre o O original
    pt_bonus_x = int(os.environ.get('BONUS_O_X', '381'))
    if pt_bonus_x:
        circunflexo(pt, pt_bonus_x, int(os.environ.get('BONUS_O_Y', '277')))
    en = textos(a, en=True)
    boxes = [(92, 282, 200, 318, 6), (355, 120, 425, 140, 8), (300, 268, 445, 300, 5)]
    for i, (x0, y0, x1, y1, s) in enumerate(boxes):
        ims = [zoom(a, (x0, y0, x1, y1), s), zoom(en, (x0, y0, x1, y1), s), zoom(pt, (x0, y0, x1, y1), s)]
        W = ims[0].size[0]; H = ims[0].size[1]
        sheet = Image.new('RGB', (W, H * 3 + 8), (0, 0, 0))
        for j, im in enumerate(ims): sheet.paste(im, (0, j * (H + 4)))
        sheet.save(os.path.join(PREV, f'comparacao_{i}.png'))
    gravar_tex_xnb(OUT, pt)
    Image.fromarray(pt).save(os.path.join(PREV, 'hud_elements_1_pt.png'))
    print('ok', OUT)


if __name__ == '__main__':
    main()
