# Attentes du banc odds2, calculées À PART (Cantin 18/12). Rien n'est lu du dépôt : les tables ci-dessous sont recopiées à
# la main de Config (ShelfOpen.LuckTable, ShelfOpen.BoxRarityOdds, ShelfOpen.ShelfStepUp, Rarities.ZoneOdds avec le catalogue
# v3, Monetization.Crate) au 18/12, et la règle du tirage est réécrite ici d'après StoreHeistService (drawLuckV2,
# drawShelfContent) et MonetizationService, sans Shared/ChanceDetails ni Shared/OpenLuck.
#   python attentes.py > attentes.luau   (collé tel quel dans tests.luau, bloc « ATTENTES »)
from fractions import Fraction as F

ORDER = ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine"]
RANK = {r: i for i, r in enumerate(ORDER)}
LUCK_TABLE = [(F(1), F(55)), (F(3, 2), F(20)), (F(2), F(12)), (F(3), F(7)), (F(5), F(4)), (F(8), F(3, 2)), (F(10), F(1, 2))]
BOOSTED_MIN = 8  # ×8 et ×10 multipliés par la chance achetée, pris sur ×1
STEP_UP = F(5, 100)
BOX = {
    "Common": dict(Common="88.841", Uncommon="9", Rare="1.8", Epic="0.3", Legendary="0.05", Mythic="0.008", Secret="0.001"),
    "Uncommon": dict(Common="23", Uncommon="64.29", Rare="10", Epic="2.3", Legendary="0.34", Mythic="0.06", Secret="0.01"),
    "Rare": dict(Common="8.3", Uncommon="21", Rare="58.94", Epic="9.3", Legendary="2.1", Mythic="0.31", Secret="0.05"),
    "Epic": dict(Common="3", Uncommon="8", Rare="20", Epic="57.6", Legendary="9.1", Mythic="2", Secret="0.3"),
    "Legendary": dict(Common="2", Uncommon="3", Rare="8", Epic="20", Legendary="56", Mythic="9", Secret="2"),
    "Mythic": dict(Common="1", Uncommon="2", Rare="3", Epic="8", Legendary="20", Mythic="57", Secret="9"),
    "Secret": dict(Common="0.5", Uncommon="1", Rare="2", Epic="3.5", Legendary="8.5", Mythic="22", Secret="62.5"),
}
ZONES = {  # raretés de chaque zone (celles de ses colis)
    1: ["Common", "Uncommon"],
    2: ["Common", "Uncommon", "Rare"],
    3: ["Common", "Uncommon", "Rare"],
    4: ["Common", "Uncommon", "Rare", "Epic"],
    5: ["Uncommon", "Rare", "Epic", "Legendary"],
    6: ["Rare", "Epic", "Legendary", "Mythic", "Secret"],
}
# (nom, Server Luck, chance personnelle = dose ×3 × gamepass ×2, cadeau du groupe)
SCENARIOS = [
    ("none", 1, 1), ("luck3", 1, 3), ("server2", 2, 1), ("server4", 4, 1), ("server8", 8, 1),
    ("pass2", 1, 2), ("pass2luck3", 1, 6), ("server2luck3", 2, 3),
]

def bought(server, personal):
    # bonus additifs (Cantin 27/11) : somme des bonus actifs, ×1 sans aucun
    active = [x for x in (server, personal) if x > 1]
    return F(sum(active)) if active else F(1)

def luck_outcomes(server, personal):
    b = bought(server, personal)
    weights = [w for _, w in LUCK_TABLE]
    if b > 1:
        added = F(0)
        for i, (n, w) in enumerate(LUCK_TABLE):
            if n >= BOOSTED_MIN:
                weights[i] = w * b
                added += w * (b - 1)
        weights[0] = max(F(0), LUCK_TABLE[0][1] - added)
    total = sum(weights)
    return [(w / total, n * b) for (n, _), w in zip(LUCK_TABLE, weights) if w > 0]

def box_rarities(zone, box, server, personal):
    out = {}
    for p, luck in luck_outcomes(server, personal):
        w = {}
        for r in ZONES[zone]:
            base = F(BOX[box].get(r, "0"))
            if base <= 0:
                continue
            above = RANK[r] - RANK[box]
            if above > 0:
                base *= STEP_UP ** above
                if luck > 1:
                    base *= luck  # AboveBox : seulement au-dessus de la caisse
            w[r] = base
        total = sum(w.values())
        for r, x in w.items():
            out[r] = out.get(r, F(0)) + 100 * p * x / total
    return out

print("-- ATTENTES (attentes.py, calcul à part ; ne pas éditer à la main)")
print("local EXPECT = {")
for zone, rarities in ZONES.items():
    print(f"\t[{zone}] = {{")
    for box in rarities:
        print(f"\t\t{box} = {{")
        for name, server, personal in SCENARIOS:
            res = box_rarities(zone, box, server, personal)
            assert abs(sum(res.values()) - 100) < F(1, 10**9)
            cells = ", ".join(f"{r} = {float(res[r]):.9f}" for r in ORDER if r in res)
            print(f"\t\t\t{name} = {{ {cells} }},")
        print("\t\t},")
    print("\t},")
print("}")

# Caisse exclusive : 30 / 30 / 25 / 10 / 4 / 1 (Disco Ball et Golden Gramophone Épiques, puis Légendaire, Mythique, Secret,
# Divine). Règle des colis mis en rayon appliquée aux raretés : au-dessus de la plus basse (Épique, 60) × chance, la hausse
# prise sur l'Épique (jamais sous 0) ; les deux Épiques se partagent leur rareté à parts égales.
def crate(luck):
    luck = F(luck)
    rar = [F(60), F(25), F(10), F(4), F(1)]
    if luck > 1:
        added = sum(x * (luck - 1) for x in rar[1:])
        rar = [max(F(0), rar[0] - added)] + [x * luck for x in rar[1:]]
    total = sum(rar)
    return [100 * x / total for x in (rar[0] / 2, rar[0] / 2, rar[1], rar[2], rar[3], rar[4])]

print("local CRATE = {")
for luck in ("1", "1.5", "2", "2.5", "3", "5", "6", "8"):
    print(f"\t[{luck}] = {{ " + ", ".join(f"{float(x):.9f}" for x in crate(F(luck))) + " },")
print("}")
