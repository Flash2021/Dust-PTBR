"""Imagens do instalador com a arte do próprio jogo (biblioteca da Steam, app 236090):
capa vertical em cima, sobre a cena da floresta desfocada; miniatura = Dust na floresta.
icone.ico e creditos.bmp são os de todos os projetos Flash21.
uso: python scripts/imagens_instalador.py ["pasta da Steam"]  (padrão: C:/Program Files (x86)/Steam)
as imagens prontas já estão em instalador/imagens/; só precisa rodar para refazê-las"""
import os, sys
from PIL import Image, ImageFilter
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L = os.path.join(sys.argv[1] if len(sys.argv) > 1 else 'C:/Program Files (x86)/Steam', 'appcache', 'librarycache', '236090') + '/'
h = Image.open(L + 'library_hero.jpg').convert('RGB')
capa = Image.open(L + 'library_600x900.jpg').convert('RGB')
W, H = 410, 785
can = h.crop((560, 300, 970, 1080)).resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(6))
c = capa.resize((W, round(capa.height * W / capa.width)), Image.LANCZOS)
m = Image.linear_gradient('L').rotate(180).resize(c.size).point(lambda v: min(255, v * 3))
can.paste(c, (0, 0), m)
can.save('instalador/imagens/wizard.bmp')
h.crop((590, 540, 990, 940)).resize((138, 138), Image.LANCZOS).save('instalador/imagens/wizard_pequena.bmp')
print('ok')
