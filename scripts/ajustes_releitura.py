import os
base=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'texto','pt')
ed={
 'Dialogue_Events':{'506_020':'Isso não fica perto dos vulcões Everdawn, fica?',
                    '700_180':'É só isso que importa! Todas aquelas pessoas que eu matei, Fidget... Como eu poderia me redimir em apenas alguns dias?'},
 'Dialogue_Bram':{'004_050':'Sinto muito, Prefeito Bram, mas não havia nenhum. A criatura que atacou a vila era algum tipo de lagarto. Usava uma armadura estranha. Dizia se chamar Fuse.'},
 'Dialogue_Elder':{'000_Option_0':'Isso é tudo o que restou?','003_140':'É, e você estava ERRADO.'},
 'Dialogue_Blop':{'000_000':'Ora, opa, grandalhão! Tô ouvindo direito a fofoca daqui? Ocê e o seu mangusto voador vão salvar a nossa vila?'},
 'Dialogue_OldGappy':{'000_020':'Fiquei sabendo que ocês dois tão ajudando o PoPop. Ele tá muito mal.'},
 'Dialogue_Lady':{'242_060':'Ele conhecia o seu General e, se você o ajudar, ele estará disposto a ajudar você na sua missão de acabar com a campanha do Gaius.'},
}
for f,d in ed.items():
    p=os.path.join(base,f+'.txt'); L=open(p,encoding='utf-8').read().split('\n'); n=0
    for i,l in enumerate(L):
        k=l.split('=',1)[0]
        if k in d: L[i]=k+'='+d[k]; n+=1
    assert n==len(d),(f,n)
    open(p,'w',encoding='utf-8',newline='').write('\n'.join(L))
# trocadilho do bilhete 002
p=os.path.join(base,'Strings_Notes.txt'); s=open(p,encoding='utf-8').read()
old='palavras que soam como "gordo" e "beterrabas"'; assert s.count(old)==1
open(p,'w',encoding='utf-8',newline='').write(s.replace(old,'palavras que soam como "bati" e "dão"'))
print('ok')
