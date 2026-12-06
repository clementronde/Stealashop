--!strict
-- Reveal/RollChoice (client, Cantin 06/12, suite de L-600 ; Features.UnboxItemRoll / UnboxItemRollDev) : la variante du
-- défilement d'objets que l'admin impose à ses propres ouvertures, pour juger l'aperçu à volonté. Module d'aide
-- (sous-dossier : le Loader ne le démarre pas) : AdminController l'écrit (RollSection du panneau, admin seulement, jeu
-- DEV ou Studio), Reveal/Unbox le lit à chaque ouverture de l'ouvreur. Purement local et décoratif : ni remote, ni
-- argent, ni tirage, ni résultat ; le choix reste jusqu'au suivant (Natural : le tirage de New.ItemRoll.FeintChance).

local RollChoice = {}

export type Mode = "Natural" | "Normal" | "Feint"

local MODES: { [string]: boolean } = { Natural = true, Normal = true, Feint = true }

local current: Mode = "Natural"

-- Pose la variante ; un nom inconnu est refusé (false).
function RollChoice.Set(mode: string): boolean
	if MODES[mode] ~= true then
		return false
	end
	current = mode :: Mode
	return true
end

-- « Normal » ou « Feint » imposé, nil pour le tirage naturel.
function RollChoice.Forced(): string?
	return if current == "Natural" then nil else current
end

function RollChoice.Get(): Mode
	return current
end

return RollChoice
