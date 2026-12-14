-- Banc sons1412 (L-887). Collé après la mise en place du banc a422 (contact) : P1, Display, Offline, Gain, cash, step,
-- check, summary, cashSounds, describe, now, SOUNDS_PLAYED.
local ON = SONS_PASS ~= "off"
local pad = Vector3.new(10, 1, 5)
local FRAME = 1 / 30

-- Hausse venue de l'encaissement automatique : le serveur pose CashCollectedAuto juste avant CashCollected, sans remote.
local function autoCollect(amount)
	P1:SetAttribute("CashCollectedAuto", (P1:GetAttribute("CashCollectedAuto") or 0) + amount)
	P1:SetAttribute("Cash", P1:GetAttribute("Cash") + amount)
	P1:SetAttribute("CashCollected", P1:GetAttribute("CashCollected") + amount)
end
-- Hausse de CashCollected sans CashCollectedAuto (ni remote) : ce que le jeu faisait avant le 10/12.
local function plainCollect(amount)
	P1:SetAttribute("Cash", P1:GetAttribute("Cash") + amount)
	P1:SetAttribute("CashCollected", P1:GetAttribute("CashCollected") + amount)
end
local function padCollect(slot)
	P1:SetAttribute("Cash", P1:GetAttribute("Cash") + 1000)
	P1:SetAttribute("CashCollected", P1:GetAttribute("CashCollected") + 1000)
	Display.Fire(1000, slot, pad)
end

print(`\n== L-887 règle 2 ({SONS_PASS}) : le $/s qui rentre tout seul`)
step(1)
check(Gain._passiveSilent(true) == ON, `S0 interrupteur lu : {tostring(ON)} ({tostring(Gain._passiveSilent(true))})`)
check(Gain._passiveSilent(false) == false and Gain._passiveSilent(nil) == false, "S0b jamais silencieux sans CashCollectedAuto")

local s0, t0 = #SOUNDS_PLAYED, now()
autoCollect(500)
step(3)
local all = cashSounds(s0)
if ON then
	check(#all == 0, `S1 encaissement automatique : aucun son ({describe(all, t0)})`)
else
	check(#all == 1 and all[1].name == "Cash_Collect", `S1 coupé : Cash_Collect une fois, comme avant ({describe(all, t0)})`)
end
check(cash.Text == "$600", `S1b le chiffre défile quand même : « $600 » ({cash.Text})`)

s0, t0 = #SOUNDS_PLAYED, now()
for _ = 1, 3 do
	autoCollect(100)
	step(1)
end
step(3)
all = cashSounds(s0)
check(#all == (if ON then 0 else 3), `S2 trois encaissements automatiques : {if ON then 0 else 3} son(s) ({describe(all, t0)})`)

print("\n== Ce qui garde son son")
s0, t0 = #SOUNDS_PLAYED, now()
plainCollect(500)
step(3)
all = cashSounds(s0)
check(#all == 1 and all[1].name == "Cash_Collect", `S3 hausse de CashCollected sans CashCollectedAuto : Cash_Collect une fois ({describe(all, t0)})`)

s0, t0 = #SOUNDS_PLAYED, now()
padCollect(1)
step(FRAME)
local early = cashSounds(s0)
check(#early == 1 and early[1].name == "Cash_Pad", `S4 plaque touchée : Cash_Pad au contact ({describe(early, t0)})`)
step(3)
check(#cashSounds(s0) == 1, `S4b un seul son pour la plaque ({describe(cashSounds(s0), t0)})`)

Offline.open = true
s0, t0 = #SOUNDS_PLAYED, now()
padCollect(2)
step(3)
all = cashSounds(s0)
check(#all == 1 and all[1].name == "Cash_Collect", `S5 gains hors ligne ouverts : Cash_Collect une fois ({describe(all, t0)})`)
Offline.open = false

print("\n== Règle 1 : le son de détection du vigile reste non vocal")
local Guards = requireModule(ReplicatedStorage.Shared.Config.Guards, "client")
check(Guards.Readable.Sound == "Guard_Notice" and Guards.Readable.SoundFallback == "CameraRadar_Beep", `V1 sons de détection : {Guards.Readable.Sound}, {Guards.Readable.SoundFallback}`)
check(not string.find(string.lower(Guards.Readable.Sound .. Guards.Readable.SoundFallback), "hey") and not string.find(string.lower(Guards.Readable.Sound .. Guards.Readable.SoundFallback), "shout"), "V2 aucun nom vocal (hey, shout) au repérage")

summary()
