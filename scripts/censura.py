"""Lista lado a lado (EN | PT) as linhas do original com palavrão, insulto, violência, morte ou sexo."""
import os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
pal = r"damn|hell\b|bastard|crap|\bass\b|asses|bloody|bitch|shit|piss|stupid|idiot|moron|fool|dumb|freak|creep|jerk|suck|ugly|fat\b|kill|murder|slaughter|die\b|dies|dead|death|blood|corpse|massacre|butcher|torture|gut|rip|slit|stab|burn(ed)? alive|genocide|sexy|naked|kiss|hot\b|breast|butt|gods?\b|hate|shut up|screw|heck|darn|geez|gosh|sod|pervert|lewd|rape|slave"
rx = re.compile(pal, re.I)
def ler(p, sep):
    d = {}
    for l in open(p, encoding='utf-8-sig').read().split('\n'):
        if l.strip() and not l.startswith('#'):
            k, v = l.split(sep, 1); d[k.strip()] = v.strip()
    return d
out = []
for fn in sorted(os.listdir(os.path.join(R, 'texto', 'en'))):
    en = ler(os.path.join(R, 'texto', 'en', fn), '\t'); pt = ler(os.path.join(R, 'texto', 'pt', fn.replace('.tsv', '.txt')), '=')
    for k, v in en.items():
        if rx.search(v) and not fn.startswith('Strings_Credits'):
            out.append(f'[{fn[:-4]} {k}]\nEN: {v}\nPT: {pt.get(k)}\n')
open(os.path.join(R, 'analise', 'censura.txt'), 'w', encoding='utf-8').write('\n'.join(out))
print(len(out), 'linhas')
