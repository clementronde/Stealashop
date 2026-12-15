# f2r_prep_boutique.py : boutique v9 (Figma 1168:4549, validée par Clément le 14/12) -> JSON prêt pour f2r_convert.py.
# Écrit à part de f2r_prep.py (un autre agent y modifie two_states) : il n'en importe que les petits outils (load, save, walk, _arrow_frames).
# Usage : python -I -X utf8 f2r_prep_boutique.py <sortie.json> [--h 390] [--viewport 287] [--scroll 512]
#   390 / 287 / 512 : fenêtre téléphone, la liste a défilé de 512 px (cadre Figma 1171:4549, « Gamepasses + VIP »)
#   421 / 318 / 0   : cadre Figma 1170:6187 (haut de la liste, caisse exclusive entière) ; comparaison seulement.
#   --scroll 0 et 390 : l'état de départ de la fenêtre (script livré).
# Noms du contrat (src/shared/Contract/UI.luau, UI_RobuxShop_v2) : CloseButton, List, <Section>.Grid.Template.{Icon,ItemName,Price,BuyButton},
# Crate (ItemName, Odds.Odd_n.Chance, BuyRow.BuyButtonN, ChancesButton, NewBadge), Featured (BuyButton, Timer). Les noms Tabs.* du contrat
# n'existent pas dans la maquette v9 (pas d'onglets) : à signaler à Cantin.
import json, copy, sys, math, argparse
import f2r_prep as P

RAW = "data/boutique_v9_raw.json"
ROOTS = "data/boutique_v9_roots.json"
T0 = 68.0           # y (coordonnées de la liste de 4425 px) du haut de la fenêtre de liste quand elle n'a pas défilé
LIST_W, LIST_H = 760.0, 4395.606
BAND = (27.031, 19.061, 789.939, 78.879)   # HeaderBand
VIEW_X, VIEW_Y = 42.0, 97.939              # ListViewport

# position (x, y) de chaque élément dans la liste de 760 x 4425 (cadre Figma 1168:4550)
POS = {
    "Card_ExclusiveCrate": (23.03, 86.36), "Card_StarterPack": (23.03, 373.64), "VipFeatured": (23.03, 609.7),
    "Card_Pass_AUTOCOLLECT": (23.0, 842.61), "Card_Pass_QUICKLOCK": (387.0, 842.61), "Card_Pass_+4DISPLAYS": (205.0, 1045.61),
    "Card_Boost_x2ServerLuck": (23, 1321.61), "Card_Boost_x4ServerLuck": (23, 1468.61), "Card_Boost_x8ServerLuck": (23, 1616.61),
    "Card_Cash_x2": (23, 1764.61), "Card_Cash_x4": (23, 1912.61), "Card_Cash_x8": (23, 2060.61), "Card_Cash_MAX_x16": (23, 2208.61),
    "Card_Speed_x2": (23, 2356.61), "Card_Speed_x4": (23, 2504.61), "Card_Speed_x8": (23, 2652.61), "Card_Speed_MAX_x16": (23, 2800.61),
    "Card_Boost_OpenInstantly": (23, 2948.61),
    "Card_Cash_Cash10": (23.03, 3168.48), "Card_Cash_Cash30": (265.43, 3168.48), "Card_Cash_Cash60": (507.82, 3168.48),
    "Card_Cash_Cash180": (23.03, 3372.3), "Card_Cash_Cash300": (386.91, 3372.3), "Card_Cash_Cash720": (23.03, 3616.42),
    "Card_Speed_Speed10": (23.03, 3921.58), "Card_Speed_Speed30": (265.43, 3921.58), "Card_Speed_Speed60": (507.82, 3921.58),
    "Card_Speed_Speed180": (23.03, 4125.39), "Card_Speed_Speed480": (386.91, 4125.39),
}
# titres de section : (id du texte, position, [(id icône, position)])
TITLES = {
    "Gamepasses": ("1168:4969", (287.3, 557.88), [("1168:4970", (238.94, 553.85)), ("1168:4971", (481.33, 553.85))]),
    "Boosts": ("1168:4739", (324.0, 1269.61), [("1168:5303", (275.79, 1265.61)), ("1168:5304", (443.91, 1265.61))]),
    "Buy Cash": ("1168:5228", (310.91, 3116.67), [("1168:5229", (262.55, 3112.64)), ("1168:5230", (457.15, 3112.64))]),
    "Buy Speed": ("1168:5791", (305.15, 3869.76), [("1168:5792", (255.64, 3865.73)), ("1168:5793", (464.06, 3865.73))]),
}
HEADER = {"Header": (-14.969, -10.939), "Exclusive Shop!": (270.605, 13.242), "UI_Icon_Shop": (214.184, -1.727), "CloseButton": (709.9, 3.45)}

CONTAINER_PAD = 4.0   # les cadres sans dessin (BuyRow, sections, grilles) dépassent de 4 px leurs enfants : aucun texte n'y touche le bord
GREYED = ("Locked", "DisabledVeil")        # états grisés retirés (règle de Clément : un bouton d'achat n'est jamais grisé)
DROP_HIDDEN_DECOR = ("IconHex", "Pedestal")  # décor caché fait de vecteurs : jamais dessiné


def node(i, name, x, y, w, h, kids=None, **kw):
    n = {"id": i, "name": name, "type": "FRAME", "x": x, "y": y, "w": w, "h": h}
    if kids is not None:
        n["children"] = kids
    n.update(kw)
    return n


def reid(n, prefix):
    n["id"] = prefix + n["id"]


def hidden_copy(t, name):
    c = copy.deepcopy(t)
    c["name"] = name
    c["hidden"] = True
    P.walk(c, lambda n: reid(n, "T"))
    return c


def container(i, name, kids, box=None, **kw):
    """Cadre sans dessin qui entoure kids (coordonnées de la liste) ; les enfants passent en coordonnées relatives."""
    if box is None:
        x0 = min(k["x"] for k in kids); y0 = min(k["y"] for k in kids)
        x1 = max(k["x"] + k["w"] for k in kids); y1 = max(k["y"] + k["h"] for k in kids)
        box = (x0, y0, x1 - x0, y1 - y0)
    for k in kids:
        k["x"] -= box[0] - CONTAINER_PAD; k["y"] -= box[1] - CONTAINER_PAD
    return node(i, name, box[0] - CONTAINER_PAD, box[1] - CONTAINER_PAD, box[2] + 2 * CONTAINER_PAD, box[3] + 2 * CONTAINER_PAD, kids, **kw)


class Prep:
    def __init__(self):
        raw = P.load(RAW)
        self.by_id = raw
        self.by_name = {v["tree"]["name"]: v["tree"] for v in raw.values()}
        self.images = {}
        for v in raw.values():
            self.images.update(v["images"])
        self.roots = P.load(ROOTS)
        self.removed = []

    def clean(self, t):
        removed = self.removed
        def fix(n):
            out = []
            for k in n.get("children", []):
                if k["name"] in GREYED:
                    removed.append("%s dans %s" % (k["name"], t["name"])); continue
                if k["name"] in DROP_HIDDEN_DECOR and k.get("hidden"):
                    continue
                if k["name"] == "Label" and n["name"].startswith("Perk"):
                    k["clip"] = False   # le texte de la pastille n'est jamais coupé par son cadre (TextScaled peut dépasser d'un pixel)
                if k["name"] == "Sparkle" and k["type"] == "VECTOR":
                    k["type"] = "STAR"; k.pop("vector", None)
                elif k["name"] == "GainArrow" and k["type"] == "VECTOR":
                    k = P._arrow_frames(k)
                elif k["name"] == "Price" and k["type"] == "FRAME" and len(k.get("children", [])) == 1 and k["children"][0]["type"] == "TEXT":
                    tx = k["children"][0]
                    tx["name"] = "Price"; tx["x"] += k["x"]; tx["y"] += k["y"]
                    k = tx
                out.append(k)
            if "children" in n:
                n["children"] = out
        P.walk(t, fix)
        return t

    def card(self, name, new_name=None, title_to="ItemName", effect_to=None):
        t = copy.deepcopy(self.by_name[name])
        self.clean(t)
        for c in t["children"]:
            if c["name"] == "Title" and title_to:
                c["name"] = title_to
            elif c["name"] == "Effect" and effect_to:
                c["name"] = effect_to
        t["name"] = new_name or name
        return t


def stack_named(card, stack):
    """Preview : ImageStack > <Kind>_<n> > Img_n (même convention que la v8.6, lue par Cantin)."""
    for k in card["children"]:
        if k["name"] == "ImageStack":
            k["children"] = [{"id": k["id"] + "c", "name": stack, "type": "FRAME", "x": 0, "y": 0, "w": k["w"], "h": k["h"],
                              "children": [dict(kk, name="Img_%d" % (m + 1)) for m, kk in enumerate(k["children"])]}]


TEXT_PAD = 3.0   # px de maquette de chaque côté : le contour d'un texte (UIStroke) et l'écart de police ne sont jamais rognés


def grow(n, px, py):
    """Agrandit un cadre sans dessin de px / py de chaque côté, ses enfants restant au même endroit."""
    n["x"] -= px; n["y"] -= py; n["w"] += 2 * px; n["h"] += 2 * py
    for k in n.get("children", []) or []:
        k["x"] += px; k["y"] += py


def loosen_text(n, parent=None):
    """Un texte à largeur automatique a, dans Figma, une boîte exactement aussi large que ses lettres : le contour noir et la moindre
    différence de police le font sortir de la boîte (bord plat sur le dernier E de CRATE, le « ! » de VIP). On élargit la boîte de
    TEXT_PAD de chaque côté, en gardant le texte au même endroit (gauche : à droite ; droite : à gauche ; centre : des deux côtés),
    sans dépasser le cadre du parent. Les textes sur plusieurs lignes gardent leur largeur (le retour à la ligne en dépend)."""
    for k in n.get("children", []) or []:
        loosen_text(k, n)
    if (n["name"] == "Label" and parent is not None and parent["name"].startswith("Perk")) or n["name"].startswith("OldPriceRow"):
        grow(n, 4.0, 6.0)   # cadres sans dessin : les textes qu'ils portent ne touchent plus leur bord
    if n.get("type") != "TEXT" or not n.get("text") or parent is None:
        return
    t = n["text"]
    if t.get("auto") != "WIDTH_AND_HEIGHT" or "\n" in t.get("chars", ""):
        return
    rl = max(0.0, n["x"])
    rr = max(0.0, parent["w"] - (n["x"] + n["w"]))
    if not parent.get("clip") and not parent.get("fills") and not parent.get("stroke"):
        rl = rr = 1e9   # parent sans dessin ni coupe (pastille de texte, ligne de prix) : la boîte du texte peut le dépasser
    ha = t.get("ha", "LEFT")
    if ha == "CENTER":
        p = min(TEXT_PAD, rl, rr)
        n["x"] -= p; n["w"] += 2 * p
    elif ha == "RIGHT":
        p = min(2 * TEXT_PAD, rl)
        n["x"] -= p; n["w"] += p
    else:
        p = min(2 * TEXT_PAD, rr)
        n["w"] += p
    if n["name"] == "Effect" and n["y"] + n["h"] > parent["h"] - 5:
        n["y"] -= 1.0   # sous-titre collé au bas de sa carte : 1 px plus haut (marge de 2 px à l'ombre)



CHIP_K = 0.72   # 15/12, demande de Clément : puces de rareté (objet + %) plus petites pour que les boutons Robux soient visibles tout de suite


def compact_crate_chips(crate):
    """Réduit les icônes des puces d'odds de CHIP_K (textes de rareté et de % inchangés, lisibles à 12 px réels), remonte les textes,
    garde les bas des puces alignés, retire la hauteur gagnée à l'Odds, remonte BuyRow et raccourcit la carte. Renvoie la hauteur gagnée."""
    odds = next(c for c in crate["children"] if c["name"] == "Odds")
    deltas = {}
    for o in odds["children"]:
        ic = next(c for c in o["children"] if c["name"] == "Icon")
        cx, cy = ic["x"] + ic["w"] / 2, ic["y"] + ic["h"] / 2
        old_h = ic["h"]
        ic["w"], ic["h"] = ic["w"] * CHIP_K, ic["h"] * CHIP_K
        ic["x"] = cx - ic["w"] / 2
        d = old_h - ic["h"]
        deltas[id(o)] = d
        for c in o["children"]:
            if c["name"] in ("Chance", "Rarity"):
                c["y"] -= d
            elif c["name"] == "Rays":
                rcx, rcy = c["x"] + c["w"] / 2, c["y"] + c["h"] / 2
                c["w"], c["h"] = c["w"] * CHIP_K, c["h"] * CHIP_K
                c["x"] = ic["x"] + ic["w"] / 2 - c["w"] / 2
                c["y"] = (ic["y"] + ic["h"] / 2) - c["h"] / 2
            elif c["name"] == "Sparkle":
                scx, scy = c["x"] + c["w"] / 2, c["y"] + c["h"] / 2
                ncx = (ic["x"] + ic["w"] / 2) + (scx - cx) * CHIP_K
                ncy = (ic["y"] + ic["h"] / 2) + (scy - cy) * CHIP_K
                c["x"], c["y"] = ncx - c["w"] / 2, ncy - c["h"] / 2
        o["h"] -= d
    dh = max(deltas.values())
    for o in odds["children"]:
        o["y"] += deltas[id(o)] - dh
    odds["h"] -= dh
    for c in crate["children"]:
        if c["name"] == "BuyRow":
            c["y"] -= dh
    crate["h"] -= dh
    for c in crate["children"]:
        if c["name"] in ("Pattern", "Sparkles"):
            c["h"] -= dh
    return dh


def build(H=390.0, V=287.0, scroll=512.0):
    p = Prep()

    DH = [0.0]

    def place(t, nm):
        t["x"], t["y"] = POS[nm][0], POS[nm][1] - (0.0 if nm == "Card_ExclusiveCrate" else DH[0])
        return t

    # ---------- Caisse exclusive ----------
    crate = p.card("Card_ExclusiveCrate", "Crate")
    for c in crate["children"]:
        if c["name"] == "Odds":
            for o in c.get("children", []):
                if o["name"].startswith("Odd_6"):
                    o["name"] = "Odd_6"
    buy = [c for c in crate["children"] if c["name"] in ("BuyLabel1", "BuyButton1", "BuyLabel2", "OldPriceRow2", "BuyButton2", "BuyLabel3", "OldPriceRow3", "BuyButton3")]
    rest = [c for c in crate["children"] if c not in buy]
    rest.append(container("Crate_BuyRow", "BuyRow", buy))
    crate["children"] = rest
    DH[0] = compact_crate_chips(crate)
    place(crate, "Card_ExclusiveCrate")
    # ---------- Pack de départ ----------
    feat = place(p.card("Card_StarterPack", "Featured", title_to=None), "Card_StarterPack")

    def title_group(key):
        tid, (tx, ty), icons = TITLES[key]
        txt = copy.deepcopy(p.by_id[tid]["tree"]); txt["name"] = "SectionTitle"; txt["x"], txt["y"] = tx, ty - DH[0]
        out = [txt]
        for j, (iid, (ix, iy)) in enumerate(icons):
            c = copy.deepcopy(p.by_id[iid]["tree"]); c["name"] = "SectionIconL" if j == 0 else "SectionIconR"; c["x"], c["y"] = ix, iy - DH[0]
            out.append(c)
        return out

    def grid(gid, gname, cards, tpls=None, box=None):
        """Grid = Template(s) cachés + Preview_n (les cartes de la maquette)."""
        cards = [copy.deepcopy(c) for c in cards]
        if tpls is None:
            tpls = [hidden_copy(cards[0], "Template")]
        if box is None:
            xs = [k["x"] for k in cards]; ys = [k["y"] for k in cards]
            box = (min(xs), min(ys), max(k["x"] + k["w"] for k in cards) - min(xs), max(k["y"] + k["h"] for k in cards) - min(ys))
        for t in tpls:
            t["hidden"] = True; t["x"], t["y"] = box[0], box[1]
        for i, c in enumerate(cards):
            c["name"] = "Preview_%d" % (i + 1)
        return container(gid, gname, tpls + cards, box)

    # ---------- Gamepasses + VIP ----------
    vip = place(p.card("VipFeatured", "VipFeatured", title_to=None), "VipFeatured")
    passes = [place(p.card(nm), nm) for nm in ("Card_Pass_AUTOCOLLECT", "Card_Pass_QUICKLOCK", "Card_Pass_+4DISPLAYS")]
    gp = container("sec_gp", "GamepassesSection", title_group("Gamepasses") + [vip, grid("g_pass", "Grid", passes)])

    # ---------- Boosts : une carte qui évolue par ligne (Template = ×2, variantes cachées) ----------
    line_defs = [
        ("Template", ["Card_Boost_x2ServerLuck", "Card_Boost_x4ServerLuck", "Card_Boost_x8ServerLuck"], None),
        ("Template_Cash", ["Card_Cash_x2", "Card_Cash_x4", "Card_Cash_x8", "Card_Cash_MAX_x16"], "Cash"),
        ("Template_Speed", ["Card_Speed_x2", "Card_Speed_x4", "Card_Speed_x8", "Card_Speed_MAX_x16"], "Speed"),
        ("Template_OpenNow", ["Card_Boost_OpenInstantly"], None),
    ]
    previews, templates = [], []
    for tname, names, kind in line_defs:
        cards = [place(p.card(nm), nm) for nm in names]
        tpl = hidden_copy(cards[0], tname)
        if kind:
            variants = []
            for nm in names:
                mult = nm.rsplit("_x", 1)[1]
                stk = [k for k in p.by_name[nm]["children"] if k["name"] == "ImageStack"][0]
                variants.append({"id": "T" + stk["id"] + "v", "name": "%s_%s" % (kind, mult), "type": "FRAME", "x": stk["x"], "y": stk["y"],
                                 "w": stk["w"], "h": stk["h"], "hidden": bool(variants),
                                 "children": [dict(kk, name="Img_%d" % (m + 1)) for m, kk in enumerate(copy.deepcopy(stk["children"]))]})
            wrapper = {"id": "T" + cards[0]["id"] + "stk", "name": "ImageStack", "type": "FRAME", "x": 0, "y": 0, "w": cards[0]["w"], "h": cards[0]["h"], "children": variants}
            tpl["children"] = [k for k in tpl["children"] if k["name"] != "ImageStack"]
            idx = [i for i, k in enumerate(tpl["children"]) if k["name"] == "Rays"]
            tpl["children"].insert((idx[0] + 1) if idx else 0, wrapper)
            # MaxLabel : le texte MAX du dernier état, dans le bouton, caché (le code l'affiche au niveau maximal)
            mx = []
            def find_price(n):
                for k in n.get("children", []):
                    if k["name"] == "Price" and k["type"] == "TEXT":
                        mx.append(k)
                    find_price(k)
            find_price(cards[-1])
            for k in tpl["children"]:
                if k["name"] == "BuyButton":
                    for cc in k["children"]:
                        if cc["name"] == "Content" and mx:
                            m = copy.deepcopy(mx[0]); m["name"] = "MaxLabel"; m["hidden"] = True
                            P.walk(m, lambda n: reid(n, "T"))
                            cc["children"].append(m)
            for c, nm in zip(cards, names):
                stack_named(c, "%s_%s" % (kind, nm.rsplit("_x", 1)[1]))
        templates.append(tpl)
        previews.extend(cards)
    bs = container("sec_boost", "BoostsSection", title_group("Boosts") + [grid("g_boost", "Grid", previews, tpls=templates)])

    # ---------- Cash / Speed : packs ----------
    def packs(names):
        return [place(p.card(nm, None, title_to=None, effect_to="ItemName"), nm) for nm in names]
    cash = container("sec_cash", "CashSection", title_group("Buy Cash") + [
        grid("g_cash", "Grid", packs(["Card_Cash_Cash10", "Card_Cash_Cash30", "Card_Cash_Cash60"])),
        grid("g_cashL", "GridLarge", packs(["Card_Cash_Cash180", "Card_Cash_Cash300"])),
        grid("g_cashW", "GridWide", packs(["Card_Cash_Cash720"]))])
    speed = container("sec_speed", "SpeedSection", title_group("Buy Speed") + [
        grid("g_speed", "Grid", packs(["Card_Speed_Speed10", "Card_Speed_Speed30", "Card_Speed_Speed60"])),
        grid("g_speedL", "GridLarge", packs(["Card_Speed_Speed180", "Card_Speed_Speed480"]))])

    # ---------- Panneau de la liste (fond arrondi + motif) ----------
    lr = p.roots["1168:4550"]["tree"]

    def panel(prefix, only_top=None):
        pat = copy.deepcopy(p.by_name["Pattern (nos icônes, 5 %)"])
        pat["name"] = "Pattern"; pat["x"], pat["y"] = 0, 0
        if only_top is not None:
            pat["children"] = [c for c in pat.get("children", []) if c["y"] < only_top]
            pat["h"] = only_top + 60
        pn = {"id": prefix + "panel", "name": "Panel", "type": "FRAME", "x": 0, "y": 0, "w": LIST_W, "h": LIST_H - DH[0], "children": [pat]}
        for k in ("fills", "stroke", "radius", "fx"):
            if k in lr:
                pn[k] = copy.deepcopy(lr[k])
        if prefix:
            P.walk(pn, lambda n: reid(n, prefix))
        return pn

    content = node("c_content", "Content", 0, -(T0 + scroll), LIST_W, LIST_H - DH[0], [panel("")] + [crate, feat, gp, bs, cash, speed])
    lst = node("c_list", "List", VIEW_X - BAND[0], VIEW_Y - BAND[1], LIST_W, V, [content], cls="ScrollingFrame", scrollY=True, clip=True)

    # ---------- Bandeau (en-tête fixe) ----------
    hdr = copy.deepcopy(p.by_name["Header"])
    title = copy.deepcopy(p.by_name["Exclusive Shop!"]); title["name"] = "Title"
    icon = copy.deepcopy(p.by_name["UI_Icon_Shop"]); icon["name"] = "HeaderIcon"
    close = copy.deepcopy(p.by_name["CloseButton"])
    bx, by = 15.0, 11.0   # la liste de la maquette est à (15, 11) dans le bandeau
    for t, key in ((hdr, "Header"), (title, "Exclusive Shop!"), (icon, "UI_Icon_Shop"), (close, "CloseButton")):
        t["x"], t["y"] = HEADER[key][0] + bx, HEADER[key][1] + by
    top = panel("B", only_top=70)
    top["x"], top["y"] = bx, by
    band = node("c_band", "HeaderBand", 0, 0, BAND[2], BAND[3], [top, hdr, title, icon, close], clip=True)
    window = node("c_win", "Window", BAND[0], BAND[1], BAND[2], (VIEW_Y - BAND[1]) + V, [band, lst])
    rb = p.roots["1171:4549"]["tree"]
    root = node("c_root", "Root", 0, 0, 844.0, H, [window])
    root["fills"] = copy.deepcopy(rb["fills"])
    tree = node("c_tree", "UI_RobuxShop_v2", 0, 0, 844.0, H, [root])
    loosen_text(tree)
    first = next(iter(p.by_id.values()))
    meta = dict(first["meta"], name="UI_RobuxShop_v2", w=844.0, h=H, rootId="c_tree")
    imgs = dict(p.images)
    imgs["gainarrow" + "0" * 31] = {"first": "GainArrow", "count": 11, "id": "x", "name": "GainArrow", "w": 65.667, "h": 59.0}
    return {"meta": meta, "stats": first["stats"], "images": imgs, "tree": tree}, p.removed


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--h", type=float, default=390.0)
    ap.add_argument("--viewport", type=float, default=287.0)
    ap.add_argument("--scroll", type=float, default=0.0)
    a = ap.parse_args()
    d, removed = build(a.h, a.viewport, a.scroll)
    P.save(d, a.out)
    n = [0]
    P.walk(d["tree"], lambda x: n.__setitem__(0, n[0] + 1))
    print("écrit", a.out, n[0], "calques ; états grisés retirés :", len(removed))
    for r in sorted(set(removed)):
        print("  retiré :", r)
