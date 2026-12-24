from PIL import Image
L='estrada pedra_feira terreirao gramado folhico lama praia ardosia pedra_musgo neve geleira gelo crosta caldo cordel cordel_claro roca'.split()
for k in 'cn':
    a=Image.new('RGBA',(512,512*17))
    for i,n in enumerate(L): a.paste(Image.open(f'{n}_{k}.png').convert('RGBA').resize((512,512),Image.LANCZOS),(0,512*i))
    a.save(f'../render/tex/atlas_{k}.png')
