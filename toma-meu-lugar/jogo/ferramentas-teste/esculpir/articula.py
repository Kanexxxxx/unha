# Separa cada bicho em corpo + peças que mexem. A ficha diz QUAL pedaço, ONDE dobra e COM QUE JEITO.
# peça: (nome, escolha, jeito, {ajustes})   nome com * vira L (x>0, direita do bicho) e R
#   escolha = conta com i (forma), x y z (centro), X Y Z (tamanho), ax=|x|, c (cor, 3 letras), s (escavada)
#   ajustes: pai, hub, corte=(conta de P, raio[, eixo]) -> corta a pele inteira com junta de bola, sem emenda à vista
import sys, os, json, numpy as np
F = {}
def f(id, *p): F[id] = p
def r(a, b): return '%d<=i<=%d' % (a, b)
f('coxinha', ('Ponta', '', 'antena', dict(corte=('4.5-y', .56), hub=(0, 4.5, .05), a=22)), ('Pe*', 'y<.6 and ax>.3', 'pe', {}))
f('panela', ('Tampa', 'i==1', 'tampa', dict(hub=(0, 2.5, 1.5), a=9)), ('Valve', '', 'valve', dict(pai='Tampa', pronta=1, hub=(0, 3.55, 0))))
f('chinelo', ('Hair', '', 'asona', dict(pronta=1, hub=(0, 3.52, .58))), ('Sola', '', 'sola', dict(corte=('y-1.75', .4, 'x'), hub=(0, 1.75, -.1), a=20)))
f('paodequeijo', ('Fio', 'i==5', 'pendulo', dict(a=9)), ('Pe*', 'y<.6 and ax>.3', 'pe', {}))
f('brigadeiro', ('Chapeu', 'i>=16', 'antena', dict(hub=(.1, 3.45, .1), a=10)), ('Saia', '1<=i<=15', 'saia', dict(hub=(0, 1.2, 0), a=7)))
f('ventilador', ('Blades', '', 'spin', dict(pronta=1, hub=(0, 4.2, 0))), ('Tontas', "c=='ffe'", 'tontas', dict(hub=(0, 3.4, 0))))
f('orelhao', ('Fone', "3<=i<=14", 'toca', dict(hub=(1.7, 1.9, -.4), a=16)), ('Pe*', 'i>=15', 'pe', {}))
f('galinha', ('Asa*', '1<=i<=2 or (ax>1.5 and y>1.4)', 'asinha', {}), ('Cauda', 'z>1', 'rabinho', dict(a=16)), ('Crista', 'y>3.5', 'crista', dict(a=12)), ('Barbela', "c=='f03'", 'pendulo', dict(a=22)), ('Pe*', 'y<.7', 'pe', {}))
f('calhambeque', ('RodaF*', "c=='383' and y<1 and z<0", 'roda', dict(hub=(1.86, .75, -1.55))), ('RodaT*', "c=='383' and y<1 and z>0", 'roda', dict(hub=(1.86, .75, 1.55))), ('Cabine', 'i==1', 'mola', dict(hub=(0, 2.2, .6), a=2.2)), ('Sirene', '9<=i<=10', 'antena', dict(a=16)))
f('capivara', ('Laranja', 'y>4.2 and i not in (3,4)', 'equilibra', dict(pai='Head', a=9)), ('Orelha*', "ax>.6 and 3.6<y<4.3 and c=='a66'", 'orelha', dict(pai='Head')), ('Palha', "c=='78c'", 'mastiga', dict(pai='Head', a=10)), ('Head', 'y>2', 'cabeca', dict(a=.7)), ('PataF*', 'y<.6 and z<0', 'pe', {}), ('PataT*', 'y<.6 and z>0', 'pe', dict(d=1)))
f('tucano', ('Blades', '', 'spin', dict(pronta=1, hub=(2.3, .48, -.9))), ('Asa*', 'ax>1.4 and i<=2', 'asinha', {}), ('Bico', 'i==3', 'bico', dict(a=9)), ('Pe*', "c=='ff9' and y<.7", 'pe', {}))
f('saci', ('Swirl', '', 'swirl', dict(pronta=1, hub=(0, 1.2, 0))), ('Gorro', '10<=i<=12', 'antena', dict(pai='Head', a=16)), ('Head', 'i>=8', 'cabeca', {}), ('BracoR', 'i in (4,5)', 'braco', dict(hub=(-.8, 2.35, 0))), ('BracoL', 'i in (6,7)', 'braco', dict(hub=(.7, 2.1, 0))), ('Perna', 'i<=2', 'pula', {}))
f('boto', ('Nadadeira*', '2<=i<=3', 'asinha', dict(a=1.2)), ('Cauda', 'i==4', 'bate', dict(a=16)), ('Boina', 'i>=5', 'chapeu', dict(a=9)))
f('caixadagua', ('Pinga1', 'i==5', 'pinga', dict(hub=(2.5, 2.25, -.5), a=1.7)), ('Pinga2', 'i==6', 'pinga', dict(hub=(2.5, 2.25, -.5), a=1.7, d=.5)), ('Tampa', 'i in (1,2)', 'tampa', dict(hub=(0, 3.0, 1.7), a=7)), ('Pe*', 'y<.6', 'pe', {}))
f('mula', ('Chama*', '11<=i<=13 and i!=12', 'chama', dict(pai='Head')), ('ChamaC', 'i==12', 'chama', dict(pai='Head', d=.3)), ('Head', 'i in (9,10)', 'cabeca', dict(hub=(0, 2.8, -1.0), a=.8)), ('Tail', 'i==14', 'rabo', {}), ('PernaF*', 'i<=8 and i>0 and z<0', 'perna', {}), ('PernaT*', 'i<=8 and i>0 and z>0', 'perna', dict(d=1)))
f('curupira', ('Hair', '', 'chama', dict(pronta=1, pai='Head', hub=(0, 4.6, 0))), ('Head', 'i>=24', 'cabeca', {}), ('BracoL', '19<=i<=21', 'braco', dict(hub=(.7, 2.35, 0))), ('BracoR', 'i in (22,23)', 'braco', dict(hub=(-.75, 2.35, 0))), ('Saia', '11<=i<=18', 'saia', dict(hub=(0, 1.8, 0), a=9)), ('Perna*', 'i<=9', 'perna', {}))
f('melancia', ('Braco*', "ax>2 and y<2.5 and i>1", 'braco', {}), ('Perna*', 'y<1 and ax>.4', 'pe', {}))
f('pastel', ('Garfo', "c in ('58b','6fc')", 'antena', dict(a=13)), ('Borda', 'i==0', 'saia', dict(hub=(0, 1.2, .1), a=0, b=3)), ('Pe*', 'y<.6 and i>=12', 'pe', {}))
f('piranha', ('Crista', '32<=i<=35', 'crista', dict(a=9)), ('Tail', 'i>=36', 'rabo', dict(a=1.5)), ('Nadadeira*', "c=='2c5' and ax>1", 'asinha', {}), ('Perna*', "c=='e84' and y<1 and z<.7", 'pe', {}), ('Queixo', "i==1 or c in ('fff','9fb')", 'mandibula', dict(hub=(0, 1.75, -.2), a=11)))
f('picole', ('Braco*', "c=='ffa'", 'abraca', {}), ('Ponta', 'i==6', 'pendulo', dict(a=20)))
f('potefeijao', ('Tampa', "y>3.8", 'tampa', dict(hub=(0, 3.2, 1.45), a=16)), ('Feijoes', '2<=i<=47', 'boia', dict(a=.09)), ('Pe*', 'y<.6', 'pe', {}))
f('mandacaru', ('Broto', 'i==13', 'flor', dict(pai='BracoL')), ('BracoL', 'i in (1,2)', 'braco', dict(hub=(1.0, 2.1, 0), a=.8)), ('BracoR', 'i in (3,4)', 'braco', dict(hub=(-1.0, 2.8, 0), a=.8)), ('Flor', '5<=i<=12', 'flor', dict(hub=(0, 5.35, 0))), ('Pe*', 'y<.6', 'pe', {}))
f('sanfona', ('Head', '15<=i<=17', 'cabeca', dict(pai='FoleR')), ('PeL', 'x>0 and y<1.1 and i>=18', 'pe', dict(pai='FoleL')), ('PeR', 'x<0 and y<1.1 and i>=18', 'pe', dict(pai='FoleR')), ('FoleL', 'x>.25', 'fole', dict(hub=(.15, 2.4, 0), a=8)), ('FoleR', 'x<-.25', 'fole', dict(hub=(-.15, 2.4, 0), a=8)))
f('feijoada', ('Colher', 'i in (42,43)', 'colher', dict(hub=(-.8, 3.2, .5), a=13)), ('Feijao', '3<=i<=41', 'boia', dict(a=.1)), ('Pe*', 'y<.7 and ax>.4 and i>=44', 'pe', {}))
f('boitata', ('Hair', '', 'chama', dict(pronta=1, pai='Head', hub=(0, 4.9, 0))), ('Head', 'i>=59', 'cabeca', dict(pai='Pescoco2')), ('Pescoco2', '52<=i<=58', 'cobra', dict(pai='Pescoco1', a=6, d=.8)), ('Pescoco1', '44<=i<=51', 'cobra', dict(a=5)), ('Cauda', 'i<=9', 'cobra', dict(a=5, d=2)))
f('vagalume', ('WingL', '', 'wingL', dict(pronta=1, pai='Head', hub=(.6, 4.0, .6))), ('WingR', '', 'wingR', dict(pronta=1, pai='Head', hub=(-.6, 4.0, .6))), ('Antena*', 'y>4.6 and ax>.4', 'antena', dict(pai='Head')), ('Braco*', "ax>1 and 2.4<y<3.2", 'braco', dict(pai='Head')), ('Head', 'i in (0,1)', 'cabeca', dict(hub=(0, 2.6, .1), a=.6)), ('Perna*', 'y<.9 and ax>.4 and i>=16', 'balanga', dict(a=20)))
f('morcego', ('WingL', '', 'wingL', dict(pronta=1, hub=(1.15, 3.0, .3))), ('WingR', '', 'wingR', dict(pronta=1, hub=(-1.15, 3.0, .3))), ('Orelha*', 'i in (2,3,4,5,6,7,8,9) and y>3.5 and not s', 'orelha', {}), ('Pe*', "y<1.2 and ax>.3", 'balanga', dict(a=18)), ('Tail', 'i>=12', 'rabo', dict(a=1.2)))
f('lua', ('Rato', 'i>=12', 'espia', dict(a=.0, b=8)), ('Palito', 'i==10', 'balanga', dict(a=7)))
f('galocha', ('Sapo', '15<=i<=26 and y>3.4', 'espia', dict(hub=(0, 3.5, .4), a=.42, b=10)), ('Alca*', "ax>1 and 2<y<3.3", 'orelha', {}))
f('frevo', ('Blades', '', 'parasol', dict(pronta=1, pai='Head', hub=(0, 5.3, 0))), ('Head', 'i in (0,1) or i==25', 'cabeca', dict(hub=(0, 1.75, 0), a=.6)), ('BracoL', '19<=i<=21', 'braco', dict(pai='Head', a=1.6)), ('BracoR', '22<=i<=24', 'braco', dict(pai='Head', a=1.6)), ('PernaL', '13<=i<=15', 'perna', dict(a=1.3)), ('PernaR', '16<=i<=18', 'perna', dict(a=1.3)), ('Saia', '3<=i<=12', 'saia', dict(hub=(0, 1.3, 0), a=16)))
f('nuvem', *[('Gota%d' % (k + 1), '%d<=i<=%d' % (13 + 3 * k, 15 + 3 * k), 'pinga', dict(a=.9, d=[0, .37, .74, .18, .55, .9][k])) for k in range(6)], ('Lenco', 'i in (31,32)', 'braco', dict(hub=(1.4, 2.3, -.7), a=1.4)), ('Arco', 'z>1.35 and i>=33', 'rabo', dict(a=.35)), ('Fofo*', "c=='9fb' and ax>1.9", 'pulsa', dict(a=.09)))
f('gatochoque', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 1.12, .85))), ('Orelha*', 'ax>.6 and y>4.15 and Y>1.3 and not s', 'orelha', dict(pai='Head')), ('Bigode*', "c=='fff' and ax>1", 'bigode', dict(pai='Head')), ('Head', 'y>2.3 and i not in (0,2,54,55)', 'cabeca', dict(hub=(0, 2.3, .1))), ('Guizo', 'i==55', 'pendulo', dict(a=16)), ('Pata*', 'y<1 and z<0 and ax>.4', 'pata', {}))
f('galotempo', ('Hair', '', 'rabinho', dict(pronta=1, hub=(0, 2.4, 1.45))), ('WingL', '', 'wingL', dict(pronta=1, hub=(1.3, 2.4, .1))), ('WingR', '', 'wingR', dict(pronta=1, hub=(-1.3, 2.4, .1))), ('Crista', '27<=i<=30', 'crista', dict(pai='Head')), ('Barbela', "c=='ff3' and y<3.9", 'pendulo', dict(pai='Head', a=22)), ('Head', 'i==2 or i>=39 and y>3.5', 'cabeca', dict(hub=(0, 3.5, -.4), a=1.3)), ('Gola', '3<=i<=26', 'saia', dict(hub=(0, 3.4, -.35), a=6)), ('Perna*', 'y<1.3 and i>=32', 'perna', {}))
f('oncapreta', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 2.1, 2.7))), ('Orelha*', 'ax>.7 and y>3.95', 'orelha', dict(pai='Head')), ('Queixo', 'i==131 or (z<-1.9 and y<2.55 and y>2)', 'mandibula', dict(pai='Head', hub=(0, 2.75, -1.6), a=7)), ('Head', 'i==1 or (z<-1.15 and y>2.0)', 'cabeca', dict(hub=(0, 2.9, -.7))), ('PernaF*', 'ax>.45 and y<1.65 and z<.75', 'perna', dict(a=.8)), ('PernaT*', 'ax>.45 and y<1.25 and z>.75', 'perna', dict(a=.8, d=1)))
f('rasgamortalha', ('Orelha*', 'ax>.5 and y>5.6', 'orelha', dict(pai='Head')), ('Head', 'y>4.25 and i not in (53,64,65)', 'coruja', dict(hub=(0, 4.2, -.05))), ('Tesoura', '67<=i<=71', 'pendulo', dict(hub=(0, 3.3, -1.45), a=13)), ('Capa', 'i==53', 'capa', dict(hub=(0, 3.7, .4), a=3)), ('Pe*', 'y<1.4 and ax>.2', 'pe', {}))
f('lobisomem', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 1.7, 1.3))), ('Orelha*', 'ax>.5 and y>5', 'orelha', dict(pai='Head')), ('Queixo', 'i==24 or (z<-1.7 and 2.8<y<3.35)', 'mandibula', dict(pai='Head', hub=(0, 3.6, -1.3), a=10)), ('Head', '20<=i<=33 or (z<-1 and y>3.3) or (y>4.4 and z<0)', 'cabeca', dict(hub=(0, 3.8, -.3))), ('Perna*', 'i in range(54,70) or (y<1.4 and ax<1.35 and ax>.3)', 'perna', dict(a=.7)), ('Braco*', 'ax>1.15 and y<3.4', 'braco', dict(hub=(1.25, 3.2, .2), a=.8)))
f('mapinguari', ('Lingua', 'i==84', 'lingua', dict(hub=(0, 1.9, -.5), a=9)), ('Head', 'i==1 or 64<=i<=81 and y>5.35 or i in (101,103) or (y>5.0 and z<-.9)', 'cabeca', dict(hub=(0, 4.9, -.2), a=.8)), ('Braco*', '104<=i<=199 and ax>1.5', 'braco', dict(hub=(1.7, 4.3, .1), a=.7)), ('Perna*', '148<=i<208 and y<1.3', 'perna', dict(a=.5)))
f('boiuna', ('Queixo', 'i==84', 'mandibula', dict(pai='Head', hub=(0, 5.2, -.8), a=9)), ('Head', 'i>=81 and y>4.75', 'cabeca', dict(pai='Pescoco2', hub=(0, 5.4, -.1), a=.8)), ('Pescoco2', '71<=i<=80 or (i>=81 and 3.9<y<=4.75)', 'cobra', dict(pai='Pescoco1', a=5, d=.8)), ('Pescoco1', '62<=i<=70 or (i>=81 and 2.95<y<=3.9 and z<2 and z>-1.2)', 'cobra', dict(a=4)))
f('mariposa', ('WingL', '', 'wingL', dict(pronta=1, hub=(.56, 2.95, .52))), ('WingR', '', 'wingR', dict(pronta=1, hub=(-.54, 2.96, .51))), ('Antena*', 'ax>.25 and y>5.05', 'antena', dict(pai='Head', a=11)), ('Head', 'i==27 or y>3.75', 'cabeca', dict(hub=(0, 3.5, -.05))))
f('urubu', ('Head', "i>=168 and y>4.45 or 181<=i<=183 or 193<=i<=197", 'cabeca', dict(pai='Pescoco', hub=(0, 4.55, -.1), a=1.2)), ('Pescoco', "161<=i<=166", 'cobra', dict(hub=(0, 3.6, .1), a=6)), ('Asa*', "c in ('1f1','2a2') and ax>.5 and y<3.5", 'asinha', dict(hub=(1.0, 3.45, .25), a=.6)), ('Perna*', 'y<1.3 and ax>.2 and z<.9', 'perna', dict(a=.8)))
f('jacare', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 1.5, 2.5))), ('Head', 'i in (2,3,4,38,39,40) or (z<-1.15 and y>2.05)', 'cabecao', dict(hub=(0, 1.9, -.6), a=9)), ('PernaF*', 'ax>1.1 and y<1.6 and z<.5', 'perna', dict(a=.7)), ('PernaT*', 'ax>1.1 and y<1.6 and z>.5', 'perna', dict(a=.7, d=1)))
f('caramelo', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 1.9, 1.7))), ('OrelhaL', 'x>.5 and y>4', 'orelha', dict(pai='Head')), ('OrelhaR', 'x<-.5 and y>3.5', 'orelha', dict(pai='Head', hub=(-.95, 3.95, -.2), a=1.3)), ('Lingua', 'i==30', 'lingua', dict(pai='Head', hub=(.05, 2.4, -1.65), a=16)), ('Head', 'y>2.25 or i==29', 'cabeca', dict(hub=(0, 2.4, .05), a=1.2)), ('Lenco', 'i==32', 'pendulo', dict(a=11)), ('PataF*', 'y<1.2 and z<0 and ax>.4', 'pata', {}))
f('calango', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, .95, .9))), ('Head', 'i in (2,3,4) or (y>2.65 and z<.35)', 'cabeca', dict(hub=(0, 2.6, 0))), ('Braco*', 'ax>.75 and 1.4<y<2.7', 'braco', dict(hub=(.75, 2.1, 0))), ('Perna*', 'y<1.2 and ax>.4', 'perna', dict(a=.7)))
f('sagui', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, .9, .85))), ('Tufo*', "c=='fff' and ax>1", 'orelha', dict(pai='Head', a=.8)), ('Head', 'i in (2,3,4) or y>2.35', 'cabeca', dict(hub=(0, 2.2, 0), a=1.4)), ('Banana', "54<=i<=70", 'mastiga', dict(hub=(-.8, 1.3, -.6), a=7)), ('Perna*', 'y<.9 and ax>.45', 'pe', {}))
f('joaninha', ('Elitro*', '', 'elitro', dict(casca=0, hub=(.12, 3.0, -.75), a=26)), ('Antena*', 'z<-1.2 and y>3.1', 'antena', dict(pai='Head')), ('Head', 'i==3 or z<-1.9 and y>1.2', 'cabeca', dict(hub=(0, 2.1, -.9), a=.7)), *[('Pata%s*' % n, 'y<1.3 and ax>1 and %s' % q, 'patinha', dict(d=d)) for n, q, d in (('F', 'z<-.45', 0), ('M', '-.45<=z<.75', 1), ('T', 'z>=.75', 0))])
f('sapo', ('Papo', 'i==2', 'papo', dict(a=.12)), ('Braco*', 'ax>1 and z<-.45 and y<1.9 and i>=8 and i<=30', 'patinha', {}), ('Violao', 'i>=65', 'antena', dict(a=4)))
f('tatubola', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 1.1, 2.0))), ('Orelha*', 'y>3 and ax>.3 and z<-.6 and not s', 'orelha', dict(pai='Head')), ('Head', 'i in (2,3,4) or (z<-1.6 and y>1.3)', 'cabeca', dict(hub=(0, 2.2, -.9), a=.9)), ('PataF*', 'y<1.1 and z<0 and ax>.35', 'pe', {}), ('PataT*', 'y<.5 and z>0 and ax>.35', 'pe', dict(d=1)))
f('preguica', ('Head', 'i in (1,38) or y>2.95', 'cabeca', dict(hub=(0, 2.7, 0), a=.8)), ('Abraco', "i==40 or (y<2.6 and y>.95 and z<-.12 and i>=39)", 'abraca', dict(hub=(0, 2.2, -.1), a=1)), ('Pe*', 'y<1.05 and ax>.4 and i>=69 and z<.4', 'pe', {}))
f('queroquero', ('WingL', '', 'wingL', dict(pronta=1, hub=(.82, 2.77, .16))), ('WingR', '', 'wingR', dict(pronta=1, hub=(-.82, 2.79, .15))), ('Topete', 'y>4.75 and z>-.7', 'antena', dict(pai='Head', a=14)), ('Head', 'i in (3,36) or y>3.3', 'cabeca', dict(hub=(0, 3.1, -.3), a=1.2)), ('Perna*', 'y<1.4 and ax>.2', 'perna', {}))
f('maritaca', ('WingL', '', 'wingL', dict(pronta=1, hub=(.78, 2.63, .1))), ('WingR', '', 'wingR', dict(pronta=1, hub=(-.76, 2.64, .1))), ('Bobes', "y>4.45 and 25<=i<=40", 'antena', dict(pai='Head', hub=(0, 4.5, 0), a=5)), ('Head', '2<=i<=6 or y>2.95', 'cabeca', dict(hub=(0, 2.8, -.1), a=1.2)), ('Tail', '47<=i<=50', 'rabo', dict(a=.6)), ('Perna*', 'y<1 and ax>.2 and i<=46', 'perna', dict(a=.7)))
f('tamandua', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 2, 2))), ('Focinho', '7<=i<=13 or z<-3', 'cobra', dict(pai='Head', a=5)), ('Head', '1<=i<=6 or (z<-1.05 and y>1.9) or (y>3.25 and z<0)', 'cabeca', dict(hub=(0, 2.7, -.6), a=.8)), ('PernaF*', 'ax>.5 and y<1.45 and z<.4 and i>=31 and i<64', 'perna', dict(a=.8)), ('PernaT*', 'ax>.5 and y<1.4 and z>.4 and i>=39 and i<64', 'perna', dict(a=.7, d=1)))
f('arara', ('WingL', '', 'wingL', dict(pronta=1, hub=(.78, 2.85, .1))), ('WingR', '', 'wingR', dict(pronta=1, hub=(-.74, 2.84, .14))), ('Cocar', 'y>5.1 and z<.7 and i>=25 and i<=53', 'crista', dict(pai='Head', hub=(0, 5.0, -.2), a=5)), ('Head', 'i==1 or 8<=i<=30', 'cabeca', dict(hub=(0, 3.4, -.1), a=.9)), ('Leque', '54<=i<=69', 'leque', dict(hub=(0, 3.1, .8), a=7)), ('Tail', '92<=i<=95', 'rabo', dict(a=.6)), ('Saia', '80<=i<=91', 'saia', dict(hub=(0, 1.5, 0), a=9)), ('Perna*', '2<=i<=7', 'perna', dict(a=.8)))
f('loboguara', ('Tail', '', 'rabo', dict(pronta=1, hub=(0, 3.5, 2.1))), ('Orelha*', 'ax>.4 and y>5.5', 'orelha', dict(pai='Head')), ('Head', 'i in (2,3,4) or (z<-1.05 and y>4)', 'cabeca', dict(hub=(0, 4.5, -.55))), ('CanelaF*', 'ax>.2 and y<1.55 and z<.9', 'canela', dict(pai='PernaF*')), ('CanelaT*', 'ax>.2 and y<1.55 and z>=.9', 'canela', dict(pai='PernaT*', d=1)), ('PernaF*', 'ax>.2 and y<2.95 and z<.9', 'perna', {}), ('PernaT*', 'ax>.2 and y<2.95 and z>=.9', 'perna', dict(d=1)))

from lista import T, formas
from sculpt import *
import base4
def abre(id):
    b = T[id](); b = b if isinstance(b, dict) else {'body': b}
    return b['body'], {k: v for k, v in b.items() if k != 'body'}
# devolve {peça: conjunto de formas ou ('corte',…)} e a ficha final [(nome, jeito, ajustes)]
def reparte(id, S):
    FS = formas(S); dono = {}; fichas = []
    for nome, sel, jeito, aj in F[id]:
        lados = [(nome.replace('*', 'L'), 1), (nome.replace('*', 'R'), -1)] if '*' in nome else [(nome, 0)]
        for n, lado in lados:
            a = dict(aj); a['lado'] = lado
            if lado == -1 and 'hub' in a: a['hub'] = (-a['hub'][0], a['hub'][1], a['hub'][2])
            if a.get('pai', '').endswith('*'): a['pai'] = a['pai'][:-1] + ('L' if lado > 0 else 'R')
            tem = 0
            if sel:
                cod = compile(sel, nome, 'eval')
                for i, c, p, z, s in FS:
                    if i in dono: continue
                    d = dict(i=i, c=c[0] + c[2] + c[4] if 0 else c[:3], x=p[0], y=p[1], z=p[2], X=z[0], Y=z[1], Z=z[2], ax=abs(p[0]), s=s)
                    if s and ' s' not in sel: continue
                    if lado and p[0] * lado <= 0: continue
                    if eval(cod, d): dono[i] = n; tem += 1
            if sel and not tem: print('  !! vazio', id, n)
            fichas.append((n, jeito, a))
    return FS, dono, fichas
