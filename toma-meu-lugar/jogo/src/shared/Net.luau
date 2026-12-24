--!strict
-- Lista única de canais entre cliente e servidor. O servidor cria; o cliente só espera.
-- Para criar um canal novo: uma linha em NAMES. Validação fica no handler do servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

export type RemoteName =
	"Punch" -- C→S: soco (direção que o jogador olha, Vector3)
	| "Pick" -- C→S: pegar o que está perto (sem argumento: o servidor escolhe o mais perto)
	| "Drop" -- C→S: soltar o que carrega
	| "Collect" -- C→S: esvaziar o cofrinho do próprio ninho
	| "Lock" -- C→S: fechar o próprio ninho
	| "Sell" -- C→S: vender o Treco da vaga (número)
	| "Rebirth" -- C→S
	| "BuyItem" -- C→S (tipo "glove"|"shoe", id)
	| "EquipItem" -- C→S (tipo, id)
	| "ClaimDaily" -- C→S
	| "TutorialDone" -- C→S
	| "RequestProfile" -- C→S
	| "JoinRing" -- C→S
	| "Pet" -- C→S: carinho no Treco (o modelo)
	| "Luva" -- C→S: pagar a luva de mola que arremessa para uma região (id)
	| "Travel" -- C→S: atravessar uma porta (id da região de destino)
	| "Mate" -- C→S: quem anda com você (id do Treco, "" = ninguém)
	| "Fair" -- C→S: quermesse ("ovo" número | "roda" | "moringa" id)
	| "Mochila" -- C→S: mexer na mochila (o quê, posição, id, vaga)
	| "Bicho" -- C→S: enfeitar (id do Treco ou "" = você, campo, valor)
	| "Pombo" -- C→S: mandar para casa o que está nas mãos
	| "Usar" -- C→S: usar um achado da cesta (id) ou ("compra", produto, id)
	| "Marco" -- C→S: brincadeiras dos marcos (o quê)
	| "Top" -- S→C: rankings (quadros que mudaram, notícia) | C→S: pede todos
	| "Bau" -- S→C: canastra do porão
	| "FairBack" -- S→C: o que deu (tipo, dados)
	| "Warp" -- S→C: a porta deixou passar? (sim/não, região)
	| "Fly" -- S→C: a luva te arremessou (ilha, volta?, de, para, segundos)
	| "Profile" -- S→C: retrato do seu progresso
	| "Notify" -- S→C: aviso curto (texto, cor)
	| "Fx" -- S→todos: efeito (tipo, dados)
	| "Ragdoll" -- S→C: seu corpo ficou mole (velocidade, duração)

local NAMES: { RemoteName } = {
	"Punch",
	"Pick",
	"Drop",
	"Collect",
	"Lock",
	"Sell",
	"Rebirth",
	"BuyItem",
	"EquipItem",
	"ClaimDaily",
	"TutorialDone",
	"RequestProfile",
	"JoinRing",
	"Pet",
	"Luva",
	"Travel",
	"Mate",
	"Fair",
	"Mochila",
	"Marco",
	"Bicho",
	"Pombo",
	"Usar",
	"Top",
	"Bau",
	"FairBack",
	"Warp",
	"Fly",
	"Profile",
	"Notify",
	"Fx",
	"Ragdoll",
}

local FOLDER_NAME = "Remotes"

local Net = {}

function Net.init()
	assert(RunService:IsServer(), "Net.init só roda no servidor")
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME) or Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in NAMES do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
	folder.Parent = ReplicatedStorage
end

function Net.event(name: RemoteName): RemoteEvent
	local folder = if RunService:IsServer()
		then ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		else ReplicatedStorage:WaitForChild(FOLDER_NAME)
	assert(folder, "Remotes ainda não foram criados (chame Net.init no servidor)")
	local remote = if RunService:IsServer() then folder:FindFirstChild(name) else folder:WaitForChild(name)
	assert(remote and remote:IsA("RemoteEvent"), `Remote desconhecido: {name}`)
	return remote
end

return Net
