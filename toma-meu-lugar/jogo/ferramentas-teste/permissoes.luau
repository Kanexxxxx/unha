-- Lista o que script comum de jogo NÃO pode escrever, ler ou chamar (o teste remoto roda com permissão
-- especial e não acusa isso). Usado por permissoes.py.
local R = game:GetService("ReflectionService") :: any
local H = game:GetService("HttpService")
local can = { W = {}, R = {}, C = {} }
local SAMPLE: string? = nil
local seen = { W = {}, R = {}, C = {} }
local function has(p, k) return string.find(H:JSONEncode(p.Permits or {}), '"' .. k .. '"', 1, true) ~= nil end
for _, c in R:GetClasses() do
	for _, p in R:GetPropertiesOfClass(c.Name) do
		seen.W[p.Name] = true
		seen.R[p.Name] = true
		if has(p, "Write") then can.W[p.Name] = true end
		if has(p, "Read") then can.R[p.Name] = true end
	end
	for _, m in R:GetMethodsOfClass(c.Name) do
		seen.C[m.Name] = true
		if not has(m, "Call") and not SAMPLE then SAMPLE = H:JSONEncode(m) end
		if has(m, "Call") then can.C[m.Name] = true end
	end
end
print("EXEMPLO " .. tostring(SAMPLE))
local out = {}
for _, k in { "W", "R", "C" } do
	local l = {}
	for n in seen[k] do if not can[k][n] then table.insert(l, n) end end
	table.sort(l)
	table.insert(out, k .. "|" .. table.concat(l, "|"))
end
return table.concat(out, "\n")
