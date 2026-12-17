#!/usr/bin/env python
"""catalogue_boutique.py : catalogue fonctionnel de la boutique Robux, tiré du VRAI Config/Monetization (chantier F2R, 17/12).

Charge src/shared/Config/{DeepFreeze,Features,Boosts,Monetization}.luau avec luau.exe (rokit), sans Studio, dans deux profils :
  PROD : interrupteurs X seuls (ProductIds.IsDev = false) ;
  DEV  : X ou XDev (ProductIds.IsDev = true), comme le jeu DEV.
Écrit un Markdown lisible par Clément : chaque offre avec sa clé stable, sa section, son ordre, ses textes, son icône, sa couleur de
carte, ses données dynamiques et ses états possibles, plus les règles d'affichage du RobuxShopController (lues dans le code,
résumées à la main dans RULES ci-dessous : à revoir si le contrôleur change).

Lecture seule sur src/. Usage (racine du dépôt) :
  python -I tools/ironix/f2r/catalogue/catalogue_boutique.py [--src src] [--out docs/claude/chantier-f2r/catalogue-boutique.md]
"""
import argparse, os, re, subprocess, sys, tempfile, datetime

LUAU = os.path.join(os.path.expanduser("~"), ".rokit", "bin", "luau.exe")
MODULES = ["DeepFreeze", "Features", "Boosts", "Monetization"]

HARNESS = r'''
-- substituts minimaux des types Roblox lus par la Config (couleurs seulement)
local C3 = {}
C3.__index = C3
function C3:ToHex() return string.format("%%02x%%02x%%02x", math.floor(self.R * 255 + 0.5), math.floor(self.G * 255 + 0.5), math.floor(self.B * 255 + 0.5)) end
Color3 = {
	new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3) end,
	fromRGB = function(r, g, b) return setmetatable({ R = (r or 0) / 255, G = (g or 0) / 255, B = (b or 0) / 255 }, C3) end,
	fromHex = function(h) h = h:gsub("#", "") return setmetatable({ R = tonumber(h:sub(1, 2), 16) / 255, G = tonumber(h:sub(3, 4), 16) / 255, B = tonumber(h:sub(5, 6), 16) / 255 }, C3) end,
}
local SOURCES = {}
%s
local PROFILE = "%s"
local loaded = {}
local Folder = {}
Folder.__index = function(t, k)
	if k == "FindFirstChild" then
		return function(_, name)
			if name == "ProductIds" then return { Name = "ProductIds", __stub = true } end
			if SOURCES[name] then return { Name = name } end
			return nil
		end
	end
	if SOURCES[k] then return { Name = k } end
	return nil
end
local CONFIG = setmetatable({}, Folder)
local SHARED = setmetatable({}, { __index = function(_, k) if k == "FindFirstChild" then return function() return nil end end return nil end })
rawset(CONFIG, "Parent", SHARED)
local function req(inst)
	local name = inst.Name
	if loaded[name] ~= nil then return loaded[name] end
	if name == "ProductIds" then
		loaded[name] = { Pick = function(_, id) return id end, IsDev = (PROFILE == "DEV"), PurchasesDisabled = false }
		return loaded[name]
	end
	local f, err = loadstring(SOURCES[name], name)
	assert(f, err)
	setfenv(f, setmetatable({ script = { Name = name, Parent = CONFIG }, require = req,
		game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return nil end end }) }, { __index = getfenv(1) }))
	loaded[name] = f()
	return loaded[name]
end
local M = req({ Name = "Monetization" })
local F = req({ Name = "Features" })
local function s(v)
	if typeof and typeof(v) == "Color3" then return "#" .. v:ToHex() end
	if type(v) == "table" and v.ToHex then return "#" .. v:ToHex() end
	if type(v) == "string" then return (v:gsub("\t", " "):gsub("\n", " ")) end
	return tostring(v)
end
local function row(kind, o, extra)
	print(table.concat({ "ROW", kind, s(o.Key), s(o.Tab or ""), s(o.Order), s(o.Ready), s(o.Id or (o.Boost and o.Boost.Id) or ""),
		s(o.Price or (o.Boost and o.Boost.Price) or ""), s(o.DisplayName or ""), s(o.Effect or ""), s(o.Icon or ""),
		s(o.CardColor or ""), s(extra or "") }, "\t"))
end
for _, p in M.Passes do
	local extra = {}
	for _, k in { "Multiplier", "Stands", "DelayFactor", "CurtainBonus", "HudButton" } do if p[k] ~= nil then table.insert(extra, k .. "=" .. s(p[k])) end end
	if M.IsTrainingTier(p.Key) then table.insert(extra, "échelle=Speed") end
	if M.IsCashTier(p.Key) then table.insert(extra, "échelle=Cash") end
	row("Pass", p, table.concat(extra, " "))
end
for _, p in M.Products do
	local extra = {}
	for _, k in { "Minutes", "SpeedMinutes", "Luck", "LuckMinutes", "X2", "LockMinutes", "Multiplier" } do if p[k] ~= nil then table.insert(extra, k .. "=" .. s(p[k])) end end
	if p.Tiers then local t = {} for _, tier in p.Tiers do table.insert(t, s(tier.Price)) end table.insert(extra, "paliers=" .. table.concat(t, "/")) end
	row("Product", p, table.concat(extra, " "))
end
for _, b in M.ShopBoosts do
	local o = { Key = b.Key, Tab = "Boosts", Order = b.Order, Ready = b.Boost.Ready, Id = b.Boost.Id, Price = b.Boost.Price,
		DisplayName = b.DisplayName, Effect = b.Effect, Icon = b.Icon, CardColor = b.CardColor }
	row("ShopBoost", o, "boost du HUD")
end
for i, pack in M.Crate.Packs do
	row("CratePack", { Key = "Crate" .. pack.Count, Tab = "Crate", Order = i, Ready = M.Crate.Live, Id = pack.Id, Price = pack.Price,
		DisplayName = "Buy x" .. pack.Count, Effect = "", Icon = "", CardColor = "" }, "Count=" .. pack.Count)
end
print("CRATE\t" .. s(M.Crate.Live) .. "\t" .. table.concat((function() local t = {} for _, v in M.Crate.Odds do table.insert(t, s(v)) end return t end)(), "/") .. "\t" .. table.concat(M.Crate.Items, "/"))
for _, k in { "RobuxShop", "RobuxTierCards", "UiMatchMockups", "RobuxShopFixes1612", "RobuxShopV26Fixes1612", "ServerLuckHideNext",
	"ServerLuckStairs", "ExtraStandsGate", "ChanceDetailsView", "LuckOddsHidden", "RobuxCrate", "SpeedPacks", "CashTiers", "TrainingTiers",
	"VipAndX2Boosts", "LockOffersL901", "ServerLuck", "VIPPass" } do
	print("FLAG\t" .. k .. "\t" .. s(F[k]) .. "\t" .. s(F[k .. "Dev"]))
end
print("FIN")
'''

COLS = ["kind", "key", "tab", "order", "ready", "id", "price", "name", "effect", "icon", "color", "extra"]

# Règles d'affichage de RobuxShopController (lues le 17/12 dans src/client/Controllers/RobuxShopController.luau ; numéros de ligne
# du commit de ce jour). Une offre n'a une carte que si Ready ; puis offersOf (:893) filtre.
RULES = [
    ("Section", "Passes → GAMEPASSES ; Products → leur Tab (Offers = Starter Pack, Boosts, Cash, Speed) ; boosts du HUD (ShopBoosts) → BOOSTS ; lots de la caisse → Crate (`buildOffers`, :601)."),
    ("Ordre", "Tab puis Order croissant (`TAB_RANK`, :601). Les cartes clonées reçoivent `LayoutOrder = Order` (`cloneCard`, :1747)."),
    ("Starter Pack", "Carte `Featured` montrée seulement tant que l'attribut joueur de fin d'offre est dans le futur (`starterOffered`, :695), sinon cachée."),
    ("+4 Displays", "Avec `ExtraStands.Gate` : montrée seulement si les présentoirs bonus sont prêts ou si le pass est possédé (`extraStandsShown`, :805)."),
    ("Échelle Speed (×2 → ×64)", "Une seule carte : le palier suivant le plus haut possédé ; au dernier possédé : la carte du dernier, état MAX (`trainingShown`, :822 ; `ladderTop`, :889)."),
    ("Échelle Cash (×2 → ×16)", "Même règle (`cashShown`, :833)."),
    ("Server Luck (×2, ×4, ×8)", "Avec `RobuxTierCards` : une seule carte, le plus petit facteur au-dessus de celui qui tourne sur le serveur ; au plus haut, le plus haut (rachat pour prolonger) (`luckCard`, :857). Sinon toutes, avec « Needs ×N » et carte grisée si le palier manque (`stairsMissing`, :789 ; `ServerLuckHideNext` les cache, :797)."),
    ("Caisse exclusive", "Montrée si `Crate.Live`, chances décidées, et règle Roblox des objets payants au hasard permise pour le joueur (PolicyService + attribut serveur) (`crateShown`, :703). Chances, noms et revenus des 6 cases écrits par le code (:2033)."),
    ("Possédé (gamepass)", "`BuyButton` caché, `Owned` montré s'il existe (sinon rien) ; dernier palier d'une échelle : « MAX » (`refreshCard`, :1386)."),
    ("Pas en vente", "Id = 0, effet pas codé, ou Open Now sans palier créé : « Soon » à la place du prix, bouton visible, aucun achat (`notForSale`, :762)."),
    ("Achats fermés", "Jeu TEST ou achats coupés : texte de test à la place du prix (`purchasesOff`, :583)."),
    ("Prix", "Prix lu chez Roblox (Id) ; à défaut, prix de la Config ; avec `PriceStrict`, « Buy » si le prix Roblox n'est pas lu (`refreshCard`, :1319)."),
    ("Open Now", "Prix du palier selon l'attente du colis qui attend le plus ; sans colis : premier palier, « No item » au clic (`purchaseOf`, :725)."),
    ("Cadeau", "`GiftButton` sur les cartes qui l'ont ; caché pour Server Luck (:1767)."),
    ("Section vide", "Une section sans offre est cachée en entier (`buildV2`, :2011)."),
]

STATES = {
    "Pass": "à vendre · possédé (Owned) · « Soon » si Id 0 · achats fermés",
    "Pass+échelle": "palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés",
    "Product": "à vendre · « Soon » si Id 0 ou pas codé · achats fermés",
    "Product+Luck": "palier suivant (une carte) · au plus haut : rachat · [sans RobuxTierCards : « Needs ×N » grisé] · Odds · achats fermés",
    "Product+Tiers": "prix du palier selon l'attente · « No item » / « Almost ready » au clic · « Soon »",
    "Product+Offers": "proposé (compte à rebours) · caché (offre finie ou achetée)",
    "ShopBoost": "à vendre · caché si le boost n'est pas prêt",
    "CratePack": "à vendre · caisse cachée (règle Roblox, interrupteur) · « Soon »",
}


def run_profile(src, profile):
    chunks = []
    for m in MODULES:
        code = open(os.path.join(src, "shared", "Config", m + ".luau"), encoding="utf-8").read().replace("\r", "")
        code = re.sub(r"^export type ", "type ", code, flags=re.M)
        chunks.append('SOURCES["%s"] = [==========[%s]==========]' % (m, code))
    luau = HARNESS % ("\n".join(chunks), profile)
    d = tempfile.mkdtemp()
    p = os.path.join(d, "catalogue.luau")
    open(p, "w", encoding="utf-8", newline="\n").write(luau)
    r = subprocess.run([LUAU, p], capture_output=True, text=True, encoding="utf-8")
    if "FIN" not in r.stdout:
        sys.exit("luau a échoué (%s) :\n%s\n%s" % (profile, r.stdout[-2000:], r.stderr[-2000:]))
    rows, flags, crate = [], {}, None
    for line in r.stdout.splitlines():
        f = line.split("\t")
        if f[0] == "ROW":
            rows.append(dict(zip(COLS, f[1:])))
        elif f[0] == "FLAG":
            flags[f[1]] = (f[2], f[3])
        elif f[0] == "CRATE":
            crate = f[1:]
    return rows, flags, crate


def state_of(r):
    if r["kind"] == "Pass":
        return STATES["Pass+échelle" if "échelle=" in r["extra"] else "Pass"]
    if r["kind"] == "Product":
        if "Luck=" in r["extra"]:
            return STATES["Product+Luck"]
        if "paliers=" in r["extra"]:
            return STATES["Product+Tiers"]
        if r["tab"] == "Offers":
            return STATES["Product+Offers"]
        return STATES["Product"]
    return STATES[r["kind"]]


def dyn_of(r):
    d = ["prix (Roblox)"]
    if r["kind"] != "CratePack":
        d.append("nom, effet (écrits par le code)")
    if "échelle=" in r["extra"] or "Luck=" in r["extra"] or "X2=" in r["extra"]:
        d.append("TitleMult, Title, GainFrom → Gain")
    if "Minutes=" in r["extra"] and r["tab"] in ("Cash", "Speed"):
        d.append("Gain = montant selon le revenu ou la vitesse du joueur")
    if r["tab"] == "Offers":
        d.append("Timer, Perk1-3")
    if r["kind"] == "CratePack":
        d.append("Count")
    return " ; ".join(d)


def section(r):
    return {"Pass": "GAMEPASSES", "ShopBoost": "BOOSTS", "CratePack": "EXCLUSIVE CRATE"}.get(r["kind"]) or {
        "Offers": "STARTER PACK (Featured)", "Boosts": "BOOSTS", "Cash": "BUY CASH", "Speed": "BUY SPEED"}.get(r["tab"], r["tab"])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default="src")
    ap.add_argument("--out", default="docs/claude/chantier-f2r/catalogue-boutique.md")
    a = ap.parse_args()
    prod, fprod, cprod = run_profile(a.src, "PROD")
    dev, _, cdev = run_profile(a.src, "DEV")
    rev = subprocess.run(["git", "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip()
    byk = {r["key"]: r for r in dev}
    pk = {r["key"]: r for r in prod}
    order = ["EXCLUSIVE CRATE", "STARTER PACK (Featured)", "GAMEPASSES", "BOOSTS", "BUY CASH", "BUY SPEED"]
    L = []
    L.append("# Catalogue fonctionnel de la boutique Robux (généré)\n")
    L.append("Généré le %s par `tools/ironix/f2r/catalogue/catalogue_boutique.py` depuis `src/shared/Config/Monetization.luau` (commit `%s`), "
             "chargé tel quel par luau.exe dans deux profils : **PROD** (interrupteurs X) et **DEV** (X ou XDev). Ne pas modifier à la main : relancer.\n" % (datetime.date.today().isoformat(), rev))
    L.append("**À quoi il sert** : la maquette de la boutique doit représenter ce catalogue. Chaque ligne « vendue » (colonne DEV ou PROD = oui) "
             "doit avoir une **variante dessinée** (composant) et **chacun de ses états** ; la clé (`Key`) est l'identifiant stable "
             "qui relie l'offre à sa variante (table offre → variante, à remplir par Clément dans la fiche de production).\n")
    L.append("Légende : **vendue** = carte construite (Ready) ; « Soon » si l'Id Roblox vaut 0. Prix = prix de secours de la Config (l'écran affiche celui de Roblox). "
             "Les noms et effets sont ceux que le code écrit sur la carte (en anglais).\n")
    for sec in order:
        rows = [r for r in dev if section(r) == sec] + [r for r in prod if section(r) == sec and r["key"] not in byk]
        if not rows:
            continue
        L.append("\n## %s\n" % sec)
        L.append("| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |")
        L.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
        for r in sorted(rows, key=lambda r: float(r["order"] or 0)):
            p = pk.get(r["key"])
            dv = "oui" if r["ready"] == "true" else "non"
            pv = "oui" if p and p["ready"] == "true" else "non"
            if r["kind"] == "CratePack":
                dv = "oui" if (cdev and cdev[0] == "true") else "non"
                pv = "oui" if (cprod and cprod[0] == "true") else "non"
            idnote = "Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds)" if r["id"] in ("0", "") and r["kind"] != "ShopBoost" and "paliers=" not in r["extra"] else ""
            L.append("| %s | `%s` | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (
                r["order"], r["key"], dv, pv, r["price"], r["name"], r["effect"], ("`%s`" % r["icon"]) if r["icon"] else "",
                r["color"], dyn_of(r), state_of(r), " ".join(x for x in (r["extra"], idnote) if x)))
    if cdev:
        L.append("\nCaisse : chances %s (cases Odd_1 à Odd_6), objets %s.\n" % (cdev[1], cdev[2].replace("/", ", ")))
    L.append("\n## Règles d'affichage (RobuxShopController)\n")
    L.append("Résumées du code (`src/client/Controllers/RobuxShopController.luau`, numéros de ligne du 17/12). Elles disent **quelles cartes existent "
             "à un moment donné** : le nombre de cartes d'une section varie, donc la maquette doit prévoir des **listes qui se referment** "
             "(aucune hauteur figée pour N cartes).\n")
    for t, d in RULES:
        L.append("- **%s** : %s" % (t, d))
    L.append("\n## Nombre de cartes par section (ce qui fait varier la mise en page)\n")
    L.append("- EXCLUSIVE CRATE : 0 (cachée) ou 1 carte, 3 lots.\n- STARTER PACK : 0 ou 1.\n"
             "- GAMEPASSES : VIP (carte du haut `VipFeatured`) + 1 carte d'échelle Speed + 1 carte d'échelle Cash + les autres passes vendus "
             "(+4 Displays seulement si son portail est ouvert ou s'il est possédé) : de 3 à 5 cartes de grille selon le joueur et les interrupteurs.\n"
             "- BOOSTS : boosts du HUD prêts + 1 carte Server Luck + produits Boosts vendus : de 0 à 7 environ.\n"
             "- BUY CASH, BUY SPEED : nombre fixe de packs vendus (6 et 5 aujourd'hui en DEV).\n")
    L.append("\n## Interrupteurs lus (Features : X / XDev)\n")
    L.append("| Interrupteur | X (PROD) | XDev |\n| --- | --- | --- |")
    for k, (x, xd) in fprod.items():
        L.append("| `%s` | %s | %s |" % (k, x, xd))
    os.makedirs(os.path.dirname(a.out), exist_ok=True)
    open(a.out, "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")
    print("écrit", a.out, "| offres DEV :", sum(1 for r in dev if r["ready"] == "true"), "| PROD :", sum(1 for r in prod if r["ready"] == "true"))


if __name__ == "__main__":
    main()
