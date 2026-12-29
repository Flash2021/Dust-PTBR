"""Gera texto/pt/Strings_Credits.txt trocando só os rótulos em inglês (nomes ficam)."""
import os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
en = {}
for l in open(os.path.join(R, 'texto', 'en', 'Strings_Credits.tsv'), encoding='utf-8').read().split('\n'):
    if l: k, v = l.split('\t', 1); en[k] = v
T = [
 ('A Game by Dean Dodrill', 'Um Jogo de Dean Dodrill'),
 ('Music & Sound', 'Música e Som'), ('Additional Music', 'Música Adicional'),
 ('Voice Direction & Casting', 'Direção de Voz e Elenco'), ('asst.', 'assist.'),
 ('Story & Writing', 'História e Roteiro'), ('Cast\\r\\n', 'Elenco\\r\\n'),
 ('Elder Gray Eyes', 'Ancião Olhos Cinzentos'), ('Mayor Bram', 'Prefeito Bram'), ('Baron Kane', 'Barão Kane'),
 ('Shopkeeper Mordecai', 'Lojista Mordecai'), ('Old Gappy', 'Velho Gappy'),
 ('Commander - ', 'Comandante - '), ('Soldier - Curtis', 'Soldado - Curtis'), ('Merchant Sereth', 'Mercador Sereth'),
 ('Moonblood Soldier', 'Soldado Moonblood'),
 ('Special Thanks for their Contributions and Inspiration', 'Agradecimentos Especiais pelas Contribuições e Inspiração'),
 ('Dean Dodrill would like to thank:', 'Dean Dodrill agradece:'),
 ('Microsoft Studios and the XBLA Team', 'à Microsoft Studios e à Equipe XBLA'),
 ('The XNA Development Community', 'à Comunidade de Desenvolvimento XNA'),
 ('All of my generous Playtesters', 'a todos os meus generosos Testadores'),
 ('My wife, children and family', 'à minha esposa, aos meus filhos e à minha família'),
 ('And to an everloving God', 'E a um Deus de amor eterno'),
 ('HyperDuck SoundWorks would like to thank:', 'A HyperDuck SoundWorks agradece:'),
 ('Their friends and family for all their support and understanding, Kevin Carville for his advice and feedback over the last year, Michael Carville for an amazing logo, and Dean, for being such an inspiration throughout this project, and a good friend.',
  'aos amigos e à família por todo o apoio e compreensão, a Kevin Carville pelos conselhos e opiniões ao longo do último ano, a Michael Carville por um logotipo incrível e a Dean, por ter sido uma enorme inspiração durante todo este projeto, e um bom amigo.'),
 ('Alex Kain would like to thank:', 'Alex Kain agradece:'),
 ('Mom, Dad, Jen, Care, Rachel, Sean, David, the Venan Crew, and all family and friends near and far.',
  'à mãe, ao pai, a Jen, Care, Rachel, Sean, David, à Venan Crew e a toda a família e amigos, perto e longe.'),
 ('Alex Brandon would like to give thanks:', 'Alex Brandon agradece:'),
 ('For the love and patience of my family:', 'pelo amor e pela paciência da minha família:'),
 ('Toon Platoon Casting would like to extend a special thanks to:', 'A Toon Platoon Casting faz um agradecimento especial a:'),
 ('Xbox LIVE Arcade Team', 'Equipe Xbox LIVE Arcade'),
 ('\\r\\nLead Producer\\r\\n', '\\r\\nProdutor-Chefe\\r\\n'), ('\\r\\nProducer\\r\\n', '\\r\\nProdutor\\r\\n'),
 ('Senior Test Lead', 'Líder de Testes Sênior'), ('\\r\\nLead Tester\\r\\n', '\\r\\nTestador-Chefe\\r\\n'),
 ('Design Team', 'Equipe de Design'), ('Development Team', 'Equipe de Desenvolvimento'),
 ('Release Management', 'Gestão de Lançamento'), ('Executive Producer', 'Produtor Executivo'),
 ('Senior Director, XBLA Publishing', 'Diretor Sênior, Publicação XBLA'), ('Business Development', 'Desenvolvimento de Negócios'),
 ('Portfolio Director', 'Diretor de Portfólio'), ('Product Manager', 'Gerente de Produto'), ('\\r\\nMarketing\\r\\n', '\\r\\nMarketing\\r\\n'),
 ('Community Manager', 'Gerente de Comunidade'), ('Europe Localization Team', 'Equipe de Localização da Europa'),
 ('Asia Localization Team', 'Equipe de Localização da Ásia'), ('User Research Team', 'Equipe de Pesquisa com Usuários'),
 ('User Research Lead', 'Líder de Pesquisa com Usuários'), ('User Researcher', 'Pesquisadora de Usuários'),
 ('Software Development Engineer in Test', 'Engenheiro de Desenvolvimento de Software em Testes'),
 ('Software Test Engineers', 'Engenheiros de Testes de Software'), ('Software Engineer', 'Engenheiro de Software'),
 ('Test Associates', 'Assistentes de Testes'), ('Test Leads', 'Líderes de Testes'), ('\\r\\nTest Lead\\r\\n', '\\r\\nLíder de Testes\\r\\n'),
 ('Test PM', 'Gerente de Testes'), ('Test Lead', 'Líder de Testes'), ('Translation PM', 'Gerente de Tradução'), (', PM\\r\\n', ', Gerente de Projeto\\r\\n'),
 ('Production Manager', 'Gerente de Produção'), ('Project Manager', 'Gerente de Projeto'), ('Tester', 'Testador'),
 ('\\r\\nSpecial Thanks\\r\\n', '\\r\\nAgradecimentos Especiais\\r\\n'), ('PC Team', 'Equipe de PC'), ('Strike Team', 'Equipe de Ataque'),
 ('Localization Producer', 'Produtor de Localização'), ('Localization Project Managers', 'Gerentes de Projeto de Localização'),
 ('Localization Project Engineers', 'Engenheiros de Projeto de Localização'), ('Production Managers,', 'Gerentes de Produção,'),
 ('For My Dearest Elizabeth', 'Para a Minha Querida Elizabeth'),
]
out = {}
for k, v in en.items():
    for a, b in T:
        v = v.replace(a, b)
    out[k] = v
with open(os.path.join(R, 'texto', 'pt', 'Strings_Credits.txt'), 'w', encoding='utf-8', newline='\n') as f:
    for k in sorted(out): f.write(f'{k}={out[k]}\n')
