"""Leitura dos dados de fonte despejados por xnbfont dump (analise/fonts/<nome>.txt/.png)."""
import os
from PIL import Image
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def ler(nome, pasta=None):
    pasta = pasta or os.path.join(R, 'analise', 'fonts')
    L = open(os.path.join(pasta, nome + '.txt'), encoding='utf-8').read().split('\n')
    info = {}
    gl = {}
    ordem = []
    for l in L:
        if not l: continue
        if '\t' in l:
            c, g, cr, k = l.split('\t')
            ch = chr(int(c))
            gl[ch] = dict(g=list(map(int, g.split())), c=list(map(int, cr.split())), k=list(map(float, k.split())))
            ordem.append(ch)
        else:
            a, b = l.split('=', 1); info[a] = b
    img = Image.open(os.path.join(pasta, nome + '.png')).convert('RGBA')
    return info, gl, ordem, img
