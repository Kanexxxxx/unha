--!strict
-- Contas que os dois lados fazem igual (o servidor manda; o cliente usa para mostrar e prever).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Formula = {}

export type Passes = { [string]: boolean }

function Formula.forceMult(rebirths: number, passes: Passes): number
	local m = 1 + rebirths * Config.Rebirth.MultPerRebirth
	if passes.forca2x then
		m *= 2
	end
	return m
end

function Formula.piqueMult(rebirths: number, passes: Passes, shoePique: number): number
	local m = (1 + rebirths * Config.Rebirth.MultPerRebirth * 0.5) * shoePique
	if passes.pique2x then
		m *= 2
	end
	return m
end

function Formula.coinMult(rebirths: number, passes: Passes): number
	local m = 1 + rebirths * 0.25
	if passes.vip then
		m *= 1.25
	end
	return m
end

function Formula.rebirthCost(rebirths: number): number
	return math.floor(Config.Rebirth.BaseCost * Config.Rebirth.CostGrowth ^ rebirths)
end

function Formula.slotCount(rebirths: number, passes: Passes, level: number?): number
	local n = Config.Nest.BaseSlots + math.min(rebirths, 2) + ((level or 1) - 1)
	if passes.vip then
		n += Config.Nest.VipSlots
	end
	return math.min(n, Config.Nest.MaxSlots)
end

-- 0 = não há próximo nível
function Formula.nestCost(level: number): number
	return Config.NestLevels[level] or 0
end
function Formula.sackCost(level: number): number
	return Config.Sack.Prices[level + 1] or 0
end
function Formula.carryMax(level: number, passes: Passes): number
	return 1 + level + (if passes.sacolao then Config.Sack.Pass else 0)
end
function Formula.bagSize(passes: Passes): number
	return if passes.mochilao then Config.Bag.PassSize else Config.Bag.Size
end

function Formula.walkSpeed(pique: number, carrying: boolean, passes: Passes?): number
	local G = Config.Growth
	local speed = G.BaseWalkSpeed + math.min(pique / G.PiquePerSpeed, G.MaxExtraSpeed)
	if passes and passes.patins then
		speed *= G.SkateFactor -- patins: mais rápido, e o peso do ovo não segura
	elseif carrying then
		speed *= G.CarrySpeedFactor
	end
	return speed
end

-- Voo do soco: cresce com a razão das Forças (em escala de log, para não virar 1 hit = lua)
function Formula.launch(attackerForce: number, targetForce: number, glovePower: number): number
	local P = Config.Punch
	local ratio = math.max(attackerForce, 1) / math.max(targetForce, 1)
	local speed = P.BaseLaunch * (1 + 0.55 * math.log(ratio, 2)) * glovePower
	return math.clamp(speed, P.MinLaunch, P.MaxLaunch)
end

function Formula.ragdollTime(launch: number): number
	local P = Config.Punch
	local t = (launch - P.MinLaunch) / (P.MaxLaunch - P.MinLaunch)
	return P.RagdollMin + (P.RagdollMax - P.RagdollMin) * math.clamp(t, 0, 1)
end

-- Número curto: 1.2K, 3.4M, 5.6B
function Formula.short(n: number): string
	local a = math.abs(n)
	local units: { { v: number, s: string } } = {
		{ v = 1e15, s = "Q" },
		{ v = 1e12, s = "T" },
		{ v = 1e9, s = "B" },
		{ v = 1e6, s = "M" },
		{ v = 1e3, s = "K" },
	}
	for _, u in units do
		if a >= u.v then
			local v = n / u.v
			local s = if math.abs(v) >= 100 then string.format("%d", math.floor(v)) else string.format("%.1f", v)
			s = string.gsub(s, "%.0$", "")
			return (string.gsub(s, "%.", ",")) .. u.s -- vírgula, como se escreve aqui
		end
	end
	return tostring(math.floor(n))
end

-- número inteiro com ponto de milhar, como se escreve aqui: 109432 -> 109.432
function Formula.pontos(n: number): string
	local s = string.format("%d", math.floor(math.abs(n)))
	local fora = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1.")))
	fora = string.gsub(fora, "^%.", "")
	return if n <= -1 then "-" .. fora else fora
end

-- para o placar: o número exato até um milhão; daí em diante encurta com duas casas (o toque mostra o exato)
function Formula.placar(n: number): string
	if math.abs(n) < 1e6 then
		return Formula.pontos(n)
	end
	return Formula.short(n)
end

return Formula
