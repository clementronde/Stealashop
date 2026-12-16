-- Banc v22fixes, partie client (lot A, A0 ; L-935 point 1) : LockpickController lu comme du texte (le faux arbre du
-- crochetage n'a pas d'écran ; même méthode que la partie R du banc crochetage). Vérifie que "Retry" (test perdu, série
-- continuée, envoyé par Reveal/OpenPick seulement allumé) ouvre le test suivant comme un "Step" et sort avant la fin de
-- série ("Picked" / "Fail" : roue fermée) ; coupé, rien d'autre ne change (teinte d'avant, step - 1).
local function has(needle: string): boolean
	return string.find(SRC, needle, 1, true) ~= nil
end
local function before(a: string, b: string): boolean
	local i = string.find(SRC, a, 1, true)
	local j = string.find(SRC, b, 1, true)
	return i ~= nil and j ~= nil and i < j
end
check(has('local retry = kind == "Retry"') and has('if kind == "Step" or retry then'), "C1 « Retry » traité comme un test suivant (roue ouverte, zone et aiguille posées)")
check(has("\t\tif retry then\n\t\t\t-- A0 (L-935)") and has("\t\t\tshowResult(message, BAD_COLOR)\n\t\t\tMotion.PlaySound(OPEN.FailSound)\n\t\t\tif skin then\n\t\t\t\tpcall(Skin.Shake)\n\t\t\tend\n\t\t\treturn\n\t\tend"),
	"C2 « Retry » : texte du serveur en rouge, son et secousse du raté d'aujourd'hui, puis retour (la roue reste ouverte)")
check(before("\t\tif retry then\n", '\t-- "Picked" ou "Fail" : l\'aiguille s\'arrête'), "C3 « Retry » sort avant la fin de série (jamais la roue fermée)")
check(has('Skin.Curves.tone("Step", if fixes then streak else step - 1, Settings.Skin)') and has("local fixes = onOpen and Rule.FixesOn()"),
	"C4 teinte de la série : réussites d'affilée allumé, step - 1 coupé (comme avant)")
check(has("streak = if retry or step <= 1 then 0 else streak + 1"), "C5 un test perdu remet la série à 0")
check(not has("Rule.Grade") and not has("LastTap"), "C6 A0 : aucune classe PERFECT / GOOD notée (F-005, après Clément)")
print(`banc v22fixes client : {checks} vérification(s), {fails} échec(s)`)
