import json,wave,numpy as np,subprocess
SR=44100; j=json.load(open('sons.json')); w=wave.open('out/efeitos.wav'); x=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768
G=[['v_galinha1','v_gatochoque1','v_capivara1','v_tucano1','v_boto1','v_mula1','v_nuvem1','v_panela1','v_coxinha1'],
 ['p_grama1','p_grama2','p_grama3','p_neve1','p_neve2','p_neve3','p_lama1','p_lama2','p_madeira1','p_madeira2','p_metal1','p_agua1','p_agua2'],
 ['moeda%d'%i for i in range(1,11)]+['saco'],['trinca1','trinca2','trinca3','nasce_epico'],['ponta_arco','travessia','sinos_casamento']]
o=[]
for g in G:
    for n in g:
        a,b=j[n]; o+=[x[int(a*SR):int(b*SR)],np.zeros(int((.05 if n[:2]=='mo' else .22)*SR))]
    o.append(np.zeros(int(.6*SR)))
y=np.concatenate(o); q=wave.open('out/previa_efeitos.wav','wb'); q.setnchannels(1); q.setsampwidth(2); q.setframerate(SR); q.writeframes((y*32767).astype('<i2').tobytes()); q.close()
subprocess.run('ffmpeg -y -loglevel error -i out/previa_efeitos.wav -b:a 160k out/previa_efeitos.mp3',shell=True,check=True); print(round(len(y)/SR,1),'s')
