#!/usr/bin/env python
"""banc_comparaison.py : banc de compare_boites.py (chantier F2R, 17/12). Hors Studio, bibliothèque standard seule.

Données : les boîtes du VRAI constructeur archivé (tools/clement/f2r_ui_boutique_v9_pret.luau, relu par spec_boxes.py), puis des
relevés simulés au format de releve_boites_f2r.luau (en-tête, lignes, bornes). Reprend les essais du kit de l'autre IA (essais.py :
169 Tile homonymes dont un décalé, tronqué, classe, visibilité, texte coupé, ambiguïté, absence) et ajoute les cas réels du jeu :
clone d'un Template caché (référence acceptée), aperçu de Clément contre clone (INCOMPLET sans --apparier-ordre, écart repéré avec).
Usage : python -I banc_comparaison.py [racine du dépôt]   (code 0 = vert)
"""
import sys as _sys
_sys.dont_write_bytecode = True  # aucun __pycache__ dans les dossiers du dépôt
import copy, io, json, os, sys, tempfile, contextlib

ROOT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "ironix", "f2r", "comparaison"))
import spec_boxes as SB  # noqa: E402
import compare_boites as CB  # noqa: E402

checks, fails = 0, 0


def check(ok, msg):
    global checks, fails
    checks += 1
    if not ok:
        fails += 1
        print("ÉCHEC :", msg)


SB.CANVAS_PARENT[0] = True
spec = SB.load_spec(os.path.join(ROOT, "tools", "clement", "f2r_ui_boutique_v9_pret.luau"))
rows = []
for top in (spec if isinstance(spec, list) else spec["_arr"]):
    SB.walk(top, 0, 0, 844, 390, "", rows)
tmp = tempfile.mkdtemp()


def ref_file(data):
    p = os.path.join(tmp, "ref%d.json" % id(data))
    json.dump(data, open(p, "w", encoding="utf-8"))
    return p


def releve(data, tronque=False, stage="E"):
    p = os.path.join(tmp, "rel%d.txt" % id(data))
    lines = [json.dumps(dict(r, vis=r["visible"], chain=r["visible"])) for r in data]
    body = "@@F2R@@\n" + json.dumps({"screen": "UI_RobuxShop_v2", "stage": stage, "count": len(lines), "enabled": True, "rootW": 633, "rootH": 292}) + "\n" + "\n".join(lines) + "\n@@FIN@@"
    open(p, "w", encoding="utf-8").write(body[:-8] if tronque else body)
    return p


def run(*argv):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        code = CB.main(list(argv))
    return code, out.getvalue()


R = ref_file(rows)
# 1-2 : identique, puis un des 169 Tile homonymes décalé de 100 px (l'ancien comparateur n'en gardait qu'un par chemin)
code, out = run("--ref", R, "--ref-card", "Content/Panel", "--got", releve(rows), "--got-card", "Content/Panel")
check(code == 0, "Panel identique : 0 écart (%d) %s" % (code, out[-200:]))
tiles = [r for r in rows if r["path"].endswith("/Content/Panel/Pattern/Tile")]
check(len(tiles) == 169, "169 Tile homonymes (%d)" % len(tiles))
moved = copy.deepcopy(rows)
next(r for r in moved if r["path"].endswith("/Content/Panel/Pattern/Tile"))["x"] += 100
code, out = run("--ref", R, "--ref-card", "Content/Panel", "--got", releve(moved), "--got-card", "Content/Panel")
check(code == 1 and out.count("géométrie") == 1, "un Tile décalé repéré (%d) %s" % (code, out[-300:]))
# 3 : relevé tronqué
code, out = run("--ref", R, "--ref-card", "Content/Crate", "--got", releve(rows, tronque=True), "--got-card", "Content/Crate")
check(code == 2 and "INCOMPLET" in out, "relevé tronqué refusé (%d)" % code)
# 4-6 : classe, visibilité, texte coupé sur un élément de la caisse
for key, val, mot in (("cls", "Frame", "classe"), ("visible", False, "visibilité"), ("fits", False, "texte coupé")):
    alt = copy.deepcopy(rows)
    next(r for r in alt if r["path"].endswith("/Crate/BuyRow/BuyButton1/Content/Price"))[key] = val
    code, out = run("--ref", R, "--ref-card", "Content/Crate", "--got", releve(alt), "--got-card", "Content/Crate")
    check(code == 1 and mot in out, "%s repéré (%d) %s" % (mot, code, out[-200:]))
# 7-8 : élément manquant, élément en plus
alt = [r for r in rows if not r["path"].endswith("/Crate/BuyRow/BuyButton2/Content/Price")]
code, out = run("--ref", R, "--ref-card", "Content/Crate", "--got", releve(alt), "--got-card", "Content/Crate")
check(code == 1 and "manquant" in out, "élément manquant repéré (%d)" % code)
alt = copy.deepcopy(rows)
extra = dict(next(r for r in alt if r["path"].endswith("/Content/Crate")), path=next(r for r in alt if r["path"].endswith("/Content/Crate"))["path"] + "/Intrus", cls="Frame", f2r="x")
alt.append(extra)
code, out = run("--ref", R, "--ref-card", "Content/Crate", "--got", releve(alt), "--got-card", "Content/Crate")
check(code == 1 and "en plus" in out, "élément en plus repéré (%d)" % code)
# 9-10 : carte ambiguë, carte absente
code, out = run("--ref", R, "--ref-card", "Panel", "--got", releve(rows), "--got-card", "Panel")
check(code == 2, "carte ambiguë refusée (%d)" % code)
code, out = run("--ref", R, "--ref-card", "Inexistant", "--got", releve(rows), "--got-card", "Inexistant")
check(code == 2, "carte absente refusée (%d)" % code)
# 11 : identifiants homonymes vides (Header/F2R_Inner sans F2R) : INCOMPLET, jamais un faux vert
code, out = run("--ref", R, "--ref-card", "Window/HeaderBand", "--got", releve(rows), "--got-card", "Window/HeaderBand")
check(code in (0, 2), "HeaderBand : vert seulement s'il n'y a pas d'homonymes sans id (%d) %s" % (code, out[-160:]))
# 12 : clone du jeu contre son Template caché (mêmes identifiants) : accepté (le kit refusait : « référence masquée »)
base = "/Root/Window/List/Content/GamepassesSection/Grid/Template"
clone = [dict(copy.deepcopy(r), path=r["path"].replace(base, "/Root/Window/List/Content/GamepassesSection/Grid/Card_FastOpen")) for r in rows if r["path"] == base or r["path"].startswith(base + "/")]
for r in clone:
    if r["path"].endswith("/Card_FastOpen"):
        r["visible"] = True
code, out = run("--ref", R, "--ref-card", "GamepassesSection/Grid/Template", "--got", releve(clone), "--got-card", "Card_FastOpen")
check(code == 0, "clone identique à son Template caché : accepté, 0 écart (%d) %s" % (code, out[-200:]))
# 13-14 : aperçu de Clément (Preview_2, Long Lock) contre clone du Template : INCOMPLET par défaut, écarts réels avec --apparier-ordre
code, out = run("--ref", R, "--ref-card", "GamepassesSection/Grid/Preview_2", "--got", releve(clone), "--got-card", "Card_FastOpen")
check(code == 2, "aperçu contre clone : INCOMPLET sans appariement explicite (%d)" % code)
code, out = run("--ref", R, "--ref-card", "GamepassesSection/Grid/Preview_2", "--got", releve(clone), "--got-card", "Card_FastOpen", "--apparier-ordre")
check(code == 1 and "Icon : géométrie" in out, "uniformisation repérée : l'icône de Long Lock n'est pas à sa place (%d) %s" % (code, out[-300:]))
print("banc comparaison : %d vérification(s), %d échec(s)" % (checks, fails))
sys.exit(1 if fails else 0)
