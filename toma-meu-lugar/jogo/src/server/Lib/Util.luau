--!strict
-- Peças pequenas usadas por vários sistemas do servidor.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Util = {}

-- Sinal simples: um sistema avisa, outros escutam, sem um mexer no interior do outro.
export type Connection = { Disconnect: (self: Connection) -> () }
export type Signal<T...> = {
	Connect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
}

function Util.signal<T...>(): Signal<T...>
	local listeners: { [number]: (T...) -> () } = {}
	local nextId = 0
	local self = {}
	function self.Connect(_: any, fn: (T...) -> ()): Connection
		nextId += 1
		local id = nextId
		listeners[id] = fn
		return {
			Disconnect = function()
				listeners[id] = nil
			end,
		}
	end
	function self.Fire(_: any, ...: T...)
		for _, fn in listeners do
			task.spawn(fn, ...)
		end
	end
	return (self :: any) :: Signal<T...>
end

-- Tenta de novo com espera crescente (1, 2, 4… s). Para chamadas de DataStore.
function Util.withRetry(attempts: number, label: string, fn: () -> any): (boolean, any)
	local delaySeconds = 1
	for attempt = 1, attempts do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(`[{label}] tentativa {attempt}/{attempts} falhou: {result}`)
		if attempt < attempts then
			task.wait(delaySeconds)
			delaySeconds = math.min(delaySeconds * 2, 16)
		end
	end
	return false, nil
end

-- Limite de pedidos por jogador e por canal (balde de fichas).
type Bucket = { tokens: number, last: number }
local buckets: { [Player]: { [string]: Bucket } } = {}

function Util.allow(player: Player, key: string, ratePerSec: number, burst: number): boolean
	local now = os.clock()
	local mine = buckets[player]
	if not mine then
		mine = {}
		buckets[player] = mine
	end
	local b = mine[key]
	if not b then
		b = { tokens = burst, last = now }
		mine[key] = b
	end
	b.tokens = math.min(burst, b.tokens + (now - b.last) * ratePerSec)
	b.last = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

Players.PlayerRemoving:Connect(function(player)
	buckets[player] = nil
end)

-- Roda fn(alpha) a cada quadro durante `duration` segundos (alpha de 0 a 1). Bloqueia até acabar.
function Util.animate(duration: number, fn: (alpha: number, dt: number) -> ())
	local start = os.clock()
	fn(0, 0)
	while true do
		local dt = RunService.Heartbeat:Wait()
		local alpha = math.clamp((os.clock() - start) / duration, 0, 1)
		fn(alpha, dt)
		if alpha >= 1 then
			break
		end
	end
end

function Util.easeInOut(t: number): number
	return if t < 0.5 then 2 * t * t else 1 - (-2 * t + 2) ^ 2 / 2
end

function Util.easeOutBack(t: number): number
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

function Util.isFiniteNumber(x: unknown): boolean
	return typeof(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

return Util
