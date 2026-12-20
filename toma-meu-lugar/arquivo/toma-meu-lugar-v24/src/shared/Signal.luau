--!strict
-- Sinal mínimo para avisos entre módulos do mesmo lado (sem BindableEvent, sem cópia de tabelas).

export type Signal = {
	connect: (self: Signal, fn: (...any) -> ()) -> () -> (),
	fire: (self: Signal, ...any) -> (),
}

local Signal = {}

function Signal.new(): Signal
	local handlers: { [number]: (...any) -> () } = {}
	local nextId = 0
	local self = {}
	function self.connect(_: Signal, fn: (...any) -> ()): () -> ()
		nextId += 1
		local id = nextId
		handlers[id] = fn
		return function()
			handlers[id] = nil
		end
	end
	function self.fire(_: Signal, ...: any)
		for _, fn in handlers do
			task.spawn(fn, ...)
		end
	end
	return (self :: any) :: Signal
end

return Signal
