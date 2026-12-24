# Attentes du banc luckpaliers (L-1035), calculées À PART : rien n'est lu du dépôt. Tables recopiées à la main de Config
# (ShelfOpen.BoxRarityOdds, Monetization.Crate à 5 objets, Wheel.Sectors) le 24/12 ; la règle est réécrite ici depuis les décisions
# (18/12 : les ×N s'additionnent ; 24/12 : un seul palier de Luck compte), sans Shared/ChanceDetails, OpenLuck ni LuckP3.
#   python attentes.py > attentes.luau
ORDER = ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret"]
BOX = {
    "Common": [88.841, 9, 1.8, 0.3, 0.05, 0.008, 0.001],
    "Uncommon": [23, 64.29, 10, 2.3, 0.34, 0.06, 0.01],
    "Epic": [3, 8, 20, 57.6, 9.1, 2, 0.3],
    "Mythic": [1, 2, 3, 8, 20, 57, 9],
}
ZONES = {1: ["Common", "Uncommon"], 3: ["Common", "Uncommon", "Rare"], 6: ["Rare", "Epic", "Legendary", "Mythic", "Secret"], 7: ["Epic", "Legendary", "Mythic", "Secret"]}
SUMS = [1, 2, 4, 8, 16, 32, 64, 5, 67, 75]  # palier seul, ×2 + dose ×3, ×64 + dose ×3, ×64 + dose ×3 + Server ×8

def shelf(zone, box, s, picks):
    # Luck utile : ce qui dépasse ×1, plus le coefficient du crochetage (0,6 à 0/4 jusqu'à 1 à 4/4).
    x = s - 1 + 0.6 + 0.1 * picks
    home, parts = ORDER.index(box), {}
    for r in ZONES[zone]:
        up = ORDER.index(r) - home
        base = BOX[box][ORDER.index(r)]
        parts[r] = base / x ** 0.5 if up < 0 else base if up == 0 else base * 1.66 * x / 20 ** up
    total = sum(parts.values())
    return {r: 100 * v / total for r, v in parts.items()}

def event(box, s):
    # Rayon d'événement : la rareté du colis est un minimum, ni zone ni cran.
    home = ORDER.index(box)
    parts = {r: BOX[box][i] * (1.66 * s if i > home else 1) for i, r in enumerate(ORDER) if i >= home}
    total = sum(parts.values())
    return {r: 100 * v / total for r, v in parts.items()}

def crate(s):
    # Caisse à 5 objets, 60 / 25 / 10 / 4 / 1 : la case k vaut s fois sa chance tant qu'il reste de la place, en partant de la meilleure.
    left, out = 100.0, []
    for base in (1, 4, 10, 25):
        got = min(base * s, left)
        out.append(got)
        left -= got
    return [left] + out[::-1]

def wheel(s):
    # 8 secteurs ; les quatre rares (poids 7 et moins) × s, la hausse prise sur 5 MIN CASH ; aucun secteur sous 1 % du total.
    w = [30, 20, 15, 5, 15, 7, 5, 3]
    rare = [3, 5, 6, 7]
    w[0] = max(0, 30 - sum(w[i] for i in rare) * (s - 1))
    for i in rare:
        w[i] *= s
    total, top = sum(w), w.index(max(w))
    if s > 1:
        for i in range(8):
            if i != top and w[i] < total / 100:
                w[top] -= total / 100 - w[i]
                w[i] = total / 100
    return [100 * v / total for v in w]

def luau(d):
    return "{ " + ", ".join(f"{k} = {v:.10f}" for k, v in d.items()) + " }"

print("-- ATTENTES (attentes.py, calcul à part ; ne pas éditer à la main)")
print("WANT_SHELF = {")
for zone, box in ((1, "Common"), (3, "Uncommon"), (6, "Epic"), (7, "Epic")):
    for picks in (0, 4):
        print(f"\t{{ zone = {zone}, box = \"{box}\", picks = {picks}, sums = {{")
        for s in SUMS:
            print(f"\t\t[{s}] = {luau(shelf(zone, box, s, picks))},")
        print("\t} },")
print("}")
print("WANT_EVENT = {")
for s in SUMS:
    print(f"\t[{s}] = {luau(event('Mythic', s))},")
print("}")
for name, fn in (("WANT_CRATE", crate), ("WANT_WHEEL", wheel)):
    print(name + " = {")
    for s in SUMS:
        print(f"\t[{s}] = {{ " + ", ".join(f"{v:.10f}" for v in fn(s)) + " },")
    print("}")
