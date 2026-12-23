--!strict
-- Loja do Soco no Ninho. Preço mostrado aqui é o mesmo que o servidor confere antes de cobrar.
-- Robux: com os IDs em 0, nada é vendido (a loja mostra "em breve"). Criar os passes e produtos no
-- Creator Hub só com autorização da pessoa dona do jogo.

local Catalog = {}

-- Luvas: multiplicam o voo do seu soco
export type Glove = { id: string, name: string, blurb: string, price: number, power: number, color: Color3, trim: Color3, order: number }
-- Tênis: multiplicam o Pique que você ganha andando
export type Shoe = { id: string, name: string, blurb: string, price: number, pique: number, color: Color3, trim: Color3, order: number }

Catalog.Gloves = {
	{ id = "la", name = "Luva de Lã", blurb = "Tricotada pela vó. Esquenta, não machuca.", price = 0, power = 1.0, color = Color3.fromRGB(255, 120, 120), trim = Color3.fromRGB(255, 240, 220), order = 1 },
	{ id = "panodeprato", name = "Luva de Pano de Prato", blurb = "Xadrez, cheirando a alho.", price = 400, power = 1.25, color = Color3.fromRGB(240, 70, 70), trim = Color3.fromRGB(255, 255, 255), order = 2 },
	{ id = "remendada", name = "Luva Remendada", blurb = "Já foi de boxe. Hoje é de briga.", price = 2500, power = 1.6, color = Color3.fromRGB(200, 40, 50), trim = Color3.fromRGB(255, 213, 74), order = 3 },
	{ id = "panela", name = "Luva de Panela", blurb = "Feita de tampa de panela amassada. Faz PLÉM.", price = 12000, power = 2.1, color = Color3.fromRGB(190, 196, 210), trim = Color3.fromRGB(80, 80, 96), order = 4 },
	{ id = "feira", name = "Luva de Ouro de Feira", blurb = "Ouro? Talvez. Brilha? Muito.", price = 60000, power = 2.8, color = Color3.fromRGB(255, 196, 40), trim = Color3.fromRGB(255, 120, 40), order = 5 },
	{ id = "trovao", name = "Luva Trovão", blurb = "Cada soco tem som de chuva de verão.", price = 300000, power = 3.6, color = Color3.fromRGB(90, 200, 255), trim = Color3.fromRGB(255, 255, 140), order = 6 },
} :: { Glove }

Catalog.Shoes = {
	{ id = "dedo", name = "Chinelo de Dedo", blurb = "Escorrega na grama molhada.", price = 0, pique = 1.0, color = Color3.fromRGB(60, 140, 255), trim = Color3.fromRGB(255, 255, 255), order = 1 },
	{ id = "escola", name = "Tênis de Escola", blurb = "Cadarço desamarrado desde a 3ª série.", price = 350, pique = 1.3, color = Color3.fromRGB(240, 240, 240), trim = Color3.fromRGB(40, 40, 60), order = 2 },
	{ id = "mola", name = "Tênis de Mola", blurb = "Boing a cada passo.", price = 3000, pique = 1.7, color = Color3.fromRGB(255, 120, 190), trim = Color3.fromRGB(180, 180, 200), order = 3 },
	{ id = "foguete", name = "Tênis Foguete", blurb = "Sai fumaça do calcanhar.", price = 15000, pique = 2.3, color = Color3.fromRGB(255, 84, 70), trim = Color3.fromRGB(255, 213, 74), order = 4 },
	{ id = "nuvem", name = "Tênis de Nuvem", blurb = "Você nem encosta no chão.", price = 80000, pique = 3.0, color = Color3.fromRGB(230, 240, 255), trim = Color3.fromRGB(92, 190, 255), order = 5 },
} :: { Shoe }

local gloveById: { [string]: Glove } = {}
for _, g in Catalog.Gloves do
	gloveById[g.id] = g
end
local shoeById: { [string]: Shoe } = {}
for _, s in Catalog.Shoes do
	shoeById[s.id] = s
end
function Catalog.glove(id: string): Glove?
	return gloveById[id]
end
function Catalog.shoe(id: string): Shoe?
	return shoeById[id]
end
Catalog.DefaultGlove = "la"
Catalog.DefaultShoe = "dedo"

-- Passes (pagos uma vez). id 0 = ainda não criado.
export type Pass = { key: string, name: string, blurb: string, robux: number, passId: number, color: Color3 }
Catalog.Passes = {
	{ key = "patins", name = "Patins da Chica", blurb = "35% mais rápido, e o peso do ovo não segura mais você.", robux = 199, passId = 0, color = Color3.fromRGB(92, 190, 255) },
	{ key = "sacolao", name = "Sacolão de Feira", blurb = "Carregue 3 ovos a mais em cada viagem.", robux = 129, passId = 0, color = Color3.fromRGB(242, 183, 5) },
	{ key = "pombal", name = "Pombal", blurb = "Pombo-correio sem fim: achou, mandou para casa.", robux = 249, passId = 0, color = Color3.fromRGB(150, 160, 190) },
	{ key = "vip", name = "Ninho VIP", blurb = "+2 vagas, ninho dourado e moedas +25%.", robux = 249, passId = 0, color = Color3.fromRGB(255, 120, 190) },
	{ key = "forca2x", name = "Luva de Ouro", blurb = "Força em dobro, para sempre.", robux = 149, passId = 0, color = Color3.fromRGB(255, 196, 40) },
	{ key = "pique2x", name = "Tênis Turbo", blurb = "Pique em dobro: sua corrida cresce duas vezes mais rápido.", robux = 99, passId = 0, color = Color3.fromRGB(255, 84, 70) },
	{ key = "mochilao", name = "Mochilão", blurb = "80 lugares na mochila em vez de 40.", robux = 79, passId = 0, color = Color3.fromRGB(60, 141, 63) },
	{ key = "cadeado", name = "Cadeado Reforçado", blurb = "Seu ninho fica fechado o dobro do tempo.", robux = 79, passId = 0, color = Color3.fromRGB(46, 214, 196) },
} :: { Pass }

-- Produtos (compra que se repete). Nada de sorteio pago: quem compra vê antes o que leva.
export type Product = { key: string, name: string, blurb: string, robux: number, productId: number, color: Color3 }
Catalog.Products = {
	{ key = "encomenda_epico", name = "Encomenda Épica", blurb = "Você escolhe qual Épico quer. Ele chega já nascido.", robux = 149, productId = 0, color = Color3.fromRGB(140, 90, 200) },
	{ key = "encomenda_lendario", name = "Encomenda Lendária", blurb = "Você escolhe qual Lendário quer. Sem sorte, sem espera.", robux = 399, productId = 0, color = Color3.fromRGB(255, 186, 30) },
	{ key = "festa", name = "Festa no Quintal", blurb = "10 minutos de moeda e Força em dobro para todo mundo do servidor.", robux = 99, productId = 0, color = Color3.fromRGB(210, 59, 46) },
	{ key = "chocaja", name = "Choca Já", blurb = "Todos os ovos do seu ninho nascem agora.", robux = 49, productId = 0, color = Color3.fromRGB(255, 120, 190) },
	{ key = "cadeadoja", name = "Cadeado Já", blurb = "Fecha seu ninho agora, mesmo em recarga.", robux = 15, productId = 0, color = Color3.fromRGB(46, 214, 196) },
} :: { Product }

-- Assinatura mensal, barata de propósito. id "" = ainda não criada.
Catalog.Clube = {
	name = "Clube do Quintal",
	blurb = "3 pombos por dia, moedas +10%, placa dourada no ninho e um enfeite novo todo mês.",
	robux = 99,
	subId = "",
	color = Color3.fromRGB(31, 127, 134),
}

Catalog.VipCoinMultiplier = 1.25

return Catalog
