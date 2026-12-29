import sys,os,glob
base=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out=os.path.join(base,'analise','releitura')
for f in sorted(glob.glob(os.path.join(base,'texto','en','*.tsv'))):
    n=os.path.basename(f)[:-4]
    en={}
    for l in open(f,encoding='utf-8'):
        l=l.rstrip('\n')
        if '\t' in l:
            k,v=l.split('\t',1); en[k]=v
    pt={}
    for l in open(os.path.join(base,'texto','pt',n+'.txt'),encoding='utf-8'):
        l=l.rstrip('\n')
        if '=' in l:
            k,v=l.split('=',1); pt[k]=v
    with open(os.path.join(out,n+'.txt'),'w',encoding='utf-8') as o:
        for k in en:
            o.write(f"{k} E: {en[k]}\n{' '*len(k)} P: {pt.get(k,'??')}\n")
