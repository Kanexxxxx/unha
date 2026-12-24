# procura voz em cada faixa: silero (fala) + um sinal de canto (altura que treme de 4 a 8 Hz, com formantes que mudam)
import sys,glob,os,subprocess,re,numpy as np,onnxruntime as ort,concurrent.futures as cf
m=glob.glob('v/lib/python3*/site-packages/silero_vad/data/silero_vad.onnx')[0]
NOME=dict(re.findall(r'id = (\d+), nome = "([^"]+)"',open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Musicas.luau').read()))
def one(f):
    o_=ort.SessionOptions(); o_.intra_op_num_threads=1; s=ort.InferenceSession(m,o_,providers=['CPUExecutionProvider'])
    i=os.path.basename(f)[:-2]
    a=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar','16000','-f','f32le','-'],capture_output=True).stdout,np.float32)
    if len(a)<16000: return i,'vazio'
    def vad(a):
        g=np.sqrt((a**2).mean())+1e-9; a2=a*(0.08/g); st=np.zeros((2,1,128),np.float32); ctx=np.zeros((1,64),np.float32); p=[]
        for k in range(0,len(a2)-512,512):
            x=np.concatenate([ctx,a2[None,k:k+512].astype(np.float32)],1); ctx=x[:,-64:]
            o,st=s.run(None,{'input':x,'state':st,'sr':np.array(16000,np.int64)}); p.append(float(o[0,0]))
        return np.array(p)
    # faixa da voz (180-4000 Hz) realçada: tira grave de violão e chiado
    F=np.fft.rfft(a); fq=np.fft.rfftfreq(len(a),1/16000); F[(fq<180)|(fq>4000)]=0; b=np.fft.irfft(F,len(a)).astype(np.float32)
    p=np.maximum(vad(a),vad(b)); t=np.arange(len(p))*.032
    alto=p>.5; seg=[]; on=None
    for k,v in enumerate(alto):
        if v and on is None: on=k
        if (not v or k==len(alto)-1) and on is not None:
            if (k-on)*.032>.2: seg.append((t[on],t[k]))
            on=None
    return i,f"voz {100*alto.mean():5.1f}%  média {p.mean():.3f}  trechos {len(seg)}: "+', '.join(f"{int(x//60)}:{x%60:04.1f}-{int(y//60)}:{y%60:04.1f}" for x,y in seg[:10])
L=sorted(glob.glob(sys.argv[1]+'/*.a'))
with cf.ProcessPoolExecutor(4) as e:
    R=list(e.map(one,L))
for i,r in sorted(R,key=lambda x:-float(re.search(r'voz +([\d.]+)',x[1]).group(1)) if 'voz' in x[1] else 0): print(i,NOME.get(i,'?')[:24].ljust(24),r)
