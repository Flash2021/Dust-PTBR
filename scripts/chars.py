import sys
for fn in sys.argv[1:]:
    L=open(fn).read().split('\n')
    i=[k for k,x in enumerate(L) if x.startswith('#characterMap')][0]; n=int(L[i].split()[1])
    cs=[chr(int(x)) for x in L[i+1:i+1+n]]
    need='áàâãéêíóôõúüçÁÀÂÃÉÊÍÓÔÕÚÜÇºª'
    print(fn,'faltam:',[hex(ord(c)) for c in need if c not in cs],'latin:',[hex(ord(c)) for c in cs if 0x7f<ord(c)<0x250])
