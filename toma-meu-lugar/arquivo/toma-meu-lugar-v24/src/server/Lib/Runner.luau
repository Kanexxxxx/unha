--!strict
-- Quem está correndo no percurso: jogador de verdade ou bot. As armadilhas só enxergam isto.

export type Runner = {
	id: string,
	kind: "player" | "bot",
	player: Player?,
	name: string,
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	checkpoint: number, -- índice em course.checkpoints
	lastHitBy: Player?, -- Eco que acertou por último
	lastHitAt: number,
	cpAt: number, -- quando chegou ao ponto de retorno atual (os.clock)
	startedAt: number,
	alive: boolean,
}

return {}
