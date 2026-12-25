# põe ícone, capas e descrição na página do jogo (privado). Só depois de a revisão do Roblox aprovar cada imagem.
import json,subprocess,sys
im=json.load(open('ids_img.json')); K=['-H','x-api-key: proxy-injected']; A='https://apis.roblox.com/assets/v1/assets/'
def c(*a): 
    r=subprocess.run(['curl','-sS',*a,*K],capture_output=True,text=True); 
    try: return json.loads(r.stdout)
    except Exception: return {'bruto':r.stdout[:300],'erro':r.stderr[:200]}
bom=True
for n in ['capa_icone','capa_turma','capa_noite','capa_ovos']:
    e=c(A+str(im[n])).get('moderationResult',{}).get('moderationState'); print(n,e); bom&=(e in('Approved','MODERATION_STATE_APPROVED'))
if not bom: sys.exit('ainda em revisão')
D='''Dá um soco no ninho, agarra o ovo e corre! A turma inteira vem atrás.

🥚 Cada ovo tem uma surpresa: capivara de óculos, caranguejo na lata de sardinha, boi de fitas, pão de queijo, calhambeque e até o Saci. São mais de 70 bichos, cada um com seu jeito de andar, sua certidão e sua cena de nascimento.
🥊 Luvas com soco próprio: de pano de prato, de panela, de trovão…
🌎 Um quintal que virou mundo: feira, mata, igarapé, sertão, serra, milharal, panelão e até o fundo do freezer.
🌙 De noite o bicho pega: alguns só aparecem no escuro, na chuva ou onde o raio cai.
📖 Encha o álbum, cuide do seu ninho e proteja o que é seu.

Um jogo brasileiro, de quintal, feito com carinho. Em testes: conta pra gente o que achou!'''
P=A+'137970458750917'
def patch(mask,extra): return c('-X','PATCH',P+'?updateMask='+mask,'--form-string','request='+json.dumps({'assetId':'137970458750917',**extra}))
T={'capa_turma':'Capivara, Saci, siri na lata, melancia, Curupira e Boitatá correndo atrás de um ovo dourado na feira','capa_noite':'Lobisomem, Boiuna, coruja, mula de fogo, onça preta e vira-lata caramelo na mata à noite','capa_ovos':'Ninho cheio de ovos diferentes; dois olhos verdes espiam de dentro do ovo rachado'}
print('icone',json.dumps(patch('icon',{'icon':'assets/%s'%im['capa_icone']}))[:300])
print('capas',json.dumps(patch('previews',{'previews':[{'asset':'assets/%s'%im[k],'altText':t} for k,t in T.items()]}))[:300])
print('texto',json.dumps(patch('description',{'description':D}))[:300])
