--!strict
-- Lista única de canais entre cliente e servidor. O servidor cria; o cliente só espera.
-- Para criar um canal novo: uma linha em NAMES. Validação fica no handler do servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

export type RemoteName =
	"Activate" -- C→S: Eco aciona a armadilha (trapId)
	| "Haunt" -- C→S: Eco está olhando para esta armadilha (trapId ou "")
	| "Knockback" -- S→C: empurrão no seu próprio personagem (Vector3)
	| "Fx" -- S→todos: efeito visual/sonoro (kind, data)
	| "Notify" -- S→C: aviso curto (texto, cor)
	| "Profile" -- S→C: retrato do seu progresso salvo
	| "RequestProfile" -- C→S
	| "ClaimDaily" -- C→S
	| "BuyItem" -- C→S (itemId)
	| "EquipItem" -- C→S (itemId)
	| "TutorialDone" -- C→S

local NAMES: { RemoteName } = {
	"Activate",
	"Haunt",
	"Knockback",
	"Fx",
	"Notify",
	"Profile",
	"RequestProfile",
	"ClaimDaily",
	"BuyItem",
	"EquipItem",
	"TutorialDone",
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
