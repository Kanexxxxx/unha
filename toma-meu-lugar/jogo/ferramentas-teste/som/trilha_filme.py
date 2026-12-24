import re,json,subprocess,numpy as np,wave
S='/tmp/claude-0/s/139897283381/scratchpad/'
import os; os.chdir(S+'som')
t=open('/home/user/unha/toma-meu-lugar/jogo/src/client/Controllers/Filme.luau').read()
ev=[(float(a),n,float(v)) for a,n,v in re.findall(r't = ([\d.]+), n = "(\w+)", v = ([\d.]+) }',t)]
ev+=[(4.6+i*.24,'fi_ovo',.45) for i in range(1,8)]+[(7.2+.25+1.7+i*.36,'fi_ovo',.6) for i in range(5)]
raw=subprocess.run('ffmpeg -loglevel error -i out/filme6.wav -f f32le -ac 2 -ar 44100 -',shell=True,capture_output=True).stdout
x=np.frombuffer(raw,np.float32).reshape(-1,2); idx=json.load(open('sons_6.json')); y=np.zeros((int(44100*26.5),2))
for a,n,v in ev:
    i,j=idx[n]; c=x[int(i*44100):int(j*44100)]; k=int(a*44100); y[k:k+len(c)]+=c[:len(y)-k]*v
y/=max(1,np.abs(y).max()/.9); w=wave.open('out/trilha_filme.wav','wb'); w.setparams((2,2,44100,0,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); print(len(ev),'sons')
