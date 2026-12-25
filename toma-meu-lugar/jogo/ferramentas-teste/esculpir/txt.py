import json,subprocess,sys,time
K=['-H','x-api-key: proxy-injected']; P='https://apis.roblox.com/assets/v1/assets/137970458750917'
def c(*a): return json.loads(subprocess.run(['curl','-sS',*a,*K],capture_output=True,text=True).stdout)
def poe(d):
    c('-X','PATCH',P+'?updateMask=description','--form-string','request='+json.dumps({'assetId':'137970458750917','description':d})); time.sleep(7)
    return c(P+'?readMask=description').get('description')
if __name__=='__main__':
    print(poe('''Um quintal brasileiro que virou mundo! Encontre ovos, leve para o seu ninho e descubra quem nasce: capivara de óculos, siri na lata, boi de fitas, pão de queijo, calhambeque e muito mais.

Cada bicho tem seu jeito de andar, sua certidão e sua cena de nascimento.

Explore a feira, a mata, o igarapé, o sertão, a serra, o milharal, o panelão e o freezer.
De noite e na chuva aparecem ovos diferentes.
Complete o álbum e enfeite o seu ninho.

Jogo em fase de testes.'''))
