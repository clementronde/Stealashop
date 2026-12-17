#!/usr/bin/env python
"""banc_listes.py : banc du mode --listes du convertisseur (chantier F2R, 17/12). Hors Studio, bibliothèque standard seule.

Entrée : la VRAIE géométrie de la boutique v26 telle que le constructeur archivé la pose (tools/clement/f2r_ui_boutique_v9_pret.luau,
cartes Preview_n comprises), relue par spec_boxes.py, puis remise sous forme d'extrait Figma SANS texte ni image (cadres pleins) :
la structure et les boîtes sont réelles, le dessin non. Le convertisseur de CE dépôt (tools/clement/figma2roblox/f2r_convert.py)
la convertit avec --drop-previews --canvas-parent --listes ; f2r_render (Pillow, textes) est remplacé par un module vide (aucun
texte dans l'extrait).

Contrôles :
  A. structure produite (celle de la v7 en PROD, que RobuxShopController ajuste : Content = UIListLayout + rapport ; blocs à rapport ;
     sections à rapport ; Grid = UIGridLayout ; Crate et Featured enveloppés { Shadow, Card } ; Panel hors du flux ; aperçus et leurs
     ombres retirés ; BuyButton1 à 3 en TextButton) ;
  B. hauteurs : pour 0, 1, 6, 7, 12 boosts, puis 12 → 6 → 0 → 7, et Starter Pack montré puis caché, la hauteur de la grille BOOSTS
     et celle de Content suivent les cartes réellement montrées. ATTENDU calculé sur les cartes Preview_n de la maquette (hauteur
     d'une carte, écart entre deux cartes, hauteur de Featured et écart entre blocs), jamais sur la sortie du convertisseur.
     CALCUL TESTÉ : la sortie du convertisseur passée dans une copie Python de fitGrid et fitContent (RobuxShopController.luau
     :1790 et :1899). Le vrai code Luau de ces deux fonctions est déjà prouvé sur cette structure par le banc a208 (tests.v2) :
     ce banc prouve que la STRUCTURE produite leur donne les bonnes hauteurs, pas le moteur de mise en page de Roblox (LAB).
Usage : python -I banc_listes.py [racine du dépôt]   (code 0 = vert, 1 = échec)
"""
import sys as _sys
_sys.dont_write_bytecode = True  # aucun __pycache__ dans les dossiers du dépôt
import json, os, sys, types, tempfile, io, contextlib

ROOT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", ".."))
F2R = os.path.join(ROOT, "tools", "clement", "figma2roblox")
sys.path.insert(0, os.path.join(ROOT, "tools", "ironix", "f2r", "comparaison"))
import spec_boxes as SB  # noqa: E402

checks, fails = 0, 0


def check(ok, msg):
    global checks, fails
    checks += 1
    if not ok:
        fails += 1
        print("ÉCHEC :", msg)


def near(a, b, tol=0.6):
    return abs(a - b) <= tol


# ---------------------------------------------------------------- extrait synthétique depuis la géométrie réelle
SB.CANVAS_PARENT[0] = True
spec = SB.load_spec(os.path.join(ROOT, "tools", "clement", "f2r_ui_boutique_v9_pret.luau"))
rows = []
for top in (spec if isinstance(spec, list) else spec["_arr"]):
    SB.walk(top, 0, 0, 844, 390, "", rows)
by = {r["path"]: r for r in rows}


def figma_tree():
    nodes = {}
    for r in rows:
        name = r["path"].split("/")[-1]
        if name.startswith("F2R_"):
            continue
        parent = r["path"].rsplit("/", 1)[0]
        nodes[r["path"]] = {"id": r["f2r"] or r["path"], "name": name, "type": "FRAME", "x": r["x"], "y": r["y"], "w": r["w"], "h": r["h"],
                            "fills": [{"t": "solid", "c": "#808080", "a": 1}], "children": [], "_p": parent}
        if r["visible"] is False:
            nodes[r["path"]]["hidden"] = True
        sh = by.get(parent + "/F2R_Shadow_" + name)
        if sh and sh["cls"] == "Frame":
            nodes[r["path"]]["fx"] = [{"t": "drop", "c": "#000000", "a": 0.45, "ox": round(sh["x"] - r["x"], 3), "oy": round(sh["y"] - r["y"], 3), "blur": 0, "spread": 0}]
        if r["cls"] == "ScrollingFrame":
            nodes[r["path"]].update(cls="ScrollingFrame", scrollY=True, clip=True)
    for p, n in nodes.items():
        if n["_p"] in nodes:
            nodes[n["_p"]]["children"].append(n)
    for p, n in nodes.items():   # coordonnées relatives au parent
        par = nodes.get(n["_p"])
        if par:
            n["rx"], n["ry"] = n["x"] - par["x"], n["y"] - par["y"]
        else:
            n["rx"], n["ry"] = n["x"], n["y"]
    for n in nodes.values():
        n["x"], n["y"] = round(n.pop("rx"), 3), round(n.pop("ry"), 3)
        n.pop("_p")
        if not n["children"]:
            n.pop("children")
    root = nodes["/Root"]
    return {"meta": {"file": "synthetique", "rootId": "0:0", "name": "boutique v26 (géométrie du constructeur archivé)", "w": 844, "h": 390},
            "stats": {}, "images": {}, "tree": {"id": "0:0", "name": "UI_RobuxShop_v2", "type": "FRAME", "x": 0, "y": 0, "w": 844, "h": 390, "children": [root]}}


tmp = tempfile.mkdtemp()
src = os.path.join(tmp, "boutique_synth.json")
json.dump(figma_tree(), open(src, "w", encoding="utf-8"))
conf = {
    "listes": [{"chemin": "Root/Window/List/Content", "decor": ["Panel"]}],
    "grilles": [{"chemin": "Root/Window/List/Content/BoostsSection/Grid", "colonnes": 1},
                {"chemin": "Root/Window/List/Content/GamepassesSection/Grid"},
                {"chemin": "Root/Window/List/Content/CashSection/Grid"},
                {"chemin": "Root/Window/List/Content/SpeedSection/Grid"}],
}
conf_path = os.path.join(tmp, "listes.json")
json.dump(conf, open(conf_path, "w", encoding="utf-8"))
out = os.path.join(tmp, "boutique_listes.luau")

sys.modules["f2r_render"] = types.ModuleType("f2r_render")  # textes seulement : aucun texte dans l'extrait
sys.path.insert(0, F2R)
import f2r_convert as C  # noqa: E402
sys.argv = ["f2r_convert.py", src, "--screen", "UI_RobuxShop_v2_F2R", "--out", out, "--drop-previews", "--canvas-parent", "--listes", conf_path, "--date", "2026-12-17"]
log = io.StringIO()
with contextlib.redirect_stdout(log):
    try:
        C.main()
    except SystemExit as e:
        if e.code not in (None, 0, 3):
            print(log.getvalue()); raise
print("\n".join(l for l in log.getvalue().splitlines() if l.startswith("LISTES") or l.startswith("  liste") or l.startswith("  grille") or "ALERTE" in l))

# ---------------------------------------------------------------- A. structure
gen = SB.load_spec(out)
tops = gen if isinstance(gen, list) else gen["_arr"]


def find(node, names):
    cur = node
    for nm in names:
        hits = [k for k in (cur.get("k") or []) if k.get("n") == nm]
        if len(hits) != 1:
            return None
        cur = hits[0]
    return cur


def mods(node):
    return {k["c"]: k.get("p", {}) for k in (node.get("k") or []) if "n" not in k}


def kids(node):
    return [k for k in (node.get("k") or []) if "n" in k]


root = tops[0]
lst = find(root, ["Window", "List"])
content = find(lst, ["Content"])
check(content is not None, "Content présent")
m = mods(content)
check("UIListLayout" in m and "UIAspectRatioConstraint" in m, "Content : UIListLayout + UIAspectRatioConstraint (structure v7)")
names = [k["n"] for k in kids(content)]
check(names[0] == "F2R_Spacer_Top" and names[-1] == "F2R_Spacer_Bottom", "marges haute et basse en cadres à rapport fixe : %s" % names)
check([n for n in names if not n.startswith("F2R_Spacer")] == ["Crate", "Featured", "GamepassesSection", "BoostsSection", "CashSection", "SpeedSection"],
      "blocs dans l'ordre de la maquette : %s" % names)
orders = [k["p"].get("LayoutOrder") for k in kids(content)]
check(orders == sorted(orders) and None not in orders, "LayoutOrder croissant : %s" % orders)
check(all("UIAspectRatioConstraint" in mods(k) for k in kids(content)), "chaque bloc a son rapport")
for blk in ("Crate", "Featured"):
    w = find(content, [blk])
    check(w is not None and [k["n"] for k in kids(w)] == ["Shadow", "Card"], "%s enveloppé { Shadow, Card } (l'ombre se cache avec la carte)" % blk)
check([k["n"] for k in kids(lst)][0] == "Panel", "Panel sorti du flux, dans le canevas, derrière Content")
check("UIAspectRatioConstraint" in mods(find(lst, ["Panel"])), "Panel à rapport fixe (le motif ne s'étire pas)")
bgrid = find(content, ["BoostsSection", "Grid"])
gl = mods(bgrid).get("UIGridLayout")
check(gl is not None and gl.get("FillDirectionMaxCells") == 1, "BOOSTS : UIGridLayout, 1 colonne")
check(not any(k["n"].startswith(("Preview_", "F2R_Shadow_Preview_")) for k in kids(bgrid)), "aperçus et leurs ombres retirés")
tpl = find(bgrid, ["Template"])
check(tpl is not None and [k["n"] for k in kids(tpl)] == ["Shadow", "Card"] and tpl["p"].get("Visible") is False, "Template enveloppé et caché")
txt = open(out, encoding="utf-8").read()
check(txt.count('n="F2R_Shadow_Preview_') == 0, "aucune ombre d'aperçu dans le script")
for i in (1, 2, 3):
    check(('n="BuyButton%d",c="TextButton"' % i) in txt, "BuyButton%d généré en TextButton" % i)
check("UIAspectRatioConstraint" in mods(find(content, ["BoostsSection"])), "BoostsSection a son rapport (fitGrid s'applique)")

# ---------------------------------------------------------------- B. hauteurs (attendu tiré des aperçus de la maquette)
P = "/Root/Window/List/Content/BoostsSection/Grid/"
p1, p2 = by[P + "Preview_1"], by[P + "Preview_2"]
CARD, GAP = p1["h"], p2["y"] - (p1["y"] + p1["h"])
feat, gps = by["/Root/Window/List/Content/Featured"], by["/Root/Window/List/Content/GamepassesSection"]
crate = by["/Root/Window/List/Content/Crate"]
BLOCK_GAP = feat["y"] - (crate["y"] + crate["h"])
FEAT_H = feat["h"]


def ud(v):
    return v["args"] if isinstance(v, dict) else [0, 0, 0, 0]


class Sim:
    """Copie de fitGrid / fitContent (RobuxShopController.luau :1790, :1861, :1899) sur les tables du script généré."""

    def __init__(self):
        self.content = content
        self.cw = 1.0  # largeur de Content = 1 unité
        c_ratio = mods(content)["UIAspectRatioConstraint"]["AspectRatio"]
        ll = mods(content)["UIListLayout"]
        total = 1 / c_ratio
        self.gap = ud(ll["Padding"] if "Padding" in ll else None)[0] if False else ll["Padding"]["args"][0] * total
        self.blocks = {k["n"]: {"node": k, "ratio": mods(k)["UIAspectRatioConstraint"]["AspectRatio"], "sx": ud(k["p"]["Size"])[0], "vis": True} for k in kids(content)}
        h = sum(b["sx"] / b["ratio"] for b in self.blocks.values())
        self.extra = max(0.0, total - h - self.gap * (len(self.blocks) - 1))
        sec = find(content, ["BoostsSection"])
        grid = find(sec, ["Grid"])
        lay = mods(grid)["UIGridLayout"]
        s_ratio = self.blocks["BoostsSection"]["ratio"]
        height = 1 / s_ratio
        gh = ud(grid["p"]["Size"])[2] * height
        self.fit = {"height": height, "gridHeight": gh, "cell": ud(lay["CellSize"])[2] * gh, "gap": ud(lay["CellPadding"])[2] * gh, "cols": lay["FillDirectionMaxCells"]}
        self.s_sx = self.blocks["BoostsSection"]["sx"]

    def fit_grid(self, count):
        f = self.fit
        rows = max(1, -(-count // f["cols"]))
        grid_h = rows * f["cell"] + (rows - 1) * f["gap"]
        height = f["height"] - f["gridHeight"] + grid_h
        self.blocks["BoostsSection"]["ratio"] = 1 / height
        return grid_h

    def fit_content(self):
        vis = [b for b in self.blocks.values() if b["vis"]]
        h = sum(b["sx"] / b["ratio"] for b in vis)
        return h + self.gap * max(0, len(vis) - 1) + self.extra

    def px(self, widths, section=False):
        W = by["/Root/Window/List/Content"]["w"] * (self.s_sx if section else 1.0)
        return widths * W


sim = Sim()
W = by["/Root/Window/List/Content"]["w"]
base_total = sim.px(sim.fit_content())
prev = None
for n in (0, 1, 6, 7, 12, 6, 0, 7):
    sim.blocks["BoostsSection"]["vis"] = n > 0          # section vide cachée (buildV2 : setVisible(section.frame, #list > 0))
    gh = sim.px(sim.fit_grid(n), section=True)
    want = (n * CARD + (n - 1) * GAP) if n > 0 else None
    if n > 0:
        check(near(gh, want), "BOOSTS %d carte(s) : grille %.1f px, attendu %.1f (maquette : carte %.1f, écart %.1f)" % (n, gh, want, CARD, GAP))
    total = sim.px(sim.fit_content())
    if prev is not None and n > 0 and prev[0] > 0:
        check(near(total - prev[1], (n - prev[0]) * (CARD + GAP), 1.0), "Content suit le nombre de boosts (%d → %d) : %+.1f px, attendu %+.1f" % (prev[0], n, total - prev[1], (n - prev[0]) * (CARD + GAP)))
    prev = (n, total)
sim.blocks["BoostsSection"]["vis"] = True
sim.fit_grid(12)
with_feat = sim.px(sim.fit_content())
sim.blocks["Featured"]["vis"] = False
without = sim.px(sim.fit_content())
check(near(with_feat - without, FEAT_H + BLOCK_GAP, 1.0), "Starter Pack caché : Content perd %.1f px, attendu %.1f (carte + un écart, aucun trou)" % (with_feat - without, FEAT_H + BLOCK_GAP))
sim.blocks["Featured"]["vis"] = True
check(near(sim.px(sim.fit_content()), with_feat, 0.01), "Starter Pack revenu : même hauteur qu'avant")
print("banc listes : %d vérification(s), %d échec(s)" % (checks, fails))
sys.exit(1 if fails else 0)
