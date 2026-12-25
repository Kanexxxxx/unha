const fs = require('fs'); const vivo = (id, sem = []) => Object.keys(JSON.parse(fs.readFileSync(__dirname + '/../../mesh/vivo/info_' + id + '.json')).pecas).filter(n => !/^(Pisca|Feliz)/.test(n) && !sem.includes(n)).map(n => n === 'Corpo' ? id : id + '__' + n);
const perna = (n, alto, z, g) => ({ [n + 'FL']: { em: [.9, alto, -.5], r: [g, 0, 0] }, [n + 'FR']: { em: [-.9, alto, -.5], r: [g * .55, 0, 0] }, [n + 'TL']: { em: [.9, alto, z + .4], r: [-g * .6, 0, 0] }, [n + 'TR']: { em: [-.9, alto, z + .4], r: [-g, 0, 0] } });
const OV = { w: 1920, h: 1080, cam: [0, 3.2, -13], alvo: [0, 2.35, 0], fov: 40, raio: 13, tomba: 0, luz: { sol: '#ffe9c4', forca: 2.4, amb: 1.0, fborda: 6, borda: '#ffc45a', fborda2: 5, de: [-6, 10, -8] },
  ninhos: [{ p: [0, -.1, 0], R: 4.6, r: .95, n: 1100, len: 3.2, gr: 2.7 }, { p: [0, -1.1, -.4], R: 5.6, r: 1.1, n: 900, len: 3.4, gr: 2.8, seed: 91 }], pontos: [{ cor: '#ffd76a', f: 60, p: [0, 3.4, -1.6], d: 14 }] };
module.exports = {
  icone: { w: 1024, h: 1024, cam: [-.2, 1.05, -7.9], alvo: [.12, .82, 0], fov: 35, tomba: -5, raio: 5,
    luz: { fborda: 6, fborda2: 3.5, amb: 1.1, forca: 2.7, de: [-6, 8, -7] },
    ninhos: [{ p: [0, -1.25, 0], R: 1.75, r: .48, n: 640, len: 1.7, gr: 1.5 }, { p: [0, -1.6, 0], R: 2.0, r: .55, n: 460, len: 1.7, gr: 1.5, seed: 91 }],
    itens: [
      { k: vivo('capivara', ['PataTL', 'PataTR', 'PataFL', 'PataFR', 'Palha', 'Passaro']), t: 3.75, eixo: 'y', p: [-.05, 1.22, .3], r: [-4, 12, 5], suave: 50 },
      { k: ['casca_base'], t: 3.05, p: [0, -.42, 0], r: [10, -14, 0], dois: 1, suave: 40, rug: .5, esc: [1, 1.02, 1], brilho: ['#ffe2b8', .28] },
      { k: ['ilha_preluva'], t: 1.9, p: [1.42, .15, -1.7], r: [-34, 42, -14], rug: .32 },
    ] },
  turma: { w: 1920, h: 1080, pr: 1, cam: [-.6, 1.5, -12.6], alvo: [0, 3.35, 0], fov: 42, raio: 13, chao: 0, tomba: 2,
    luz: { sol: '#fff0d0', forca: 2.9, amb: 1.3, fborda: 6, fborda2: 3.5, de: [-5, 11, -8] },
    itens: [
      { k: vivo('boitata'), t: 6.0, pe: 1, p: [-5.3, .1, 3.4], r: [6, -10, -4], suave: 50 },
      { k: vivo('boifitas'), t: 4.5, pe: 1, p: [4.5, .75, 1.6], r: [-15, 22, -5], suave: 50, mexe: { ...perna('Perna', 1.9, 1.35, 48) } },
      { k: vivo('saci'), t: 3.6, pe: 1, p: [1.55, 1.05, 1.4], r: [8, 6, -14], suave: 50 },
      { k: vivo('calhambeque'), t: 4.0, pe: 1, p: [8.6, .35, 3.6], r: [-12, 34, 7], suave: 50 },
      { k: vivo('gatochoque'), t: 3.5, pe: 1, p: [-5.4, .55, -1.6], r: [16, -20, 9], suave: 50 },
      { k: vivo('curupira'), t: 3.8, pe: 1, p: [-2.45, .5, .6], r: [14, -12, 10], suave: 50, mexe: { PernaL: { em: [.5, 1.5, .3], r: [52, 0, 0] }, PernaR: { em: [-.5, 1.5, .3], r: [-50, 0, 0] } } },
      { k: vivo('capivara'), t: 4.3, pe: 1, p: [-.35, .75, -2.7], r: [-14, -16, 7], suave: 50, mexe: { ...perna('Pata', 1.9, 1.35, 58) } },
      { k: vivo('siri'), t: 2.9, pe: 1, p: [4.2, .5, -3.2], r: [-6, 14, -13], suave: 50 },
      { k: vivo('melancia'), t: 2.5, pe: 1, p: [-3.1, .45, -4.6], r: [10, -14, 12], suave: 50, mexe: { PernaL: { em: [.7, 1.3, -.1], r: [58, 0, 0] }, PernaR: { em: [-.7, 1.3, -.1], r: [-56, 0, 0] } } },
      { k: vivo('arraia'), t: 3.7, p: [6.6, 5.3, 1.2], r: [-20, 24, 20], suave: 50 },
      { k: ['ovo_lendario'], t: 1.55, p: [1.75, 1.35, -5.2], r: [14, 0, -28] },
    ] },
  luva: { w: 1000, h: 800, cam: [0, .2, -7], alvo: [0, 0, 0], fov: 32, raio: 5, luz: { fborda: 6, fborda2: 3, amb: 1.2, forca: 3, de: [-3, 7, -8] },
    itens: [{ k: ['ilha_preluva'], t: 2.7, p: [.55, 0, 0], r: [-8, 14, 76], rug: .3 }], molas: [{ de: [4.6, -.5, .2], ate: [1.45, -.15, 0], v: 7, r: .42, g: .085 }] },
  noite: { w: 1920, h: 1080, cam: [.4, 1.5, -12.6], alvo: [0, 3.45, 0], fov: 40, raio: 13, chao: 0, tomba: -2,
    luz: { sol: '#c4d0ff', forca: 3.1, ceu: '#b4bcff', chao: '#4a3a78', amb: 2.0, fborda: 9, borda: '#ffa35a', borda2: '#58d8ff', fborda2: 8, de: [6, 9, -10] },
    pontos: [{ cor: '#ff8a2a', f: 45, p: [-2.6, 4.2, -.9], d: 10 }, { cor: '#ffe27a', f: 14, p: [3.3, 1.6, -5.4], d: 6 }],
    itens: [
      { k: vivo('mula'), t: 6.4, pe: 1, p: [-3.3, .55, 1.2], r: [-10, -10, 5], suave: 50 },
      { k: vivo('boiuna'), t: 6.4, pe: 1, p: [3.2, 0, 3.4], r: [4, 14, 0], suave: 50, brilho: ['#9fd0ff', .16] },
      { k: vivo('lobisomem'), t: 5.0, pe: 1, p: [.2, .3, -.6], r: [8, 6, -5], suave: 50 },
      { k: vivo('oncapreta'), t: 3.6, pe: 1, p: [-4.55, .3, -2.9], r: [6, -20, 6], suave: 50, brilho: ['#b9a8ff', .22] },
      { k: vivo('rasgamortalha'), t: 4.6, pe: 1, p: [6.3, .7, .6], r: [10, 20, 9], suave: 50 },
      { k: vivo('vagalume'), t: 2.7, pe: 1, p: [3.7, .8, -4.0], r: [6, 12, -10], suave: 50, brilho: ['#ffffff', .1] },
      { k: vivo('morcego'), t: 3.0, p: [-6.9, 5.4, .8], r: [8, -18, 14], suave: 50 },
      { k: vivo('caramelo'), t: 2.6, pe: 1, p: [-1.6, 0, -4.8], r: [0, -12, 0], suave: 50 },
    ] },
  tampa: { ...OV, ninhos: [], itens: [ { k: ['casca_topo'], t: 4.5, p: [.5, 5.75, .2], r: [18, -20, -22], dois: 1, suave: 40, rug: .5, brilho: ['#ffcf8a', .22] },
      { k: ['ovo_abacaxi'], t: 3.1, p: [5.1, 2.6, 1.2], r: [0, 0, -16], suave: 40 }, { k: ['ovo_boitata'], t: 2.8, p: [-5.0, 2.5, 1.2], r: [0, 0, 18], suave: 40 }, { k: ['ovo_sorvete'], t: 2.7, p: [-2.75, 3.0, 2.4], r: [0, 0, 10], suave: 40 }, { k: ['ovo_melancia'], t: 2.7, p: [2.85, 3.0, 2.4], r: [0, 0, -8], suave: 40 } ] },
  ovos: { ...OV, itens: [
      { k: ['casca_base'], t: 4.8, p: [0, 1.75, .2], r: [4, -28, 0], dois: 1, suave: 40, rug: .5, brilho: ['#ffcf8a', .18] },
      { k: ['ovo_mitico'], t: 2.9, p: [-3.35, 1.35, -2.0], r: [6, 20, 14], suave: 40 }, { k: ['ovo_lendario'], t: 2.9, p: [3.35, 1.3, -2.0], r: [6, 0, -14], suave: 40 },
      { k: ['ovo_cordel'], t: 2.3, p: [-5.9, .75, -2.4], r: [0, 0, 24], suave: 40 }, { k: ['ovo_cristal'], t: 2.4, p: [5.9, .75, -2.4], r: [0, 0, -22], suave: 40 },
      { k: ['ovo_comum'], t: 2.2, p: [-1.3, .45, -3.9], r: [10, 10, -10], suave: 40 }, { k: ['ovo_raio'], t: 2.2, p: [1.3, .45, -3.9], r: [10, 0, 12], suave: 40 },
    ] },
};
const _ = 0;
