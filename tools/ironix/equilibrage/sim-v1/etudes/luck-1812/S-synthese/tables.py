# Étude Luck 18/12, synthèse : met en tableaux Markdown les CSV S-*.csv (aucun calcul de jeu ici, seulement de la mise en forme).
#   python tables.py <dossier des CSV>   -> écrit les fragments sur la sortie standard, un par « ### nom »
import csv, sys
sys.stdout.reconfigure(encoding="utf-8")
FRR = {"Common": "Commun", "Uncommon": "Peu commun", "Rare": "Rare", "Epic": "Épique", "Legendary": "Légendaire", "Mythic": "Mythique", "Secret": "Secret"}
D = sys.argv[1]
def load(n):
    return list(csv.DictReader(open(f"{D}/{n}", encoding="utf-8"), delimiter=";"))
P, MU, JK, OB, TP = load("S-profils.csv"), load("S-mutations.csv"), load("S-jackpots.csv"), load("S-objets.csv"), load("S-temps.csv")
idx = {(x["modele"], x["regle_boosts"], x["boost"], x["crochetage"], x["zone"], x["colis"]): x for x in P}
def g(m, r, b, s, z, c="rayon"):
    return idx.get((m, r, b, s, str(z), c))
def fr(v, d=2):
    return f"{float(v):.{d}f}".replace(".", ",")
def money(v):
    v = float(v)
    for lim, suf in ((1e15, "Qa"), (1e12, "T"), (1e9, "B"), (1e6, "M"), (1e3, "K")):
        if v >= lim:
            return (f"{v/lim:.3g}" + " " + suf).replace(".", ",")
    return f"{v:.3g}".replace(".", ",")
def x(v, d=2):
    return "×" + fr(v, d)
def line(cells):
    print("| " + " | ".join(cells) + " |")
def head(cells):
    line(cells); line(["---"] * len(cells))
ROWS = [("Ancien (avant crochetage) = publié sans compétence", "ACT", "actuelle", "sans competence"),
        ("Publié, compétence, 0/4", "ACT", "actuelle", "0/4"), ("Publié, compétence, 2/4", "ACT", "actuelle", "2/4"),
        ("Publié, compétence, réussite moyenne (hyp.)", "ACT", "actuelle", "hyp. niveau 1"),
        ("P1 Douce, sans compétence ou 0/4", "P1", "M", "0/4"), ("P2 Moyenne, sans compétence ou 0/4", "P2", "M", "0/4"), ("P3 Par caractéristique, sans compétence ou 0/4", "P3", "M", "0/4"),
        ("P1, réussite moyenne (hyp.)", "P1", "M", "hyp. niveau 1"), ("P2, réussite moyenne (hyp.)", "P2", "M", "hyp. niveau 1"), ("P3, réussite moyenne (hyp.)", "P3", "M", "hyp. niveau 1"),
        ("P1, P2, P3 : 4/4", "P2", "M", "4/4")]
print("### revenus_absolus")
for z in range(1, 7):
    print(f"\n**Zone {z}** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)\n")
    head(["Fonctionnement", "Moyen", "P10", "Médian", "P75", "P90", "P99"])
    for lab, m, r, s in ROWS:
        a = g(m, r, "aucun boost", s, z)
        line([lab] + [money(a[k]) for k in ("revenu_moyen", "P10", "mediane", "P75", "P90", "P99")])
print("\n### crochetage")
head(["Réussites", "Publié (compétence)", "P1 Douce", "P2 Moyenne", "P3 Par caractéristique", "Forte (écartée)"])
for s in ["0/4", "1/4", "2/4", "3/4", "4/4", "hyp. niveau 1", "hyp. niveau 5"]:
    cells = [s if "/" in s else ("Réussite moyenne, " + s)]
    for m, r in (("ACT", "actuelle"), ("P1", "M"), ("P2", "M"), ("P3", "M"), ("FORTE", "M")):
        vs = [g(m, r, "aucun boost", s, z) for z in (1, 3, 6)]
        cells.append(" · ".join(f"{x(a['moyen_vs_ancien'])} / {x(a['mediane_vs_ancien'])}" for a in vs))
    line(cells)
print("\n### colis")
for z in (1, 2, 3, 4, 5, 6):
    boxes = [k[5] for k in idx if k[0] == "ACT" and k[2] == "aucun boost" and k[3] == "sans competence" and k[4] == str(z) and k[5] != "rayon"]
    for c in boxes:
        ref = g("ACT", "actuelle", "aucun boost", "sans competence", z, c)
        cells = [str(z), FRR.get(c, c), money(ref["revenu_moyen"]) + " / " + money(ref["mediane"])]
        for m, r, s in (("ACT", "actuelle", "0/4"), ("P1", "M", "0/4"), ("P2", "M", "0/4"), ("P3", "M", "0/4"), ("P2", "M", "4/4")):
            a = g(m, r, "aucun boost", s, z, c)
            cells.append(f"{x(a['moyen_vs_ancien'])} / {x(a['mediane_vs_ancien'])}")
        line(cells)
print("\n### boosts")
BO = ["x2 Luck permanent", "x3 Luck 30 min", "x3 + x2 permanent", "Server x2", "Server x4", "Server x8", "x2 permanent + Server x8", "x3 + Server x8", "cumul x3 + x2 perm + Server x8", "cumul + evenement x3", "evenement x3 seul"]
for z in (1, 3, 6):
    print(f"\n**Zone {z}** : revenu moyen / médian / P99 du rayon, rapportés à l'ancien joueur sans boost\n")
    head(["Boost", "Ancien = publié sans compétence (ou 4/4)", "Publié, compétence, réussite moyenne (hyp.)", "Proposé à 4/4 (P1, P2, P3)", "Proposé, P2 à 0/4", "Proposé, P3 à 0/4", "Proposé, P2, réussite moyenne (hyp.)"])
    for b in BO:
        cells = [b]
        for m, r, s in (("ACT", "actuelle", "sans competence"), ("ACT", "actuelle", "hyp. niveau 1"), ("P2", "M", "4/4"), ("P2", "M", "0/4"), ("P3", "M", "0/4"), ("P2", "M", "hyp. niveau 1")):
            a = g(m, r, b, s, z)
            cells.append(f"{x(a['moyen_vs_ancien'],1)} / {x(a['mediane_vs_ancien'],1)} / {x(a['P99_vs_ancien'],1)}")
        line(cells)
print("\n### regles_cumul")
head(["Cumul (à 4/4)", "Zone", "Publié", "Règle M (tout se multiplie, plafond ×50)", "Règle A (personnel + serveur)", "Sans plafond (pour mémoire)"])
for b in ["x2 permanent + Server x8", "x3 + Server x8", "cumul x3 + x2 perm + Server x8", "cumul + evenement x3"]:
    for z in (1, 3, 6):
        cells = [b, str(z)]
        for m, r in (("ACT", "actuelle"), ("P2", "M"), ("P2", "A"), ("P2", "L")):
            a = g(m, r, b, "4/4" if m != "ACT" else "sans competence", z)
            cells.append("—" if a is None else f"{x(a['moyen_vs_ancien'],0)} / {x(a['mediane_vs_ancien'],0)}")
        line(cells)
print("\n### interessant")
head(["Profil", "Zone", "Par ouverture", "Après 5", "Après 10", "Après 20"])
for lab, m, r, b, s in [("Ancien, sans boost", "ACT", "actuelle", "aucun boost", "sans competence"), ("Publié, compétence, 0/4", "ACT", "actuelle", "aucun boost", "0/4"),
        ("Publié, compétence, réussite moyenne (hyp.)", "ACT", "actuelle", "aucun boost", "hyp. niveau 1"),
        ("P1 à 0/4", "P1", "M", "aucun boost", "0/4"), ("P2 à 0/4", "P2", "M", "aucun boost", "0/4"), ("P3 à 0/4", "P3", "M", "aucun boost", "0/4"), ("P2 à 2/4", "P2", "M", "aucun boost", "2/4"), ("P3 à 2/4", "P3", "M", "aucun boost", "2/4"), ("Propositions à 4/4", "P2", "M", "aucun boost", "4/4"),
        ("Ancien, ×3 Luck", "ACT", "actuelle", "x3 Luck 30 min", "sans competence"), ("Proposé, ×3 Luck, 4/4", "P2", "M", "x3 Luck 30 min", "4/4"),
        ("Ancien, Server ×8", "ACT", "actuelle", "Server x8", "sans competence"), ("Proposé, Server ×8, 4/4", "P2", "M", "Server x8", "4/4"),
        ("Ancien, cumul + événement", "ACT", "actuelle", "cumul + evenement x3", "sans competence"), ("Proposé, cumul + événement, 4/4", "P2", "M", "cumul + evenement x3", "4/4")]:
    for z in (3, 6):
        a = g(m, r, b, s, z)
        line([lab, str(z), fr(a["interessant_pct"], 1) + " %", fr(a["interessant_5_pct"], 0) + " %", fr(a["interessant_10_pct"], 0) + " %", fr(a["interessant_20_pct"], 0) + " %"])
print("\n### mutations")
mi = {(m["modele"], m["regle_boosts"], m["boost"], m["crochetage"]): m for m in MU}
head(["Profil", "Objets mutés", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow", "Revenu moyen"])
for lab, k in [("Ancien et publié, sans Server Luck (tout joueur)", ("ACT", "actuelle", "aucun boost", "sans competence")),
        ("P1 à 0/4", ("P1", "M", "aucun boost", "0/4")), ("P2 à 0/4", ("P2", "M", "aucun boost", "0/4")), ("P2 à 2/4", ("P2", "M", "aucun boost", "2/4")),
        ("P3 à 0/4", ("P3", "M", "aucun boost", "0/4")), ("P3 à 1/4", ("P3", "M", "aucun boost", "1/4")), ("P3 à 2/4", ("P3", "M", "aucun boost", "2/4")), ("P3 à 3/4", ("P3", "M", "aucun boost", "3/4")),
        ("Propositions à 4/4", ("P2", "M", "aucun boost", "4/4")),
        ("Proposé, ×2 permanent, 4/4", ("P2", "M", "x2 Luck permanent", "4/4")), ("Proposé, ×3 Luck, 4/4", ("P2", "M", "x3 Luck 30 min", "4/4")),
        ("Publié, Server ×2", ("ACT", "actuelle", "Server x2", "sans competence")), ("Proposé, Server ×2, 4/4", ("P2", "M", "Server x2", "4/4")),
        ("Publié, Server ×4", ("ACT", "actuelle", "Server x4", "sans competence")), ("Proposé, Server ×4, 4/4", ("P2", "M", "Server x4", "4/4")),
        ("Publié, Server ×8", ("ACT", "actuelle", "Server x8", "sans competence")), ("Proposé, Server ×8, 4/4", ("P2", "M", "Server x8", "4/4")),
        ("Proposé, cumul ×48, 4/4", ("P2", "M", "cumul x3 + x2 perm + Server x8", "4/4")), ("Proposé, cumul + événement (plafond ×50), 4/4", ("P2", "M", "cumul + evenement x3", "4/4"))]:
    m = mi[k]
    line([lab, fr(m["mutes_pct"], 1) + " %"] + [fr(m[e], 2) for e in ("Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow")] + [x(m["multiplicateur_moyen"], 3)])
print("\n### jackpots")
ji = {(j["modele"], j["regle_boosts"], j["boost"], j["crochetage"], j["zone"]): j for j in JK}
def n(v):
    if v == "jamais": return v
    v = float(v)
    return ("1 sur " + (f"{v/1e6:.3g} M" if v >= 1e6 else f"{v:,.0f}".replace(",", " "))).replace(".", ",")
head(["Profil", "Zone", "Meilleure rareté et ≥ 1 t", "Meilleure rareté et ≥ 10 t", "Rainbow et ≥ 10 t", "Meilleure rareté, ≥ 2,5 t, Hacked ou Rainbow", "P99,9 ($/s)", "Part du revenu moyen venant des ≥ 10 t"])
for lab, k in [("Ancien, sans boost", ("ACT", "actuelle", "aucun boost", "sans competence")), ("P2 à 0/4", ("P2", "M", "aucun boost", "0/4")), ("P3 à 0/4", ("P3", "M", "aucun boost", "0/4")), ("Propositions à 4/4", ("P2", "M", "aucun boost", "4/4")),
        ("Publié, Server ×8", ("ACT", "actuelle", "Server x8", "sans competence")), ("Proposé, Server ×8, 4/4", ("P2", "M", "Server x8", "4/4")),
        ("Publié, cumul", ("ACT", "actuelle", "cumul x3 + x2 perm + Server x8", "sans competence")), ("Proposé, cumul, règle M", ("P2", "M", "cumul x3 + x2 perm + Server x8", "4/4")), ("Proposé, cumul, règle A", ("P2", "A", "cumul x3 + x2 perm + Server x8", "4/4")),
        ("Publié, cumul + événement", ("ACT", "actuelle", "cumul + evenement x3", "sans competence")), ("Proposé, cumul + événement, règle M (plafond ×50)", ("P2", "M", "cumul + evenement x3", "4/4"))]:
    for z in ("3", "6"):
        j = ji[k + (z,)]
        line([lab, z, n(j["meilleure_rarete_et_1t_1surN"]), n(j["meilleure_rarete_et_10t_1surN"]), n(j["rainbow_et_10t_1surN"]), n(j["meilleure_rarete_2t5_hacked_ou_rainbow_1surN"]), money(j["P99_9"]), fr(j["part_moyenne_ge10t_pct"], 0) + " %"])
print("\n### objets")
oi = {}
for o in OB:
    oi[(o["modele"], o["boost"], o["crochetage"], o["zone"], o["colis"], o["objet"])] = o
def objs(z, c, names):
    print(f"\n**Zone {z}, {'un colis pris au hasard sur le rayon' if c == 'rayon' else 'colis ' + FRR.get(c, c)}**\n")
    head(["Objet (rareté)", "Revenu à 10 kg", "Ancien", "Publié, compétence, 0/4", "P1 à 0/4", "P2 à 0/4", "P3 à 0/4", "Propositions à 4/4", "Publié, ×3 Luck", "Proposé, ×3 Luck, 4/4", "Publié, Server ×8", "Proposé, Server ×8, 4/4"])
    for nm in names:
        cells = None
        for m, b, s in (("ACT", "aucun boost", "sans competence"), ("ACT", "aucun boost", "0/4"), ("P1", "aucun boost", "0/4"), ("P2", "aucun boost", "0/4"), ("P3", "aucun boost", "0/4"), ("P2", "aucun boost", "4/4"),
                ("ACT", "x3 Luck 30 min", "sans competence"), ("P2", "x3 Luck 30 min", "4/4"), ("ACT", "Server x8", "sans competence"), ("P2", "Server x8", "4/4")):
            o = oi.get((m, b, s, str(z), c, nm))
            if o is None:
                cells = (cells or [nm, "?"]) + ["—"]; continue
            if cells is None:
                cells = [f"{nm} ({FRR.get(o['rarete'], o['rarete'])})", money(o["revenu_10kg"]) + " $/s"]
            v = float(o["pct"])
            cells.append((f"{v:.4f}" if v < 0.1 else f"{v:.2f}").replace(".", ",") + " %")
        line(cells)
names3 = [o["objet"] for o in OB if o["modele"] == "ACT" and o["boost"] == "aucun boost" and o["crochetage"] == "sans competence" and o["zone"] == "3" and o["colis"] == "rayon"]
names6 = [o["objet"] for o in OB if o["modele"] == "ACT" and o["boost"] == "aucun boost" and o["crochetage"] == "sans competence" and o["zone"] == "6" and o["colis"] == "rayon"]
names1 = [o["objet"] for o in OB if o["modele"] == "ACT" and o["boost"] == "aucun boost" and o["crochetage"] == "sans competence" and o["zone"] == "1" and o["colis"] == "rayon"]
objs(3, "rayon", [names3[0], names3[4], names3[8], names3[-1]])
objs(3, "Uncommon", [names3[0], names3[4], names3[8], names3[-1]])
objs(3, "Rare", [names3[0], names3[4], names3[8], names3[-1]])
objs(6, "rayon", [names6[0], names6[4], names6[8], names6[11], names6[12]])
objs(6, "Legendary" if any(o["colis"] == "Legendary" for o in OB) else "Légendaire", [names6[4], names6[8], names6[11], names6[12]])
objs(1, "rayon", [names1[0], names1[-1]])
print("\n### temps")
head(["Cas (joueur moyen, sans boost, 101 parties)", "Zone 2", "Zone 3", "Zone 4", "Zone 5", "Zone 6"])
cases = []
for t in TP:
    if t["cas"] not in cases: cases.append(t["cas"])
for c in cases:
    line([c] + [t["mediane_lisible"] for t in TP if t["cas"] == c])
