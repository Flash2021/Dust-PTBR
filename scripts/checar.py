"""Confere texto/pt contra texto/en: chaves, codigos [X], quebras, letras sem glifo."""
import os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EN, PT = os.path.join(R, 'texto', 'en'), os.path.join(R, 'texto', 'pt')
def ler(p, sep='\t'):
    d = {}
    for l in open(p, encoding='utf-8-sig').read().split('\n'):
        if l.strip() and not l.startswith('#'):
            k, v = l.split(sep, 1); d[k.strip()] = v.strip()
    return d
def mapa(fn):
    L = open(os.path.join(R, 'analise', 'fonts', fn), encoding='utf-8').read().split('\n')
    return set(chr(int(x.split('\t')[0])) for x in L if '\t' in x)
ok = (mapa('SmallFontNoKern.txt') & mapa('BigFont.txt')) | set('ãõÃÔÕ')  # ãõÃÔÕ: acrescentadas na fonte
tot = feitos = 0; erros = 0
for fn in sorted(os.listdir(EN)):
    en = ler(os.path.join(EN, fn)); tot += len(en)
    p = os.path.join(PT, fn.replace('.tsv', '.txt'))
    if not os.path.exists(p): continue
    pt = ler(p, '='); feitos += len(pt)
    for k in pt:
        if k not in en: print(fn, k, 'CHAVE A MAIS'); erros += 1
    for k, v in en.items():
        if k not in pt: print(fn, k, 'FALTA'); erros += 1; continue
        t = pt[k]
        a = sorted(re.findall(r'\[[A-Z0-9_]+\]', v)); b = sorted(re.findall(r'\[[A-Z0-9_]+\]', t))
        if a != b: print(fn, k, 'CODIGOS', a, b); erros += 1
        for q in ('\\r\\n', '\\n'):
            if v.count(q) != t.count(q): print(fn, k, 'QUEBRAS', q, v.count(q), t.count(q)); erros += 1; break
        bad = set(t) - ok
        if bad: print(fn, k, 'SEM GLIFO', bad); erros += 1
        if re.search(r'\b(tu|teu|tua|contigo|vós)\b', t, re.I): print(fn, k, 'PT-PT?', t[:60])
print(f'{feitos}/{tot} linhas traduzidas, {erros} problemas')
