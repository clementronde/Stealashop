# f2r_prep.py : prépare l'extrait Figma d'un écran de la repasse (14/12) avant la conversion.
# Retire ce qui n'est pas l'écran (décor de la maquette, HUD, barre Roblox), remplace les vecteurs que le convertisseur
# ne sait pas dessiner (étincelles -> STAR, flèche -> cadres), renomme au contrat. Aucun dessin validé n'est changé.
import json, copy, sys, math, os

def load(p):
    return json.load(open(p, encoding="utf-8"))

def save(d, p):
    json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))

def walk(n, f):
    f(n)
    for c in n.get("children", []):
        walk(c, f)

def keep_only(root, names):
    """root.children = seulement les enfants dont le nom est dans names ; fond du cadre retiré."""
    root["children"] = [c for c in root.get("children", []) if c["name"] in names]
    root.pop("fills", None)
    root.pop("clip", None)

def unlocked(src, dst, new_name="UI_NextPurchase"):
    d = load(src)
    keep_only(d["tree"], ["Banner"])
    d["tree"]["name"] = new_name
    # images encore citées
    used = set()
    walk(d["tree"], lambda n: [used.add(f["hash"]) for f in n.get("fills", []) if f.get("t") == "image"])
    d["images"] = {h: v for h, v in d["images"].items() if h in used}
    save(d, dst)
    return d

if __name__ == "__main__":
    what = sys.argv[1]
    if what == "unlocked":
        unlocked(sys.argv[2], sys.argv[3])

def upgrades(src, dst):
    d = load(src)
    keep_only(d["tree"], ["Root"])
    d["tree"]["name"] = "UI_Upgrades"
    notes = []
    def fix(n):
        # contrat : BestTag.BestLabel, ComingSoon.ComingSoonLabel (le calque Figma porte le texte affiché)
        if n["name"] == "BestTag":
            for c in n.get("children", []):
                if c["type"] == "TEXT":
                    notes.append("BestTag.%s -> BestLabel" % c["name"]); c["name"] = "BestLabel"
        if n["name"] == "ComingSoon":
            for c in n.get("children", []):
                if c["type"] == "TEXT":
                    notes.append("ComingSoon.%s -> ComingSoonLabel" % c["name"]); c["name"] = "ComingSoonLabel"
    walk(d["tree"], fix)
    used = set()
    walk(d["tree"], lambda n: [used.add(f["hash"]) for f in n.get("fills", []) if f.get("t") == "image"])
    d["images"] = {h: v for h, v in d["images"].items() if h in used}
    save(d, dst)
    return notes

if __name__ == "__main__" and sys.argv[1] == "upgrades":
    for n in upgrades(sys.argv[2], sys.argv[3]):
        print(n)

def _ctr_to_xy(cx, cy, w, h, rot):
    th = math.radians(rot)
    return cx - (w / 2) * math.cos(th) - (h / 2) * math.sin(th), cy + (w / 2) * math.sin(th) - (h / 2) * math.cos(th)

def _arrow_frames(n):
    """GainArrow (flèche jaune ×1 -> ×2) : JAMAIS redessinée en formes (règle de Clément du 14/12) ; c'est le PNG exporté de Figma
    (data/images/gainarrow.png, export x3 du vecteur, contour compris : 197 x 177 px = 65,7 x 59 px, centré sur la boîte du vecteur)."""
    w, h = 65.667, 59.0
    return {"id": n["id"], "name": "GainArrow", "type": "RECTANGLE", "x": n["x"] + (n["w"] - w) / 2, "y": n["y"] + (n["h"] - h) / 2, "w": w, "h": h,
            "hidden": bool(n.get("hidden")), "cls": "ImageLabel",
            "fills": [{"a": 1, "t": "image", "hash": "gainarrow" + "0" * 31, "scale": "FIT"}]}

def shop_arrow_png(path):
    """Remplace dans un JSON de boutique déjà préparé les cadres Shaft/Head de GainArrow par l'image exportée de Figma."""
    d = load(path)
    n = [0]
    def fix(x):
        ch = x.get("children", [])
        for j, k in enumerate(ch):
            if k["name"] == "GainArrow" and k["type"] == "FRAME":
                ch[j] = _arrow_frames(k); n[0] += 1
    walk(d["tree"], fix)
    d["images"]["gainarrow" + "0" * 31] = {"first": "GainArrow", "count": n[0], "id": "x", "name": "GainArrow", "w": 65.667, "h": 59.0}
    save(d, path)
    return n[0]

def shop(src, dst, bg="#0b0c14", cols_x=33.0, y0=74.0, pitch=202.0, W=780, H=1676):
    """Les 8 cartes Boost de la boutique v8.6 -> UI_RobuxShop_v2 > BoostsSection > Grid > Template + Preview_1..8 (noms du contrat)."""
    raw = load(src)
    images = {}
    previews = []
    for i, (cid, c) in enumerate(raw.items()):
        images.update(c["images"])
        t = c["tree"]
        kind, _, mult = t["name"].replace("Card_", "").replace("MAX_", "").rpartition("_x")
        stack = "%s_%s" % (kind, mult)
        t["name"] = "Preview_%d" % (i + 1)
        t["x"], t["y"] = cols_x, y0 + pitch * i
        def fix(n):
            ch = n.get("children", [])
            for j, k in enumerate(ch):
                if k["name"] == "Sparkle" and k["type"] == "VECTOR":
                    k["type"] = "STAR"; k.pop("vector", None)
                elif k["name"] == "GainArrow" and k["type"] == "VECTOR":
                    ch[j] = _arrow_frames(k)
                elif k["name"] == "Price" and k["type"] == "FRAME" and len(k.get("children", [])) == 1 and k["children"][0]["type"] == "TEXT":
                    tx = k["children"][0]
                    tx["name"] = "Price"; tx["x"] += k["x"]; tx["y"] += k["y"]
                    ch[j] = tx
                elif k["name"] == "ImageStack":
                    k["children"] = [{"id": k["id"] + "c", "name": stack, "type": "FRAME", "x": 0, "y": 0, "w": k["w"], "h": k["h"],
                                      "children": [dict(kk, name="Img_%d" % (m + 1)) for m, kk in enumerate(k["children"])]}]
        walk(t, fix)
        previews.append(t)
    tpl = json.loads(json.dumps(previews[0]))
    tpl["name"] = "Template"; tpl["hidden"] = True
    def reid(n):
        n["id"] = "T" + n["id"]
    walk(tpl, reid)
    grid = {"id": "g1", "name": "Grid", "type": "FRAME", "x": 0, "y": 0, "w": W, "h": H, "children": [tpl] + previews}
    sec = {"id": "g2", "name": "BoostsSection", "type": "FRAME", "x": 0, "y": 0, "w": W, "h": H, "children": [grid]}
    root = {"id": "g3", "name": "UI_RobuxShop_v2", "type": "FRAME", "x": 0, "y": 0, "w": W, "h": H,
            "fills": [{"a": 1, "t": "solid", "c": bg}], "children": [sec]}
    first = next(iter(raw.values()))
    save({"meta": dict(first["meta"], name="UI_RobuxShop_v2", w=W, h=H, rootId="g3"), "stats": first["stats"], "images": images, "tree": root}, dst)

if __name__ == "__main__" and sys.argv[1] == "shop":
    shop(sys.argv[2], sys.argv[3])


def odds(src, dst, screen_name="UI_ChanceDetails"):
    """Odds v6.2 (UI-025) -> UI_ChanceDetails : Root > BoxTabs / Rarities / Items avec Template caché + Preview_n, noms du contrat
    (BoxName, RarityName, Now, After, ItemName, Close). Les chevrons (vecteurs) deviennent les PNG exportés de Figma."""
    raw = load(src)
    tree = raw["tree"]
    raw["images"].update({"chevprev" + "0" * 32: {"first": "Chevron", "count": 1, "id": "x", "name": "Chevron", "w": 22, "h": 22},
                          "chevnext" + "0" * 32: {"first": "Chevron", "count": 1, "id": "x", "name": "Chevron", "w": 22, "h": 22}})
    tree["children"] = [c for c in tree["children"] if not c["name"].startswith("Barre Roblox")]
    tree.pop("fills", None); tree.pop("clip", None)
    root = next(c for c in tree["children"] if c["name"] == "Root")
    def reid(n):
        n["id"] = "T" + n["id"]
    def listify(cont, fix_row, row_cls=None):
        rows = [c for c in cont["children"] if c["name"].startswith("Template_")]
        for k, r in enumerate(rows):
            fix_row(r)
            r["name"] = "Preview_%d" % (k + 1)
            if row_cls: r["cls"] = row_cls
        tpl = json.loads(json.dumps(rows[0])); tpl["name"] = "Template"; tpl["hidden"] = True
        walk(tpl, reid)
        if row_cls: tpl["cls"] = row_cls
        first = cont["children"].index(rows[0])
        cont["children"].insert(first, tpl)
    def tab_row(r):
        for c in r["children"]:
            if c["name"] == "Label": c["name"] = "BoxName"
    def flat_rarity(r):
        out = []
        for c in r["children"]:
            if c["name"] == "RarityName" and c["type"] == "FRAME":
                for g in c["children"]:
                    g["x"] += c["x"]; g["y"] += c["y"]
                    out.append(g)
            else:
                out.append(c)
        r["children"] = out
    for c in root["children"]:
        if c["name"] == "BoxTabs":
            listify(c, tab_row, "TextButton")
        elif c["name"] == "Rarities":
            listify(c, flat_rarity)
        elif c["name"] == "Items":
            listify(c, lambda r: None)
        elif c["name"] == "Close":
            c["cls"] = "TextButton"
        elif c["name"] == "ZoneBar":
            for b in c["children"]:
                for ch in b.get("children", []):
                    if ch["name"] == "Chevron":
                        key = "chevprev" if b["name"] == "PrevButton" else "chevnext"
                        ch["children"] = []
                        ch["fills"] = [{"a": 1, "t": "image", "hash": key + "0" * 32, "scale": "FIT"}]
        if c["name"] in ("Rarities", "Items"):
            hs = [k for k in c["children"] if k["name"] == "Heading"]
            for k, h in enumerate(hs[1:], start=1):
                h["name"] = ("ColNow", "ColAfter")[min(k - 1, 1)]
    tree["name"] = screen_name
    raw["meta"]["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "odds":
    odds(sys.argv[2], sys.argv[3])


def alert(src, dst, screen_name="UI_TheftAlert"):
    """Alerte de vol v3/v4 (UI-021) -> UI_TheftAlert : Veil + Banner (ThiefName, Title, HintText, ItemChip, ItemIcon, ItemRate, Arrow).
    Décor de la maquette (sol, immeubles) retiré ; la flèche (vecteur) devient le PNG exporté de Figma."""
    raw = load(src)
    tree = raw["tree"]
    keep = ("Veil", "Banner")
    tree["children"] = [c for c in tree["children"] if c["name"] in keep]
    tree.pop("fills", None); tree.pop("clip", None)
    raw["images"]["thfarrow" + "0" * 32] = {"first": "Arrow", "count": 1, "id": "x", "name": "Arrow", "w": 22, "h": 23}
    def fix(n):
        if n["name"] == "Arrow" and n["type"] == "VECTOR":
            n["type"] = "RECTANGLE"; n.pop("vector", None)
            n["fills"] = [{"a": 1, "t": "image", "hash": "thfarrow" + "0" * 32, "scale": "FIT"}]
            n["cls"] = "ImageLabel"
    walk(tree, fix)
    tree["name"] = screen_name
    raw["meta"]["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "alert":
    alert(sys.argv[2], sys.argv[3])


def _scale(n, k):
    """Met à l'échelle k un sous-arbre (positions, tailles, rayons, contours, ombres, taille de texte)."""
    for key in ("x", "y", "w", "h", "radius"):
        if isinstance(n.get(key), (int, float)):
            n[key] = round(n[key] * k, 3)
    if n.get("stroke"):
        n["stroke"]["w"] = round(n["stroke"]["w"] * k, 3)
    for f in n.get("fx", []) or []:
        for key in ("ox", "oy", "blur", "spread"):
            if key in f:
                f[key] = round(f[key] * k, 3)
    if n.get("text"):
        for s in n["text"]["segs"]:
            s["size"] = round(s["size"] * k, 3)
    for c in n.get("children", []) or []:
        _scale(c, k)

def _find(n, name):
    if n["name"] == name:
        return n
    for c in n.get("children", []) or []:
        r = _find(c, name)
        if r:
            return r

def rim_recipe(btn):
    """Liseré blanc intérieur d'un bouton = la construction des boutons validés (onglets, « 19 » de la boutique) : un cadre « Rim » de la taille
    de la face, mêmes coins, sans fond, avec le contour INTÉRIEUR blanc 0,55 -> 0 (arrêts 0 / 0,55 / 0,9), épaisseur 3,5 % de la hauteur du bouton,
    posé au-dessus de la face, du quadrillage et des rayons. Le contour noir extérieur du rebord fait 6,5 % de la hauteur.
    Les boutons de la fenêtre Free Gift, de Feedback n'avaient qu'un contour sur la face (dégradé vert -> blanc de 8 %)."""
    H = btn["h"]
    kids = btn["children"]
    r1, r2 = _find(btn, "Rectangle 1"), _find(btn, "Rectangle 2")
    if not (r1 and r2) or any(c["name"] == "Rim" for c in kids):
        return False
    r1["stroke"]["w"] = round(0.065 * H, 3)
    rim = {"id": r2["id"] + "r", "name": "Rim", "type": "FRAME", "x": r2["x"], "y": r2["y"], "w": r2["w"], "h": r2["h"],
           "radius": r2.get("radius", 0),
           "stroke": {"paints": [{"a": 1, "t": "linear",
                                  "stops": [{"p": 0, "c": "#ffffff", "a": 0.55}, {"p": 0.55, "c": "#ffffff", "a": 0.55}, {"p": 0.9, "c": "#ffffff", "a": 0}],
                                  "from": [0.5, 0], "to": [0.5, 1], "ctr": [0.5, 0.5], "ex": [0.5, 1], "ey": [0, 0.5]}],
                      "w": round(0.035 * H, 3), "align": "INSIDE"}}
    r2["stroke"] = None
    grp = next((c for c in kids if c["name"] == "Group 1"), None)
    kids.insert(kids.index(grp) + 1 if grp else kids.index(r2) + 1, rim)
    return True

def rim_all(path, names=("LikeButton", "FavoriteButton", "JoinButton", "ClaimButton", "SendButton", "BugButton", "IdeaButton")):
    d = load(path)
    n = [0]
    def fix(x):
        if x["name"] in names and rim_recipe(x):
            n[0] += 1
    walk(d["tree"], fix)
    save(d, path)
    return n[0]



def feedback(src, src_sent, dst, screen_name="UI_Feedback"):
    """Boîte aux lettres (UI-020, Figma 760:4647 écrire / 760:4697 envoyé) -> UI_Feedback.
    - décor de la maquette (fond, barre Roblox) retiré ; Window seule, noms du contrat ;
    - MessageBox devient un TextBox (texte d'exemple remplacé par l'invite « Write your message here… » de l'état « envoyé ») ;
    - CharCount « 0/300 », Status « READY. » (le code écrit les vrais) ;
    - SendButton : recette des verts validés (rebord #5b920e, contour #0d0d14 6,5 %, face 87,6 %, coins 6 %), comme CLAIM ;
    - en-tête cloné de l'admin (v2) : croix et titre repris tels quels de Figma."""
    raw = load(src)
    sent = load(src_sent)
    root = raw["tree"]
    keep_only(root, ("Window",))
    win = _find(root, "Window")
    # --- MessageBox -> TextBox
    mb = _find(win, "MessageBox")
    mt = _find(mb, "MessageText")
    mt_sent = _find(_find(sent["tree"], "MessageBox"), "MessageText")
    mt["text"]["chars"] = mt_sent["text"]["chars"]
    mt["text"]["segs"][0]["s"] = mt_sent["text"]["chars"]
    mt["h"] = mb["h"] - 16; mt["y"] = 8   # champ de 68 px : marges égales haut et bas, le texte tapé a 3 lignes
    mb["cls"] = "TextBox"
    mb["placeholder_c"] = _find(sent["tree"], "MessageText")["text"]["segs"][0]["fills"][0]["c"]   # gris de l'invite dans la maquette « envoyé » (#6b7186)
    # --- compteur et statut
    cc = _find(win, "CharCount"); cc_s = _find(_find(sent["tree"], "Window"), "CharCount")
    cc["text"] = cc_s["text"]; cc["x"], cc["w"] = cc_s["x"], cc_s["w"]
    cc["text"]["ha"] = "RIGHT"
    st = _find(win, "Status"); st_s = _find(_find(sent["tree"], "Window"), "Status")
    st["w"] = st_s["w"]  # la réponse du serveur est longue (« THANKS! YOUR MESSAGE WAS SENT TO THE TEAM. ») : même largeur que la maquette « envoyé »
    # --- SendButton : recette des verts validés
    sb = _find(win, "SendButton")
    H = sb["h"]
    lip, face, ovl, grp, lab = (_find(sb, n) for n in ("Rectangle 1", "Rectangle 2", "Rectangle 3", "Group 1", "Label"))
    tpl = _find(load("data/gift_page_v19.json")["tree"], "ClaimButton")
    t_lip, t_face = _find(tpl, "Rectangle 1"), _find(tpl, "Rectangle 2")
    sb["radius"] = round(0.06 * H, 3)
    lip["fills"] = copy.deepcopy(t_lip["fills"]); lip["stroke"] = copy.deepcopy(t_lip["stroke"])
    lip["stroke"]["w"] = round(0.065 * H, 3); lip["radius"] = round(0.06 * H * 0.85, 3)
    fh = round(0.876 * H, 3)
    face["h"] = fh; ovl["h"] = fh
    face["fills"] = copy.deepcopy(t_face["fills"]); face["stroke"] = None
    face["radius"] = round(0.05 * H, 3); ovl["radius"] = face["radius"]
    grp.pop("hidden", None)   # v2 (14/12) : le soleil du bouton SEND reste visible, dans le cadre du bouton
    rim_recipe(sb)   # liseré blanc intérieur : cadre « Rim » des boutons validés
    lab["stroke"] = {"paints": [{"a": 1, "t": "solid", "c": "#0d0d14"}], "w": round(0.052 * H, 3), "align": "OUTSIDE", "join": "ROUND"}
    lab["fx"] = [{"t": "drop", "c": "#000000", "a": 1, "ox": 0, "oy": round(0.0425 * H, 3), "blur": 0, "spread": 0}]
    lab["x"] = round((sb["w"] - lab["w"]) / 2, 3); lab["y"] = round((fh - lab["h"]) / 2, 3)
    # SendButton grisé quand rien n'est écrit : « Dim » de l'état « envoyé » (calque caché par défaut)
    dim = _find(_find(sent["tree"], "SendButton"), "Dim")
    if dim:
        dim = copy.deepcopy(dim); dim["hidden"] = True; sb["children"].append(dim)
    # --- v2 (14/12) : en-tête et croix clonés de l'admin dans Figma (croix de 44 px dans une bande de 48, titre en Luckiest Guy 24) : rien à recalculer ici.
    #     BUG (rouge, enfoncé Moyen) et IDEA (bleu, relief + liseré blanc) sont déjà colorés dans Figma, textes de 14 px centrés dans la face.
    rim_recipe(_find(win, "BugButton")); rim_recipe(_find(win, "IdeaButton"))
    # --- Dim du bouton IDEA : visible (non sélectionné), garde son nom
    raw["meta"]["name"] = screen_name
    root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "feedback":
    feedback(sys.argv[2], sys.argv[3], sys.argv[4])


# ---------------------------------------------------------------------------------------------------------------------
# Panneau Admin v7 (14/12) : coque (Root, Header, Tabs, StatusLabel) + une section dans Body.
# La structure du DEV est Root > Header / Tabs / Body > <X>Section / StatusLabel ; les noms du contrat sont cherchés à toute profondeur.
_NID = [0]

def _frame(name, x, y, w, h, kids=None, **kw):
    _NID[0] += 1
    d = {"id": "A:%d" % _NID[0], "name": name, "type": "FRAME", "x": x, "y": y, "w": w, "h": h, "children": kids or []}
    d.update(kw)
    return d

def _ring(w, h, radius, hidden):
    """Anneau doré « Selected » (contour de 3,08 px des briques, à l'intérieur), caché quand l'élément n'est pas choisi."""
    r = _frame("Selected", 0, 0, w, h, radius=radius, hidden=hidden)
    r["stroke"] = {"paints": [{"a": 1, "t": "solid", "c": "#ffd91c"}], "w": 3.08, "align": "INSIDE"}
    return r

def _admin_shell(raw):
    """Garde la fenêtre, la renomme Root, range l'en-tête et le rail aux noms du DEV ; renvoie (root, window, body)."""
    root = raw["tree"]
    keep_only(root, ("Window",))
    win = _find(root, "Window")
    win["name"] = "Root"
    hd = _find(win, "Header")
    av = _find(hd, "Avatar")
    if av:
        av["name"] = "TargetAvatar"; av["cls"] = "ImageLabel"; av["children"] = []   # la tête du joueur ciblé est posée par le code
    tabs = _find(win, "Tabs")
    tabs["cls"] = "ScrollingFrame"
    for t in tabs["children"]:
        if t["name"].startswith("Tab_"):
            t["name"] = t["name"][4:].capitalize() + "Tab"
            t["cls"] = "TextButton"
            for g in t["children"]:
                if g["name"] == "Group 1" and not g.get("hidden"):
                    pass
    body = _find(win, "Body")
    body["cls"] = "ScrollingFrame"
    return root, win, body

def _kind_rows(body, kids_names):
    kinds = [c for c in body["children"] if c["name"] in kids_names]
    return kinds

def admin_give(src, dst, screen_name="UI_Admin"):
    """GIVE objets (Figma 1076:4646) : GiveSection = KindRow (8 puces) + SearchRow (SearchBox, MutationButton) + GiveRow (GiveButton) + ChoiceList."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    ch = body["children"]
    by = {c["name"]: c for c in ch}
    kind_names = [n for n in by if n.endswith("KindButton")]
    # KindRow : les puces, plus un anneau Selected (visible sur la puce choisie)
    first = by[kind_names[0]]
    for i, n in enumerate(kind_names):
        k = by[n]
        k["children"].append(_ring(k["w"], k["h"], 2.6, i != 0))
    kind_row = _frame("KindRow", 0, 0, body["w"], first["h"], [by[n] for n in kind_names])
    # SearchRow : SearchBox (TextBox) + MutationButton
    sb = by["SearchBox"]; sb["cls"] = "TextBox"
    y0 = sb["y"]
    sr = _frame("SearchRow", 0, y0, by["MutationButton"]["x"] + by["MutationButton"]["w"], sb["h"], [sb, by["MutationButton"]])
    for c in sr["children"]:
        c["y"] -= y0
    gb = by["GiveButton"]
    gr = _frame("GiveRow", gb["x"], gb["y"], gb["w"], gb["h"], [gb])
    gb["x"] = 0; gb["y"] = 0
    # ChoiceList : 1er gabarit = Template caché (carte non choisie) + Selected ; les cartes dessinées = aperçus
    cl = by["ChoiceList"]
    cl["cls"] = "ScrollingFrame"; cl["scrollY"] = True; cl["clip"] = True
    # grille que le code remplit (Template cloné) : cartes de 92 x 72, 6 colonnes, 2 rangées entières dans la fenêtre de 150 px
    cl["grid"] = {"cw": round(91.667 / cl["w"], 5), "ch": round(72 / cl["h"], 5), "px": round(6 / cl["w"], 5), "py": round(6 / cl["h"], 5), "cols": 6}
    prev = []
    tpl = None
    for i, c in enumerate(cl["children"]):
        c2 = copy.deepcopy(c)
        c["name"] = "Preview_%d" % (i + 1)
        prev.append(c)
        if i == 1:
            tpl = c2
    if tpl:
        tpl["name"] = "Template"; tpl["cls"] = "TextButton"; tpl["hidden"] = True
        for g in tpl["children"]:
            if g["name"].startswith("Icon_"):
                g["name"] = "ItemIcon"   # image posée par le code pour chaque objet du catalogue (L-857)
            elif g["name"] == "EntryName":
                g["name"] = "ItemName"
        tpl["children"].append(_ring(tpl["w"], tpl["h"], 7, True))
        cl["children"] = [tpl] + prev
    section = _frame("GiveSection", 0, 0, body["w"], body["h"], [kind_row, sr, gr, cl])
    body["children"] = [section]
    raw["meta"]["name"] = screen_name
    root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_give":
    admin_give(sys.argv[2], sys.argv[3])


if __name__ == "__main__" and sys.argv[1] == "shop_arrow_png":
    print(shop_arrow_png(sys.argv[2]), "flèches remplacées")


STAMP_DY = 0.11

def stamps_centered(path):
    """Tampons (DoneStamp) : le texte occupe toute la largeur du rectangle, centré horizontalement ET verticalement (TextYAlignment = Center),
    au lieu de rester collé en haut de sa boîte (retour de Clément du 14/12 : « DONE pas centré dans le rectangle vert »)."""
    d = load(path)
    n = [0]
    def fix(x):
        if x["name"] == "DoneStamp":
            rect = next((c for c in x.get("children", []) if c["name"] == "Rectangle"), None)
            for c in x.get("children", []):
                if c["type"] == "TEXT" and rect:
                    c["x"], c["w"] = 0, rect["w"]
                    c["y"] = (rect["h"] - c["h"]) / 2 + STAMP_DY * rect["h"]  # Luckiest Guy : les capitales sont plus hautes que le centre de la ligne (mesuré)
                    c["text"]["ha"] = "CENTER"; c["text"]["va"] = "CENTER"
                    n[0] += 1
    walk(d["tree"], fix)
    save(d, path)
    return n[0]

if __name__ == "__main__" and sys.argv[1] == "stamps_centered":
    for p in sys.argv[2:]:
        print(p, stamps_centered(p))

if __name__ == "__main__" and sys.argv[1] == "rim":
    for p in sys.argv[2:]:
        print(p, rim_all(p))


CODE_ICON_NAMES = ("RowIcon", "Icon_lean_wiggle", "Icon_lean", "IconImage", "ItemIcon", "TargetAvatar")

def strip_code_images(path):
    """Images posées par le code (icône de l'objet : ItemIcon, Icon_<objet>, Icon_lean…, IconImage de la bannière) et images de calques cachés :
    le fond d'image de Figma n'est qu'un aperçu. Le calque reste un ImageLabel sans image, que le code remplit ; rien à publier."""
    d = load(path)
    n = [0]
    def fix(x, in_list=False):
        code = (x["name"] in CODE_ICON_NAMES or x["name"].startswith("Icon_") or (in_list and x["name"] == "Icon")) and x["name"] not in ("Icon_zone", "Icon_shop", "Icon_cash", "Icon_speed")  # Icon du Template de ChoiceList ; l'icône de zone est fixe (publiée)
        if (code or x["name"] in ("GroupIcon", "Studs")) and any(f.get("t") == "image" for f in x.get("fills") or []) and x["name"] != "Quilt" and x.get("hidden", code):
            x["fills"] = [f for f in x["fills"] if f.get("t") != "image"]
            x["cls"] = "ImageLabel"
            n[0] += 1
    def rec(x, in_list=False):
        fix(x, in_list)
        for c in x.get("children", []) or []:
            rec(c, in_list or x["name"] in ("ChoiceList", "WeeklyList"))
    rec(d["tree"])
    save(d, path)
    return n[0]

if __name__ == "__main__" and sys.argv[1] == "strip_code_images":
    for p in sys.argv[2:]:
        print(p, strip_code_images(p))


def alert_b(src, dst, screen_name="UI_TheftAlert"):
    """Alerte de vol v5 piste B (UI-021, Figma 1143:4549) -> UI_TheftAlert : petite fenêtre Rewards (en-tête rose en relief), deux cartes du Daily,
    la flèche et l'objet. Noms du contrat : Banner, ThiefName, Arrow, ItemChip, ItemIcon, ItemRate, Hint (+ HintLabel).
    La flèche (vecteur) est le PNG exporté de Figma (jamais redessinée) ; l'icône de l'objet est posée par le code."""
    raw = load(src)
    ban = raw["tree"]
    raw["images"]["thfarrow" + "0" * 32] = {"first": "Arrow", "count": 1, "id": "x", "name": "Arrow", "w": 30, "h": 31}
    def fix(n):
        ch = n.get("children", []) or []
        for j, k in enumerate(ch):
            if k["name"] == "Arrow" and k["type"] == "VECTOR":
                k["type"] = "RECTANGLE"; k.pop("vector", None)
                k["fills"] = [{"a": 1, "t": "image", "hash": "thfarrow" + "0" * 32, "scale": "FIT"}]
                k["cls"] = "ImageLabel"
                # le PNG exporté de Figma contient déjà l'inclinaison (-35°) : on ne la rejoue pas ; il fait 98 x 110 px (x3), soit 32,67 x 36,67,
                # posé là où le dessin sombre de la flèche est mesuré dans la capture Figma (carte 56 x 56 : x 6, y 13,5)
                k.pop("rot", None); k.pop("stroke", None); k.pop("fx", None)   # contour et ombre du vecteur sont dans le PNG
                k["x"], k["y"], k["w"], k["h"] = 30.0, 54.5, 32.667, 36.667
            elif k["name"] == "Hint" and k["type"] == "TEXT":
                lab = copy.deepcopy(k)
                lab["name"] = "HintLabel"; lab["x"] = 0; lab["y"] = 0
                ch[j] = {"id": k["id"] + "f", "name": "Hint", "type": "FRAME", "x": k["x"], "y": k["y"], "w": k["w"], "h": k["h"], "keep": True, "children": [lab]}
    walk(ban, fix)
    root = {"id": "alertB", "name": screen_name, "type": "FRAME", "x": 0, "y": 0, "w": 844, "h": 390, "children": [ban]}
    ban["x"], ban["y"] = 202, 44
    raw["tree"] = root
    raw["meta"].update(name=screen_name, w=844, h=390, rootId="alertB")
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "alert_b":
    alert_b(sys.argv[2], sys.argv[3])


def _list_grid(lst, cell_w, cell_h, pad, cols):
    lst["cls"] = "ScrollingFrame"; lst["scrollY"] = True; lst["clip"] = True
    lst["grid"] = {"cw": round(cell_w / lst["w"], 5), "ch": round(cell_h / lst["h"], 5), "px": round(pad / lst["w"], 5), "py": round(pad / lst["h"], 5), "cols": cols}

def admin_titles(src, dst, screen_name="UI_Admin"):
    """TITLES (Figma 1078:4597) : TitlesSection = TitleRow (TitleOwnerButton, TitleOgButton, TitleTesterButton, TitleVipButton, chacun avec son anneau Selected)
    + TitleActionRow (GiveTitleButton, RemoveTitleButton) + WeeklyList (ScrollingFrame, grille de 3 colonnes, un Template caché : Icon, EntryName,
    Avatar, HolderLabel, ValueLabel, AwardButton). Les cartes dessinées deviennent des Preview_n (Figma seulement)."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    by = {}
    titles = []
    for c in body["children"]:
        by.setdefault(c["name"], []).append(c)
    owners = [c for c in body["children"] if c["name"].startswith("Title") and c["name"].endswith("Button") and c["name"] not in ("GiveTitleButton", "RemoveTitleButton")]
    for i, b in enumerate(owners):
        # un seul gabarit de bouton : contour noir de 2,4 px ; le doré choisi devient l'anneau Selected (visible sur OG, choisi dans la maquette)
        b["stroke"] = {"paints": [{"a": 1, "t": "solid", "c": "#1b1b24"}], "w": 2.4, "align": "INSIDE"}
        b["children"].append(_ring(b["w"], b["h"], 7, b["name"] != "TitleOgButton"))
    row1 = _frame("TitleRow", 0, owners[0]["y"], body["w"], owners[0]["h"], owners)
    for b in owners:
        b["y"] -= row1["y"]
    give, rem = by["GiveTitleButton"][0], by["RemoveTitleButton"][0]
    y2 = give["y"]
    row2 = _frame("TitleActionRow", 0, y2, rem["x"] + rem["w"], give["h"], [give, rem])
    give["y"] = 0; rem["y"] = 0
    st1, st2 = by["SectionTitle"][0], by["SectionTitle"][1]
    cards = [c for c in body["children"] if c["name"].startswith("Weekly") and c["name"].endswith("Card")]
    wl_y = cards[0]["y"]
    wl = _frame("WeeklyList", 0, wl_y, body["w"], body["h"] - wl_y, [])
    _list_grid(wl, cards[0]["w"], cards[0]["h"], 5, 3)
    tpl = copy.deepcopy(cards[0])
    tpl["name"] = "Template"; tpl["hidden"] = True; tpl["x"] = 0; tpl["y"] = 0
    for g in tpl["children"]:
        if g["name"].startswith("Icon_"):
            g["name"] = "Icon"
        if g["name"] == "Avatar":
            g["cls"] = "ImageLabel"
    for i, c in enumerate(cards):
        c["name"] = "Preview_%d" % (i + 1); c["y"] -= wl_y   # aperçu de Figma : garde sa place (la grille du code place les vraies cartes)
    wl["children"] = [tpl] + cards
    st2["y"] -= 0
    sec = _frame("TitlesSection", 0, 0, body["w"], body["h"], [st1, row1, row2, st2, wl])
    body["children"] = [sec]
    raw["meta"]["name"] = screen_name
    root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_titles":
    admin_titles(sys.argv[2], sys.argv[3])


def admin_merge(base, tab_json, section_name, dst, visible=False):
    """Ajoute la section d'un onglet (Body > <section_name>) au panneau fusionné ; cachée tant que son onglet n'est pas choisi (le code l'allume)."""
    b = load(base); t = load(tab_json)
    bbody = _find(b["tree"], "Body")
    sec = _find(_find(t["tree"], "Body"), section_name)
    bbody["children"] = [c for c in bbody["children"] if c["name"] != section_name]
    sec = copy.deepcopy(sec)
    def nofill(x):   # aperçus de Figma seulement : l'icône « boutique » de SAFE ZONE n'est pas dans le Template
        if x["name"] == "Icon_shop":
            x["fills"] = [f for f in x.get("fills") or [] if f.get("t") != "image"]
        for c in x.get("children", []) or []:
            nofill(c)
    nofill(sec)
    sec["hidden"] = not visible
    bbody["children"].append(sec)
    for h, v in t["images"].items():
        b["images"].setdefault(h, v)
    save(b, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_merge":
    admin_merge(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5])


def admin_teleport(src, dst, screen_name="UI_Admin"):
    """TELEPORT (Figma 1077:5376) : TeleportSection = SectionTitle + ZoneList (ScrollingFrame, grille de 4 colonnes de cartes de 140,5 x 58, un seul
    Template caché : Icon, EntryName, anneau Selected). Les 7 cartes dessinées (SAFE ZONE, ZONE 1 à 6) deviennent des Preview_n (Figma seulement)."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    st = next(c for c in body["children"] if c["name"] == "SectionTitle")
    zl = next(c for c in body["children"] if c["name"] == "ZoneList")
    cards = zl["children"]
    _list_grid(zl, cards[0]["w"], cards[0]["h"], 6, 4)
    tpl = copy.deepcopy(cards[1])   # une zone ordinaire (ZONE 1) sert de gabarit
    tpl["name"] = "Template"; tpl["cls"] = "TextButton"; tpl["hidden"] = True; tpl["x"] = 0; tpl["y"] = 0
    for g in tpl["children"]:
        if g["name"].startswith("Icon_"):
            g["name"] = "Icon"
    tpl["children"].append(_ring(tpl["w"], tpl["h"], 7, True))
    for i, c in enumerate(cards):
        c["name"] = "Preview_%d" % (i + 1)
    zl["children"] = [tpl] + cards
    sec = _frame("TeleportSection", 0, 0, body["w"], body["h"], [st, zl])
    body["children"] = [sec]
    raw["meta"]["name"] = screen_name
    root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_teleport":
    admin_teleport(sys.argv[2], sys.argv[3])


def admin_polls(src, dst, screen_name="UI_Admin"):
    """POLLS (Figma 1077:6117) : PollsSection = SectionTitle + PollQuestionBox (TextBox) + AnswerBox1Row..4Row (Letter + AnswerBoxN, TextBox)
    + PollDurationList (Frame en grille de 3 colonnes, un seul Template caché : bouton de durée + Selected) + LaunchPollButton.
    Absents de la maquette v7 (présents dans le DEV) : PollResultList, EndPollButton, PollStatus."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    ch = body["children"]
    st = next(c for c in ch if c["name"] == "SectionTitle")
    q = next(c for c in ch if c["name"] == "PollQuestionBox")
    q["cls"] = "TextBox"
    rows = []
    for k in range(1, 5):
        b = next(c for c in ch if c["name"] == "AnswerBox%d" % k)
        letter = next(c for c in b["children"] if c["name"] == "Letter")
        txt = [c for c in b["children"] if c["type"] == "TEXT"]
        tb = copy.deepcopy(b)
        tb["x"] = 0; tb["y"] = 0; tb["cls"] = "TextBox"; tb["children"] = txt
        letter["name"] = "Letter"
        rows.append(_frame("AnswerBox%dRow" % k, b["x"], b["y"], b["w"], b["h"], [tb, letter]))
        tb["name"] = "AnswerBox%d" % k
    durs = [c for c in ch if c["name"] == "DurationButton"]
    dl = _frame("PollDurationList", 0, durs[0]["y"], durs[-1]["x"] + durs[-1]["w"], durs[0]["h"], [])
    dl["grid"] = {"cw": round(92 / dl["w"], 5), "ch": 1.0, "px": round(8 / dl["w"], 5), "py": 0.0, "cols": 3}
    tpl = copy.deepcopy(durs[0])
    tpl["name"] = "Template"; tpl["cls"] = "TextButton"; tpl["hidden"] = True; tpl["x"] = 0; tpl["y"] = 0
    tpl["children"] = [c for c in tpl["children"] if c["name"] != "Dim"]
    tpl["children"].append(_ring(tpl["w"], tpl["h"], 7, True))
    for i, d in enumerate(durs):
        d["name"] = "Preview_%d" % (i + 1); d["y"] = 0
    dl["children"] = [tpl] + durs
    lp = next(c for c in ch if c["name"] == "LaunchPollButton")
    lp["cls"] = "TextButton"
    sec = _frame("PollsSection", 0, 0, body["w"], body["h"], [st, q] + rows + [dl, lp])
    body["children"] = [sec]
    raw["meta"]["name"] = screen_name
    root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_polls":
    admin_polls(sys.argv[2], sys.argv[3])


def admin_stats(src, dst, screen_name="UI_Admin"):
    """STATS (Figma 1078:5446) -> deux sections du contrat : StatsSection (SectionTitle, CashRow, SpeedRow : CashBox / GiveCashButton,
    SpeedBox / GiveSpeedButton, noms du contrat et du DEV ; Figma les appelle CashGiveButton / SpeedGiveButton) et BaseSection
    (SectionTitle, TreadmillRow, ShopLevelRow, RayonsRow : MinusButton, LevelLabel, PlusButton, EntryName, RangeHint).
    Icon_cash et Icon_speed sont des icones fixes (publiees)."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    ch = body["children"]
    titles = [c for c in ch if c["name"] == "SectionTitle"]
    cash = next(c for c in ch if c["name"] == "CASHRow"); cash["name"] = "CashRow"
    speed = next(c for c in ch if c["name"] == "SPEEDRow"); speed["name"] = "SpeedRow"
    for row, give, new in ((cash, "CashGiveButton", "GiveCashButton"), (speed, "SpeedGiveButton", "GiveSpeedButton")):
        for c in row["children"]:
            if c["name"] == give: c["name"] = new
            if c["name"].endswith("Box"): c["cls"] = "TextBox"
    stats = _frame("StatsSection", 0, 0, body["w"], 134, [titles[0], cash, speed])
    y0 = titles[1]["y"]
    kids = [titles[1]]
    for g, n in (("TreadmillGroup", "TreadmillRow"), ("ShopLevelGroup", "ShopLevelRow"), ("RayonsGroup", "RayonsRow")):
        r = next(c for c in ch if c["name"] == g); r["name"] = n
        for c in r["children"]:
            if c["name"].endswith("LevelLabel"): c["cls"] = "TextLabel"
        kids.append(r)
    for k in kids: k["y"] -= y0
    base = _frame("BaseSection", 0, y0, body["w"], 274.8 - y0, kids)
    body["children"] = [stats, base]
    raw["meta"]["name"] = screen_name; root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_stats":
    admin_stats(sys.argv[2], sys.argv[3])


def admin_abuse(src_boosts, src_events, dst, dst2, screen_name="UI_Admin"):
    """ABUSE (Figma 1080:4605 boosts + 1080:5449 evenements : un seul volet qui defile) -> AdminAbuseSection :
    AbuseList (ScrollingFrame) = BoostsTitle + BoostList (grille 2 colonnes, un Template : RowIcon, EntryName, ThemeLabel, RowFactorBox, RowMinutesBox,
    Selected) + EventsTitle + EventList (grille 2 colonnes, un Template : RowIcon, EntryName, StateLabel, EventAction > ActionLabel, Selected) ;
    fixes sous le volet : ScopeThisButton, ScopeAllButton, LaunchEventButton. dst = vue du haut (boosts), dst2 = vue defilee (evenements, Figma seulement)."""
    EV_Y = 205.0   # EventsTitle sous le bas du volet (200,8) : jamais une carte coupée au défilement 0
    out = []
    for src in (src_boosts, src_events):
        raw = load(src)
        out.append((raw,) + _admin_shell(raw))
    raw_b, root_b, win_b, body_b = out[0]
    raw_e, root_e, win_e, body_e = out[1]
    cb = body_b["children"]; ce = body_e["children"]
    btitle = next(c for c in cb if c["name"] == "SectionTitle"); btitle["name"] = "BoostsTitle"
    etitle = next(c for c in ce if c["name"] == "SectionTitle"); etitle["name"] = "EventsTitle"
    boosts = [c for c in cb if c["name"] == "Template"]
    events = [c for c in ce if c["name"] == "Template"]
    scope = [next(c for c in cb if c["name"] == n) for n in ("ScopeThisButton", "ScopeAllButton", "LaunchEventButton")]
    # --- v2 (14/12, Clément : « on doit pouvoir gérer le temps des events », « tous les events ne sont pas à jour »)
    # BoostList = 5 boosts de Config/AdminAbuse (LUCK, CASH, SPEED, WEAK GLASS, TRUCKS), ThemeList = 5 thèmes validés (EVT-002),
    # EventList = 5 événements live de Config/LiveEvents (POTION RAIN retiré : Potions = false) + TRUCK et VAN (Config/Admin.OnlineEvents,
    # NIGHT / DAY retirés par AdminEventCleanup, FORTUNE coupée), une ligne par événement, DURATION (RowMinutesBox) sur les live.
    def _settext(n, s, w=None):
        n["text"]["chars"] = s
        n["text"]["segs"] = [dict(n["text"]["segs"][0], s=s)]
        n["w"] = w if w else max(n["w"], round(len(s) * 9.6, 1))
        n["name"] = n["name"] if n["name"] in ("EntryName", "ThemeLabel", "StateLabel", "DurationLabel", "BoostsTitle", "ThemesTitle", "EventsTitle") else s
    def _pick(row, name):
        return next((k for k in row["children"] if k["name"] == name), None)
    def _drop(row, name):
        row["children"] = [k for k in row["children"] if k["name"] != name]
    def _icon(row, src_row, x, y):
        old = next(k for k in row["children"] if k["name"].startswith("Icon_"))
        ic = copy.deepcopy(next(k for k in src_row["children"] if k["name"].startswith("Icon_")))
        ic["x"], ic["y"] = x, y
        row["children"][row["children"].index(old)] = ic
    def _imgl(row):
        for k in row["children"]:
            if k["name"].startswith("Icon_"): k["cls"] = "ImageLabel"
            if k["name"].endswith("Box"): k["cls"] = "TextBox"
    plain_box = _pick(boosts[2], "RowMinutesBox"); fill_box = _pick(boosts[0], "RowMinutesBox")
    # boosts
    names = [("LUCK", 0, "x2", "6 min"), ("CASH", 1, "x3", "10 min"), ("SPEED", 2, None, None), ("WEAK GLASS", 3, None, None), ("TRUCKS", 4, None, None)]
    bnew = []
    for i, (nm, k, fx, mn) in enumerate(names):
        r = copy.deepcopy(boosts[k]); _drop(r, "ThemeLabel")
        en = _pick(r, "EntryName"); _settext(en, nm); en["y"] = 14.5
        r["x"] = (i % 2) * 292.5; r["y"] = 46.5 * (i // 2); r["name"] = "Preview_%d" % (i + 1)
        _imgl(r); bnew.append(r)
    tb = copy.deepcopy(bnew[2]); tb["name"] = "Template"; tb["cls"] = "TextButton"; tb["hidden"] = True; tb["x"] = 0; tb["y"] = 0
    for k in tb["children"]:
        if k["name"].startswith("Icon_"): k["name"] = "RowIcon"
    tb["children"].append(_ring(tb["w"], tb["h"], 6, True))
    bl = _frame("BoostList", 0, 18, 580, 137, [tb] + bnew)
    bl["grid"] = {"cw": round(287.5 / 580, 5), "ch": round(44 / 137, 5), "px": round(5 / 580, 5), "py": round(2.5 / 137, 5), "cols": 2}
    # thèmes : ligne teintée de la couleur du décor (vert, vert, bleu, violet, rouge), durée seulement
    TH = [("CLOVERFALL", "LUCK", "#3fc07a", boosts[0], True), ("MONEY RAIN", "CASH", "#3fc07a", boosts[1], False), ("SPEED STORM", "SPEED", "#3c8bef", boosts[2], False),
          ("DISCO", "SPEED + CASH", "#a05cf0", boosts[3], False), ("METEOR SHOWER", "LUCK + MUTATIONS", "#f0414f", boosts[3], False)]
    def _tint(row, col):
        r8, g8, b8 = (int(col[i:i + 2], 16) for i in (1, 3, 5))
        f = copy.deepcopy(boosts[0]["fills"][0])
        f["stops"][0]["c"] = "#%02x%02x%02x" % (round(r8 * .52), round(g8 * .52), round(b8 * .52))
        f["stops"][1]["c"] = "#%02x%02x%02x" % (round(r8 * .30), round(g8 * .30), round(b8 * .30))
        row["fills"] = [f]
    tnew = []
    for i, (nm, sub, col, src, filled) in enumerate(TH):
        r = copy.deepcopy(boosts[0]); _icon(r, src, 6, 7)
        _settext(_pick(r, "EntryName"), nm); en = _pick(r, "EntryName"); en["y"] = 4
        th = _pick(r, "ThemeLabel")
        if th is None:   # Figma du 14/12 : les lignes n'ont plus de ThemeLabel, on le dérive du nom (même police, gris)
            th = copy.deepcopy(_pick(r, "EntryName")); th["name"] = "ThemeLabel"; th["y"] = 24.0
            th["text"]["segs"] = [dict(th["text"]["segs"][0], fills=[{"a": 1, "t": "solid", "c": "#c9cfe3"}])]
            r["children"].append(th)
        _settext(th, sub)
        _drop(r, "RowFactorBox"); r["children"][r["children"].index(_pick(r, "RowMinutesBox"))] = copy.deepcopy(fill_box if filled else plain_box)
        mb = _pick(r, "RowMinutesBox"); mb["x"] = 213.5; mb["y"] = 4
        _tint(r, col)
        r["x"] = (i % 2) * 292.5; r["y"] = 46.5 * (i // 2); r["name"] = "Preview_%d" % (i + 1)
        _imgl(r); tnew.append(r)
    tt = copy.deepcopy(tnew[0]); tt["name"] = "Template"; tt["cls"] = "TextButton"; tt["hidden"] = True; tt["x"] = 0; tt["y"] = 0
    for k in tt["children"]:
        if k["name"].startswith("Icon_"): k["name"] = "RowIcon"
    tt["children"].append(_ring(tt["w"], tt["h"], 6, True))
    tl = _frame("ThemeList", 0, 223, 580, 137, [tt] + tnew)
    tl["grid"] = {"cw": round(287.5 / 580, 5), "ch": round(44 / 137, 5), "px": round(5 / 580, 5), "py": round(2.5 / 137, 5), "cols": 2}
    # événements : une colonne de 580 px, DURATION (libellé + case) avant GO / STOP
    EV = [("ADMIN ABUSE", "OFF", events[0], False, "GO", True, False), ("LUCK ×3", "OFF", boosts[0], False, "GO", True, True), ("SALE NIGHT", "OFF", boosts[3], False, "GO", True, False),
          ("ITEM RAIN", "RUNNING 9:40", boosts[1], True, "STOP", True, True), ("SPEED WEEKEND", "OFF", boosts[2], False, "GO", True, False),
          ("TRUCK", "ONE SHOT", boosts[4], False, "GO", False, False), ("VAN", "ONE SHOT", events[0], False, "GO", False, False)]
    enew = []
    for i, (nm, st, isrc, run, btn, dur, filled) in enumerate(EV):
        r = copy.deepcopy(events[1] if (run or filled) else events[0]); _icon(r, isrc, 8, 13)
        _settext(_pick(r, "EntryName"), nm); _settext(_pick(r, "StateLabel"), st)
        r["w"] = 580; r["h"] = 56; r["x"] = 0; r["y"] = 60 * i
        b = _pick(r, "EventButton"); b["x"] = 580 - 8 - b["w"]
        for j in b["children"]:
            if j["name"] == "Label": j["text"]["chars"] = btn; j["text"]["segs"] = [dict(j["text"]["segs"][0], s=btn)]
        # Figma du 14/12 : RowMinutesBox et DurationLabel sont déjà dans la ligne (état plein / grisé) ; on les retire pour TRUCK et VAN
        if not dur:
            _drop(r, "RowMinutesBox"); _drop(r, "DurationLabel")
        else:
            bx = _pick(r, "RowMinutesBox"); lb = _pick(r, "DurationLabel")
            bx["x"] = b["x"] - 6 - 66; lb["x"] = bx["x"] - 6 - lb["w"]
        r["name"] = "Preview_%d" % (i + 1); _imgl(r)
        for k in r["children"]:
            if k["name"] == "EventButton":
                k["name"] = "EventAction"
                for j in k["children"]:
                    if j["name"] == "Label": j["name"] = "ActionLabel"
        enew.append(r)
    te = copy.deepcopy(enew[0]); te["name"] = "Template"; te["cls"] = "TextButton"; te["hidden"] = True; te["x"] = 0; te["y"] = 0
    for k in te["children"]:
        if k["name"].startswith("Icon_"): k["name"] = "RowIcon"
    te["children"].append(_ring(te["w"], te["h"], 6, True))
    el = _frame("EventList", 0, 390, 580, 416, [te] + enew)
    el["grid"] = {"cw": 1.0, "ch": round(56 / 416, 5), "px": 0.0, "py": round(4 / 416, 5), "cols": 1}
    ttitle = copy.deepcopy(btitle); ttitle["name"] = "ThemesTitle"; _settext(ttitle, "THEMES : pick a look, set the minutes, then launch", 420)
    _settext(btitle, "BOOSTS : fill a line to turn it on, then launch once", 420)
    _settext(etitle, "EVENTS : set the minutes, then tap GO or STOP", 420)
    btitle["y"] = 2; ttitle["y"] = EV_Y + 2; etitle["y"] = 374
    for ti in (btitle, ttitle, etitle): ti["x"] = 2
    al = _frame("AbuseList", 0, 0, 580, 200.8, [btitle, bl, ttitle, tl, etitle, el])
    al["cls"] = "ScrollingFrame"; al["scrollY"] = True; al["clip"] = True
    sec = _frame("AdminAbuseSection", 0, 0, body_b["w"], body_b["h"], [al] + scope)
    body_b["children"] = [sec]
    raw_b["meta"]["name"] = screen_name; root_b["name"] = screen_name
    for h, v in raw_e["images"].items(): raw_b["images"].setdefault(h, v)
    save(raw_b, dst)
    # vue defilee (aperçu Figma des evenements) : le volet monte de EV_Y
    raw2 = copy.deepcopy(raw_b)
    al2 = _find(_find(raw2["tree"], "Body"), "AbuseList")
    for k in al2["children"]: k["y"] -= 372
    save(raw2, dst2)

if __name__ == "__main__" and sys.argv[1] == "admin_abuse":
    admin_abuse(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5])


def admin_log(src, dst, screen_name="UI_Admin"):
    """LOG (Figma 1077:9535) -> LogSection : SectionTitle, FilterAll/Me/Bans/Events (TextButton), DateLabel, LogList (ScrollingFrame, panneau sombre,
    grille 1 colonne, un Template : Time, Who, Action, Server ; marge haute de 26 px pour les en-tetes) + LogHeader (HeaderTime/Who/Action/Server,
    fixes par-dessus la marge). Les 5 lignes dessinees deviennent des Preview_n (Figma seulement)."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    ch = body["children"]
    st = next(c for c in ch if c["name"] == "SectionTitle")
    flt = [c for c in ch if c["name"].startswith("Filter")]
    for c in flt: c["cls"] = "TextButton"
    date = next(c for c in ch if c["name"] == "DateLabel")
    ll = next(c for c in ch if c["name"] == "LogList")
    heads = [c for c in ll["children"] if c["name"].startswith("Header")]
    rows = [c for c in ll["children"] if c["name"] == "Template"]
    tpl = copy.deepcopy(rows[0])
    tpl["hidden"] = True; tpl["x"] = 0; tpl["y"] = 0
    for i, r in enumerate(rows): r["name"] = "Preview_%d" % (i + 1)
    ll["cls"] = "ScrollingFrame"; ll["scrollY"] = True; ll["clip"] = True
    ll["grid"] = {"cw": 1.0, "ch": round(30 / ll["h"], 5), "px": 0.0, "py": 0.0, "cols": 1}
    ll["pad"] = [0.0, 0.0, round(26 / ll["h"], 5), 0.0]
    ll["children"] = [tpl] + rows
    hdr = _frame("LogHeader", ll["x"], ll["y"], ll["w"], 26, heads)
    sec = _frame("LogSection", 0, 0, body["w"], body["h"], [st] + flt + [date, ll, hdr])
    body["children"] = [sec]
    raw["meta"]["name"] = screen_name; root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_log":
    admin_log(sys.argv[2], sys.argv[3])


def admin_mail(src, dst, screen_name="UI_Admin"):
    """MAIL (Figma 1077:10372) -> MailSection : SectionTitle, DayList (grille de 4 colonnes, un Template = cadre qui porte un DayButton), CountLabel,
    MailList (ScrollingFrame, grille 1 colonne, un Template : Avatar (ImageLabel, tete posee par le code), SenderName, When, MessageText).
    Les 4 jours et 2 messages dessines deviennent des Preview_n (Figma seulement)."""
    raw = load(src)
    root, win, body = _admin_shell(raw)
    ch = body["children"]
    st = next(c for c in ch if c["name"] == "SectionTitle")
    days = [c for c in ch if c["name"] == "DayButton"]
    count = next(c for c in ch if c["name"] == "CountLabel")
    msgs = [c for c in ch if c["name"] == "Template"]
    # --- jours
    wraps = []
    for i, d in enumerate(days):
        b = copy.deepcopy(d); b["x"] = 0; b["y"] = 0; b["cls"] = "TextButton"
        wraps.append(_frame("Preview_%d" % (i + 1), d["x"], 0, d["w"], d["h"], [b]))
    tb = copy.deepcopy(days[1]); tb["x"] = 0; tb["y"] = 0; tb["cls"] = "TextButton"
    tday = _frame("Template", 0, 0, 100, 44, [tb], hidden=True)
    dl = _frame("DayList", 0, 18, days[-1]["x"] + days[-1]["w"], 44, [tday] + wraps)
    dl["grid"] = {"cw": round(100 / dl["w"], 5), "ch": 1.0, "px": round(8 / dl["w"], 5), "py": 0.0, "cols": 4}
    # --- messages
    for i, m in enumerate(msgs):
        m["name"] = "Preview_%d" % (i + 1); m["y"] -= 68
    tm = copy.deepcopy(msgs[0]); tm["name"] = "Template"; tm["hidden"] = True; tm["x"] = 0; tm["y"] = 0
    for k in tm["children"]:
        if k["name"] == "Avatar":
            k["cls"] = "ImageLabel"; k["children"] = []
    ml = _frame("MailList", 0, 68, 580, 124, [tm] + msgs)
    ml["cls"] = "ScrollingFrame"; ml["scrollY"] = True; ml["clip"] = True
    ml["grid"] = {"cw": round(580 / 580, 5), "ch": round(60 / 124, 5), "px": 0.0, "py": round(4 / 124, 5), "cols": 1}
    sec = _frame("MailSection", 0, 0, body["w"], body["h"], [st, dl, count, ml])
    body["children"] = [sec]
    raw["meta"]["name"] = screen_name; root["name"] = screen_name
    save(raw, dst)

if __name__ == "__main__" and sys.argv[1] == "admin_mail":
    admin_mail(sys.argv[2], sys.argv[3])


def admin_rail(allp, dst):
    """Rail complet de l'admin v7 : PlayersTab, GiveTab, TitlesTab, TeleportTab, AnnounceTab, PollsTab, MailTab, LogTab, StatsTab, AbuseTab (46 px, pas de 55,2),
    copies des onglets dessines dans les maquettes de chaque onglet (etat repos : motif sans rayons). Le rail defile (ScrollingFrame) ; la piste et la poignee
    dessinees (RailTrack, RailThumb) sont retirees : la barre de Roblox les remplace."""
    d = load(allp)
    tabs = _find(d["tree"], "Tabs")
    sources = (("PollsTab", "adm_stats_844_raw.json", "Tab_POLLS"), ("MailTab", "adm_log_844_raw.json", "Tab_MAIL"),
               ("LogTab", "adm_stats_844_raw.json", "Tab_LOG"), ("StatsTab", "adm_abuse_boosts_844_raw.json", "Tab_STATS"),
               ("AbuseTab", "adm_abuse_boosts_844_raw.json", "Tab_ABUSE"))
    have = {c["name"]: c for c in tabs["children"]}
    for name, f, tn in sources:
        raw = load("data/" + f)
        src = copy.deepcopy(_find(_find(raw["tree"], "Tabs"), tn))
        src["name"] = name
        for g in src["children"]:
            if g["name"] == "Group 1": g["hidden"] = True
        have[name] = src
        for h, v in raw["images"].items(): d["images"].setdefault(h, v)
    order = ("PlayersTab", "GiveTab", "TitlesTab", "TeleportTab", "AnnounceTab", "PollsTab", "MailTab", "LogTab", "StatsTab", "AbuseTab")
    kids = []
    for i, n in enumerate(order):
        c = have[n]; c["x"] = 4; c["y"] = round(4 + 55.2 * i, 3); c["w"] = 138; c["h"] = 46
        kids.append(c)
    tabs["children"] = kids
    tabs["scrollY"] = True; tabs["clip"] = True
    save(d, allp)

if __name__ == "__main__" and sys.argv[1] == "admin_rail":
    admin_rail(sys.argv[2], sys.argv[2])


def upgrades_pages(def_json, atk_json, mon_json, dst):
    """UI_Upgrades : une seule liste Window.List (contrat UPG-001) filtree par onglet par le code. La page DEFENSE est celle de base ; on y ajoute, caches :
    - dans Template : BestTag (> BestLabel) et ProposalTag (hors contrat) pris dans la page ATTACK ;
    - dans List : ComingSoon (> ComingSoonLabel) pris dans la page MONEY ;
    - AttackPreview et MoneyPreview : les lignes dessinees des pages ATTACK et MONEY (Preview_n, Figma seulement) pour comparer chaque page."""
    d = load(def_json); a = load(atk_json); m = load(mon_json)
    lst = _find(d["tree"], "List")
    tpl = next(c for c in lst["children"] if c["name"] == "Template")
    def tag(src, name, pref):
        n = copy.deepcopy(_find(src["tree"], name))
        def reid(x):
            x["id"] = pref + x["id"]
            for c in x.get("children", []) or []: reid(c)
        reid(n); n["hidden"] = True
        return n
    tpl["children"] = [c for c in tpl["children"] if c["name"] not in ("BestTag", "ProposalTag")] + [tag(a, "BestTag", "A"), tag(a, "ProposalTag", "A")]
    lst["children"] = [c for c in lst["children"] if c["name"] != "ComingSoon"]
    cs = tag(m, "ComingSoon", "M")
    lst["children"].append(cs)
    for src, name, pref in ((a, "AttackPreview", "A"), (m, "MoneyPreview", "M")):
        sl = _find(src["tree"], "List")
        rows = [copy.deepcopy(c) for c in sl["children"] if c["name"].startswith("Preview_")]
        def reid(x):
            x["id"] = pref + x["id"]
            for c in x.get("children", []) or []: reid(c)
        for r in rows:
            reid(r)
            for k in r.get("children", []) or []:
                if k["name"] in ("BestTag", "ProposalTag"): pass
        g = _frame(name, 0, 0, sl["w"], sl["h"], rows, hidden=True)
        lst["children"].append(g)
        for h, v in src["images"].items(): d["images"].setdefault(h, v)
    save(d, dst)

if __name__ == "__main__" and sys.argv[1] == "upgrades_pages":
    upgrades_pages(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5])


# ---------------------------------------------------------------------------------------------------------------------------------
# Onglets à deux états (14/12) : chaque onglet porte `Relief` (au repos) et `Pressed` (enfoncé « Moyen », REGLES_CLEMENT.md n° 11) ;
# un seul est visible, le code n'a qu'à basculer (Relief.Visible, Pressed.Visible, Label.Position).
# ---------------------------------------------------------------------------------------------------------------------------------
def _hx(c):
    c = c.lstrip("#"); return [int(c[i:i + 2], 16) for i in (0, 2, 4)]

def _xh(v):
    return "#" + "".join("%02x" % max(0, min(255, int(round(x)))) for x in v)

def _kc(c, k):
    return _xh([x * k for x in _hx(c)])

def _mixc(c, tgt, t):
    a, b = _hx(c), _hx(tgt)
    return _xh([a[i] * (1 - t) + b[i] * t for i in range(3)])

def _unmixc(c, tgt, t):   # inverse de _mixc
    a, b = _hx(c), _hx(tgt)
    return _xh([(a[i] - b[i] * t) / (1 - t) for i in range(3)])

def _map_paints(paints, fn):
    out = copy.deepcopy(paints)
    for p in out:
        if p.get("t") == "solid": p["c"] = fn(p["c"], 0, 1)
        elif p.get("t") == "linear":
            n = len(p["stops"])
            for i, s in enumerate(p["stops"]): s["c"] = fn(s["c"], i, n)
    return out

_RIM = ("#1a335c", 0.55, "#386190", 0.44)   # haut : 55 % vers #1A335C, bas : 44 % vers #386190

def _rim_fn(inverse):
    def fn(c, i, n):
        tgt, t = (_RIM[0], _RIM[1]) if i == 0 else (_RIM[2], _RIM[3])
        if n == 1: tgt, t = _RIM[0], _RIM[1]
        return _unmixc(c, tgt, t) if inverse else _mixc(c, tgt, t)
    return fn

_INNER_TOP = {"name": "InnerTop", "type": "RECTANGLE", "x": 0, "y": 0, "w": 0, "h": 0,
              "fills": [{"a": 1, "t": "linear", "stops": [{"p": 0, "c": "#0a0b10", "a": 0.5}, {"p": 0.55, "c": "#0a0b10", "a": 0}, {"p": 1, "c": "#0a0b10", "a": 0}],
                         "from": [0.5, 0], "to": [0.5, 1], "ctr": [0.5, 0.5], "ex": [0.5, 1], "ey": [0, 0.5]}]}
_INNER_SIDES = {"name": "InnerSides", "type": "RECTANGLE", "x": 0, "y": 0, "w": 0, "h": 0,
                "fills": [{"a": 1, "t": "linear", "stops": [{"p": 0, "c": "#0a0b10", "a": 0.28}, {"p": 0.14, "c": "#0a0b10", "a": 0}, {"p": 0.86, "c": "#0a0b10", "a": 0}, {"p": 1, "c": "#0a0b10", "a": 0.28}],
                           "from": [0, 0.5], "to": [1, 0.5], "ctr": [0.5, 0.5], "ex": [1, 0.5], "ey": [0.5, 1]}]}

def _inner_pair(x, y, w, h, radius, pref):
    out = []
    for k, tpl in (("InnerTop", _INNER_TOP), ("InnerSides", _INNER_SIDES)):
        n = copy.deepcopy(tpl); _NID[0] += 1
        n.update({"id": "%s%d" % (pref, _NID[0]), "x": x, "y": y, "w": w, "h": h})
        if radius: n["radius"] = radius
        out.append(n)
    return out

def _face_state(face, pressed_to):
    """Colore une face (et son liseré) : True = vers l'enfoncé (face x 0,82, liseré mélangé), False = retour au repos."""
    f = copy.deepcopy(face)
    k = 0.82 if pressed_to else 1 / 0.82
    f["fills"] = _map_paints(f.get("fills") or [], lambda c, i, n: _kc(c, k)) if f.get("fills") else f.get("fills")
    if f.get("stroke") and f["stroke"].get("paints"):
        f["stroke"]["paints"] = _map_paints(f["stroke"]["paints"], _rim_fn(not pressed_to))
    return f

def _shift(n, dy):
    n = copy.deepcopy(n); n["y"] = round(n["y"] + dy, 3)
    return n

RIM_FRAME = [False]   # odds / onglets à contour de face : le liseré devient le cadre « Rim » des boutons validés (blanc 0,55 -> 0, 3,5 % de la hauteur), aux deux états
RAYS_ON_PRESSED = [False]   # admin : l'état enfoncé garde le sunburst (`Group 1`) que Figma dessine sur l'onglet choisi ; le relief n'en a jamais

def _g1_state(g, visible):
    if g is None: return g
    g = copy.deepcopy(g)
    if visible: g.pop('hidden', None)
    else: g['hidden'] = True
    return g

def two_states_tab(tab, selected):
    """Reçoit un onglet (recette Rectangle 1/2/3 ou Lip/Face), dans l'état où Figma le dessine ; renvoie l'onglet à deux états :
    `Relief` et `Pressed` (cadres de la taille de l'onglet, l'un visible), puis le reste (Label…) à la position de l'état par défaut."""
    kids = tab["children"]
    by = {c["name"]: c for c in kids}
    if "Relief" in by: return False
    W, H = tab["w"], tab["h"]
    uid = "S%s" % tab["id"].replace(":", "_")
    if "Rectangle 1" in by and "Rectangle 2" in by:
        r1, r2, r3 = by["Rectangle 1"], by["Rectangle 2"], by.get("Rectangle 3")
        g1 = by.get("Group 1")
        was_pressed = "InnerTop" in by
        shift = (r2["y"] - 0) if was_pressed else (r1["h"] - r2["h"])
        rad = r2.get("radius")
        rim_made = False
        if RIM_FRAME[0] and "Rim" not in by and r2.get("stroke"):
            # 14/12 (étape 6) : le contour de la face (dégradé face -> blanc, 6,25 %, dessin de CLAIM / LIKE dans Figma) devient un cadre « Rim » posé
            # au-dessus de la face, du quadrillage et des rayons ; même dessin que Figma (visible), le contour noir du rebord ne change pas.
            rim_made = True
            nr = {"id": r2["id"] + "r", "name": "Rim", "type": "FRAME", "x": r2["x"], "y": r2["y"], "w": r2["w"], "h": r2["h"], "radius": r2.get("radius", 0),
                  "stroke": copy.deepcopy(r2["stroke"])}
            r2["stroke"] = None
            by["Rim"] = nr; kids.append(nr)
        if was_pressed:
            rel_r1 = copy.deepcopy(r1); rel_r1["y"] = 0; rel_r1["h"] = round(r2["h"] + shift, 3)
            rel_r2 = _face_state(r2, False); rel_r2["y"] = 0
            rel = [rel_r1, rel_r2] + ([_shift(r3, -shift)] if r3 else []) + ([_shift(_g1_state(g1, False), -shift)] if g1 else [])
            prs = [copy.deepcopy(r1), copy.deepcopy(r2)] + ([copy.deepcopy(r3)] if r3 else []) + ([_g1_state(g1, True) if RAYS_ON_PRESSED[0] else copy.deepcopy(g1)] if g1 else []) \
                + [by["InnerTop"], by["InnerSides"]]
            rest_dy = -shift   # le texte est au repos de shift plus haut
        else:
            rel = [copy.deepcopy(r1), copy.deepcopy(r2)] + ([copy.deepcopy(r3)] if r3 else []) + ([_g1_state(g1, False)] if g1 else [])
            pr1 = _shift(r1, shift); pr1["h"] = r2["h"]
            pr2 = _shift(_face_state(r2, True), shift)
            prs = [pr1, pr2] + ([_shift(r3, shift)] if r3 else []) + ([_shift(_g1_state(g1, True) if RAYS_ON_PRESSED[0] else g1, shift)] if g1 else []) \
                + _inner_pair(r2["x"], r2["y"] + shift, r2["w"], r2["h"], rad, uid)
            rest_dy = shift
        rim = by.get("Rim")   # liseré blanc des boutons (BUG, IDEA, SEND) : seulement au repos, l'enfoncé a ses InnerTop / InnerSides
        if rim and rim_made:
            if was_pressed:
                rel.append(_shift(_face_state(rim, False), -shift)); prs.append(copy.deepcopy(rim))
            else:
                rel.append(copy.deepcopy(rim)); prs.append(_shift(_face_state(rim, True), shift))
        elif rim:
            rel.append(_shift(rim, -shift) if was_pressed else copy.deepcopy(rim))
        used = {"Rectangle 1", "Rectangle 2", "Rectangle 3", "Group 1", "InnerTop", "InnerSides", "Rim"}
        rest = [c for c in kids if c["name"] not in used]
    elif "Lip" in by and "Face" in by:
        lip, face = by["Lip"], by["Face"]
        sub = {c["name"]: c for c in face.get("children", [])}
        was_pressed = "InnerTop" in sub
        shift = lip["y"] if was_pressed else (lip["h"] - face["h"])
        rad = face.get("radius")
        def fclone(f, to_pressed, dy):
            n = _face_state(f, to_pressed); n["y"] = round(f["y"] + dy, 3)
            n["children"] = []
            for c in f.get("children", []):
                if c["name"] in ("InnerTop", "InnerSides"): continue
                cc = _face_state(c, to_pressed) if c["name"] == "Rim" else copy.deepcopy(c)
                n["children"].append(cc)
            return n
        if was_pressed:
            rel_lip = copy.deepcopy(lip); rel_lip["y"] = 0; rel_lip["h"] = round(face["h"] + shift, 3)
            rel = [rel_lip, fclone(face, False, -shift)]
            pf = copy.deepcopy(face); prs = [copy.deepcopy(lip), pf]
            rest_dy = -shift
        else:
            rel = [copy.deepcopy(lip), copy.deepcopy(face)]
            pl = _shift(lip, shift); pl["h"] = face["h"]
            pf = fclone(face, True, shift)
            pf["children"] += _inner_pair(0, 0, face["w"], face["h"], rad, uid)
            prs = [pl, pf]
            rest_dy = shift
        used = {"Lip", "Face"}
        rest = [c for c in kids if c["name"] not in used]
    else:
        return False
    for c in rest:
        if c["name"] == "Selected": c["hidden"] = True   # plus de cadre jaune : l'état choisi est Pressed
        if c["name"] == "Dim": c["hidden"] = True   # règle du 14/12 : les non choisis ne sont pas grisés, le voile reste caché
    # texte et icônes fixes : position de l'état par défaut (Label : décalé de la face quand l'onglet est enfoncé)
    for c in rest:
        if c["name"] in ("Label", "LabelShadow", "TabIcon"):
            c["y"] = round(c["y"] + (0 if (was_pressed == selected) else (rest_dy if selected else rest_dy)), 3)
    relief_g = _frame("Relief", 0, 0, W, H, rel, hidden=selected)
    pressed_g = _frame("Pressed", 0, 0, W, H, prs, hidden=not selected)
    tab["children"] = [relief_g, pressed_g] + rest
    tab["f2r_states"] = {"shift": round(shift, 3), "H": H}
    return True

def two_states(path, containers, selected_names=None):
    """Applique two_states_tab à chaque enfant direct des conteneurs nommés qui a la recette (sélectionné = celui que Figma dessine enfoncé)."""
    d = load(path)
    n = 0
    def rec(x):
        nonlocal n
        if x["name"] in containers:
            for c in x.get("children", []) or []:
                ch = {k["name"] for k in c.get("children", []) or []}
                sel = "InnerTop" in ch or any("InnerTop" in {g["name"] for g in (k.get("children") or [])} for k in c.get("children", []) or [] if k["name"] == "Face")
                if selected_names is not None: sel = c["name"] in selected_names   # état par défaut imposé (ex. GiveTab) : les autres sont au repos
                if two_states_tab(c, sel): n += 1
        for c in x.get("children", []) or []: rec(c)
    rec(d["tree"])
    save(d, path)
    return n

if __name__ == "__main__" and sys.argv[1] == "two_states":
    a = sys.argv[3:]
    if "--rays" in a: RAYS_ON_PRESSED[0] = True; a.remove("--rays")
    if "--rim" in a: RIM_FRAME[0] = True; a.remove("--rim")
    sel = set(a[a.index("--sel") + 1:]) if "--sel" in a else None
    print(two_states(sys.argv[2], set(a[:a.index("--sel")] if "--sel" in a else a), sel))


def card_two_states(node, selected, relief, pressed, rad):
    """Carte sans rebord (titres, lignes d'ABUSE) : `Relief` et `Pressed` portent le fond et le contour ; Pressed ajoute InnerTop / InnerSides.
    relief et pressed = (fills, stroke). Pas de décalage (pas de rebord à rattraper). Le cadre jaune `Selected` est caché."""
    W, H = node["w"], node["h"]
    uid = "C%s" % node["id"].replace(":", "_")
    rg = _frame("Relief", 0, 0, W, H, [], hidden=selected, radius=rad)
    rg["fills"] = copy.deepcopy(relief[0]); rg["stroke"] = copy.deepcopy(relief[1])
    pg = _frame("Pressed", 0, 0, W, H, _inner_pair(0, 0, W, H, rad, uid), hidden=not selected, radius=rad)
    pg["fills"] = copy.deepcopy(pressed[0]); pg["stroke"] = copy.deepcopy(pressed[1])
    node["fills"] = []; node["stroke"] = None
    rest = [c for c in node["children"] if c["name"] != "Selected"]
    for c in node["children"]:
        if c["name"] == "Selected": c["hidden"] = True; rest.append(c)
    node["children"] = [rg, pg] + rest

def dim_off(path):
    """Règle du 14/12 (Clément) : quand un bouton est enfoncé, les autres ne sont pas grisés. Cache tout `Dim` d'un onglet ou bouton qui a `Relief` + `Pressed`.
    Pour les écrans déjà préparés ; two_states_tab fait pareil pour les nouveaux."""
    d = load(path); n = [0]
    def walk(x):
        if any(c["name"] == "Relief" for c in x.get("children", []) or []):
            for c in x["children"]:
                if c["name"] == "Dim" and not c.get("hidden"): c["hidden"] = True; n[0] += 1
        for c in x.get("children", []) or []: walk(c)
    walk(d["tree"]); save(d, path)
    return n[0]

if __name__ == "__main__" and sys.argv[1] == "dim_off":
    for p_ in sys.argv[2:]: print(p_, dim_off(p_))

def feedback_states(path):
    """Feedback : BUG / IDEA = boutons de choix en « Enfoncé Moyen » (BUG enfoncé par défaut). `Selected` n'existe pas ici."""
    d = load(path)
    win = _find(d["tree"], "Window")
    n = sum(1 for nm, sel in (("BugButton", True), ("IdeaButton", False)) if two_states_tab(_find(win, nm), sel))
    save(d, path)
    return n

if __name__ == "__main__" and sys.argv[1] == "feedback_states":
    print(feedback_states(sys.argv[2]))

def admin_choice_states(path):
    """Boutons de choix de l'admin en « Enfoncé Moyen » (Clément 14/12) : plus de jaune pour l'état choisi. Chips GIVE, titres, durées de sondage,
    lignes d'ABUSE, THIS SERVER / ALL SERVERS, filtres du LOG, jours de MAIL : Relief + Pressed, Selected jaune caché."""
    d = load(path)
    log = []
    def child(parent, name): return next((c for c in parent["children"] if c["name"] == name), None)
    RAYS_ON_PRESSED[0] = True
    def normalize(c, dim_src):
        if (c.get("stroke") or {}).get("paints", [{}])[0].get("c") == "#ffd91c": c["stroke"] = None
    def recipe(c, selected, dim_src):
        normalize(c, dim_src)
        # l'etat que Figma dessine : enfonce seulement s'il a InnerTop ; sinon relief
        return two_states_tab(c, selected)
    # 1. puces GIVE
    kr = _find(d["tree"], "KindRow")
    dim = child(child(kr, "BoxKindButton"), "Dim")
    for c in kr["children"]: log.append(recipe(c, c["name"] == "ItemKindButton", dim))
    # 2. titres
    tr = _find(d["tree"], "TitleRow")
    for b in tr["children"]:
        if not b["name"].startswith("Title") or not b["name"].endswith("Button"): continue
        card_two_states(b, b["name"] == "TitleOgButton", (b["fills"], b["stroke"]),
                        (_map_paints(b["fills"], lambda c, i, n: _kc(c, 0.82)), b["stroke"]), b.get("radius"))
        # liseré blanc intérieur de la recette validée (blanc 0,55 -> 0, 3,5 % de la hauteur), posé dans Relief et dans Pressed
        # (dans Pressed, la transparence est ramenée à 60 % : liseré assombri), inséré du contour sombre pour ne pas le recouvrir
        sw = (b["stroke"] or {}).get("w", 0) if b.get("stroke") else 2.4
        for layer, k in (("Relief", 1.0), ("Pressed", 0.6)):
            L = next(c for c in b["children"] if c["name"] == layer)
            _NID[0] += 1
            L["children"].insert(0, {"id": "R%s_%d" % (b["id"].replace(":", "_"), _NID[0]), "name": "Rim", "type": "FRAME", "x": sw, "y": sw,
                "w": round(b["w"] - 2 * sw, 3), "h": round(b["h"] - 2 * sw, 3), "radius": round(max(0, (b.get("radius") or 0) - sw), 3),
                "stroke": {"paints": [{"a": 1, "t": "linear", "stops": [{"p": 0, "c": "#ffffff", "a": round(0.55 * k, 3)}, {"p": 0.55, "c": "#ffffff", "a": round(0.55 * k, 3)}, {"p": 0.9, "c": "#ffffff", "a": 0}],
                           "from": [0.5, 0], "to": [0.5, 1], "ctr": [0.5, 0.5], "ex": [0.5, 1], "ey": [0, 0.5]}], "w": round(0.035 * b["h"], 3), "align": "INSIDE"}})
        log.append(True)
    # 3. durees
    pd = _find(d["tree"], "PollDurationList")
    dim = child(child(pd, "Preview_1"), "Dim")
    for c in pd["children"]: log.append(recipe(c, c["name"] == "Preview_2", dim))
    # 4. filtres du LOG
    ls = _find(d["tree"], "LogSection")
    fl = [c for c in ls["children"] if c["name"].startswith("Filter")]
    dim = child(fl[1], "Dim")
    for c in fl: log.append(recipe(c, c["name"] == "FilterAll", dim))
    # 5. portee d'ABUSE
    ab = _find(d["tree"], "AdminAbuseSection")
    st, sa = child(ab, "ScopeThisButton"), child(ab, "ScopeAllButton")
    dim = child(sa, "Dim")
    log.append(recipe(st, True, dim)); log.append(recipe(sa, False, dim))
    # 6. jours de MAIL
    dl = _find(d["tree"], "DayList")
    dim = child(child(child(dl, "Template"), "DayButton"), "Dim")
    for w in dl["children"]:
        b = child(w, "DayButton")
        log.append(recipe(b, w["name"] == "Preview_1", dim))
    # 7. lignes de boost d'ABUSE : fond sombre au repos, fond vert actif + enfonce (le vert est garde)
    bl = _find(d["tree"], "BoostList")
    cards = bl["children"]
    prev = {c["name"]: c for c in cards}
    rel_f, rel_s = copy.deepcopy(prev["Preview_3"]["fills"]), copy.deepcopy(prev["Preview_3"]["stroke"])
    act_f = copy.deepcopy(prev["Preview_1"]["fills"])
    for c in cards:
        active = c["name"] in ("Preview_1", "Preview_2")
        card_two_states(c, active, (rel_f, rel_s), (act_f, rel_s), c.get("radius"))
        log.append(True)
    # 7b. lignes de thème d'ABUSE : couleur du décor, contour sombre, enfoncé Moyen (InnerTop / InnerSides repris des lignes de boost actives)
    tl = _find(d["tree"], "ThemeList")
    inner = [copy.deepcopy(k) for k in child(prev["Preview_1"], "Pressed")["children"] if k["name"] in ("InnerTop", "InnerSides")]
    for c in tl["children"]:
        c["stroke"] = copy.deepcopy(rel_s)
        if c["name"] != "Template":
            for k in reversed(inner):
                kk = copy.deepcopy(k); kk["w"], kk["h"] = c["w"], c["h"]; kk["radius"] = c.get("radius"); c["children"].insert(0, kk)
        log.append(True)
    # 8. tuiles d'objets du catalogue GIVE (ChoiceList) : la couleur de rareté est posée par le code, sur Relief ET Pressed
    cl = _find(d["tree"], "ChoiceList")
    for c in cl["children"]:
        if c["name"] in ("ListTrack", "ListThumb") or not c.get("children") or child(c, "Relief"): continue
        dark = c["stroke"].get("paints", [{}])[0].get("c") == "#ffd91c"
        stroke = copy.deepcopy(c["stroke"])
        if dark:   # carte choisie dans la maquette : on rend le contour sombre comme les autres
            for p in stroke["paints"]: p["c"] = "#1b1b24"
            stroke["w"] = 2.4
        card_two_states(c, dark, (c["fills"], stroke), (_map_paints(c["fills"], lambda col, i, n: _kc(col, 0.82)), stroke), c.get("radius"))
        log.append(True)
    save(d, path)
    return sum(1 for x in log if x)

if __name__ == "__main__" and sys.argv[1] == "admin_choice_states":
    print(admin_choice_states(sys.argv[2]))


# ---------------------------------------------------------------------------------------------------------------------------------
# Rail de l'admin en couleurs (Clément, 14/12) : une couleur validée par onglet (7 en rotation, deux voisins jamais pareils),
# relief avec liseré blanc intérieur (teinte -> blanc 0,75, 5,5 % de la hauteur : même recette que LIKE / JOIN dans Figma),
# onglet choisi enfoncé « Moyen » dans SA couleur. Mêmes valeurs que le Figma (admin v7 1047:4549).
# ---------------------------------------------------------------------------------------------------------------------------------
RAIL_PAL = {"blue": ("#366180", "#62b1e8", "#aadbff"), "green": ("#467b25", "#48ff14", "#9aff09"), "rose": ("#c11748", "#f7375c", "#fa8198"),
            "yellow": ("#d09f16", "#ffd91c", "#fff1a9"), "purple": ("#744195", "#a93eff", "#9d2dff"), "cyan": ("#3a7e95", "#2ba2d1", "#1d9ad1"),
            "red": ("#8f1a26", "#f0414f", "#c92433")}
RAIL_ORDER = {"PlayersTab": "blue", "GiveTab": "rose", "TitlesTab": "yellow", "TeleportTab": "cyan", "AnnounceTab": "purple",
              "PollsTab": "green", "MailTab": "red", "LogTab": "blue", "StatsTab": "rose", "AbuseTab": "yellow"}

def admin_rail_colors(path):
    d = load(path); n = 0
    rail = _find(d["tree"], "Tabs")
    for tab in rail["children"]:
        pk = RAIL_ORDER.get(tab["name"])
        if not pk or not any(c["name"] == "Relief" for c in tab["children"]): continue
        lip, top, bot = RAIL_PAL[pk]
        for layer, pressed in (("Relief", False), ("Pressed", True)):
            L = next(c for c in tab["children"] if c["name"] == layer)
            by = {c["name"]: c for c in L["children"]}
            r1, r2 = by["Rectangle 1"], by["Rectangle 2"]
            r1["fills"][0]["c"] = lip
            k = 0.82 if pressed else 1.0
            st = r2["fills"][0]["stops"]; st[0]["c"] = _kc(top, k); st[1]["c"] = _kc(bot, k)
            s0, s1 = _mixc(top, "#ffffff", 0.45), "#ffffff"
            if pressed: s0, s1 = _mixc(s0, _kc(lip, 0.55), 0.55), _mixc(s1, lip, 0.44)
            ss = r2["stroke"]["paints"][0]["stops"]; ss[0]["c"], ss[0]["a"] = s0, 1; ss[-1]["c"], ss[-1]["a"] = s1, 0.75
            g1 = by.get("Group 1")
            if g1:
                if pressed: g1.pop("hidden", None)
                else: g1["hidden"] = True
        n += 1
    save(d, path)
    return n

if __name__ == "__main__" and sys.argv[1] == "admin_rail_colors":
    print(admin_rail_colors(sys.argv[2]))


def admin_header_fit(path):
    """En-tête de l'admin : le titre tient dans sa boîte (149 px) et la puce PROD ne touche plus le bord de ContextBar (marge de 2 px, 14/12)."""
    d = load(path)
    hd = _find(d["tree"], "Header")
    ti = _find(hd, "Title"); ti["w"] = max(ti["w"], 149.0)
    cx = _find(hd, "ContextBar"); cx["x"] -= 2; cx["w"] += 2
    for k in cx["children"]: k["x"] += 2
    # v7 du 14/12 : la puce PROD touchait le bord de ContextBar de 0,2 px (contrôle « textes coupés »)
    chip = _find(cx, "EnvChip"); chip["x"], chip["y"], chip["w"], chip["h"] = 2.3, 2.0, 62.7, 28.0
    # noms d'objets sur deux lignes : boîte de 86 px, centrée (« STATUE OF LIBERTY » passait sur trois lignes)
    def _wide(n, in_list):
        in_list = in_list or n["name"] == "ChoiceList"
        if in_list and n["name"] == "ItemName" and abs(n["h"] - 28) < 0.1 and n["w"] < 85:
            n["x"] = round(n["x"] - (86 - n["w"]) / 2, 3); n["w"] = 86
        for k in n.get("children") or []: _wide(k, in_list)
    _wide(d["tree"], False)
    save(d, path)

if __name__ == "__main__" and sys.argv[1] == "admin_header_fit":
    admin_header_fit(sys.argv[2])


def odds_fit(path):
    """Odds (14/12, contrôle « textes coupés ») : les en-têtes de colonnes (ITEM RARITY, ITEMS, NOW, AFTER) touchaient le bord de leur liste ;
    marge de 2 px (texte à gauche : décalé de 2 ; texte à droite : boîte raccourcie de 2)."""
    d = load(path); n = 0
    for sec in ("Rarities", "Items"):
        s = _find(d["tree"], sec)
        for c in s.get("children", []) or []:
            if c["name"] in ("Heading", "ColNow", "ColAfter") and c.get("text"):
                if c["text"].get("ha") == "RIGHT": c["w"] = round(c["w"] - 2.6, 3)
                else: c["x"] = round(c["x"] + 2, 3); c["w"] = round(c["w"] - 2, 3)
                if d["tree"]["w"] < 800 or c["text"]["segs"][0]["size"] > 13: c["y"] = round(c["y"] + 2, 3)   # 667 : cadre de 14 px ; v3 : texte de 14,7 px dans 18 : 2 px de marge en haut aussi
                n += 1
    save(d, path)
    return n

if __name__ == "__main__" and sys.argv[1] == "odds_fit":
    print(odds_fit(sys.argv[2]))


def tabs_rim_v2(path, container="Tabs"):
    """Améliorations (14/12, étape 6) : liseré des onglets au même dessin que les odds et CLAIM / LIKE (Figma : Rim = dégradé face -> blanc 0,75,
    6,25 % de la face). Appliqué après `two_states` : Relief reçoit le dessin, Pressed en reçoit la version enfoncée (mélangée)."""
    d = load(path); n = 0
    cont = _find(d["tree"], container)
    for tab in cont.get("children", []) or []:
        rel = next((c for c in tab.get("children", []) if c["name"] == "Relief"), None)
        prs = next((c for c in tab.get("children", []) if c["name"] == "Pressed"), None)
        if not rel or not prs: continue
        fr = next((c for c in rel["children"] if c["name"] == "Face"), None)
        fp = next((c for c in prs["children"] if c["name"] == "Face"), None)
        rr = next((c for c in (fr or {}).get("children", []) if c["name"] == "Rim"), None)
        rp = next((c for c in (fp or {}).get("children", []) if c["name"] == "Rim"), None)
        if not (rr and rp): continue
        top = fr["fills"][0]["stops"][0]["c"]
        st = rr["stroke"]["paints"][0]
        st["stops"] = [{"p": 0, "c": _mixc(top, "#ffffff", 0.45), "a": 1}, {"p": 1, "c": "#ffffff", "a": 0.75}]
        rr["stroke"]["w"] = round(0.0625 * fr["h"], 3)
        tmp = copy.deepcopy(rr)
        rp["stroke"] = _face_state(tmp, True)["stroke"]
        n += 1
    save(d, path)
    return n

if __name__ == "__main__" and sys.argv[1] == "tabs_rim_v2":
    print(tabs_rim_v2(sys.argv[2]))


def _reid(n, pre):
    walk(n, lambda x: x.__setitem__("id", pre + x["id"]))
    return n

def index_v6d(src_a, src_c, dst, screen_name="UI_Index"):
    """Index v6d (IDX-001, 14/12 nuit) -> UI_Index : Root > Tabs (WorldTab, LimitedTab + Alert) + Window (Header, CloseButton, Body : Panel (Zone2Tab,
    Cards, ZoneBar, ScrollTrack), ItemPanel, ZonePanel, UnlockedBar, ClaimAllButton).
    Base = vue A (rien à réclamer : UnlockedBar visible, objet CLAIMED). De la vue C : ItemClaimButton et ClaimAllButton (cachés), point « ! » de l'onglet.
    De la vue B : NotFoundLabel (cache, texte NOT FOUND YET pleine largeur). Cards : Template caché (Icon, Silhouette, Alert) + Preview_n (cartes de la maquette)."""
    A = load(src_a); C = load(src_c)
    tree = A["tree"]
    win = next(c for c in tree["children"] if c["name"] == "Window")
    tabs = next(c for c in tree["children"] if c["name"] == "Tabs")
    cwin = next(c for c in C["tree"]["children"] if c["name"] == "Window")
    cbody = next(c for c in cwin["children"] if c["name"] == "Body")
    body = next(c for c in win["children"] if c["name"] == "Body")
    A["images"].update(C["images"])
    # --- Cards : Template + Preview_n
    panel = next(c for c in body["children"] if c["name"] == "Panel")
    cards = next(c for c in panel["children"] if c["name"] == "Cards")
    kids = cards["children"]
    for k, c in enumerate(kids, start=1):
        c["name"] = "Preview_%d" % k; c["cls"] = "TextButton"
    base = kids[0]
    tpl = _reid(copy.deepcopy(base), "T")
    tpl["name"] = "Template"; tpl["hidden"] = True; tpl["x"] = 0; tpl["y"] = 0; tpl["cls"] = "TextButton"
    icon = next(c for c in tpl["children"] if c["name"] == "Icon")
    sil = copy.deepcopy(icon); sil["name"] = "Silhouette"; sil["hidden"] = True
    sil["id"] = "TS" + sil["id"]
    alert = {"id": "TAl", "name": "Alert", "type": "FRAME", "x": 54, "y": 2, "w": 16, "h": 16, "hidden": True, "radius": 8,
             "fills": [{"a": 1, "t": "linear", "stops": [{"p": 0, "c": "#ff6a6a", "a": 1}, {"p": 1, "c": "#e01b1b", "a": 1}], "from": [0.5, 0], "to": [0.5, 1], "ctr": [0.5, 0.5], "ex": [0.5, 1], "ey": [0, 0.5]}],
             "stroke": {"paints": [{"a": 1, "t": "solid", "c": "#1b1b24"}], "w": 1.5, "align": "OUTSIDE"},
             "children": [{"id": "TAl2", "name": "AlertLabel", "type": "TEXT", "x": 0, "y": 0, "w": 16, "h": 16,
                           "stroke": {"paints": [{"a": 1, "t": "solid", "c": "#0d0f16"}], "w": 0.99, "align": "OUTSIDE"},
                           "text": {"chars": "!", "ha": "CENTER", "va": "CENTER", "auto": "NONE",
                                    "segs": [{"s": "!", "font": "Montserrat", "style": "Black", "size": 11, "fills": [{"a": 1, "t": "solid", "c": "#ffffff"}]}]}}]}
    tpl["children"] += [sil, alert]
    # silhouettes dessinées (masque + aplat noir) : une seule image teintée en noir (Roblox n'a pas de masque ; l'aplat cacherait l'icône)
    def flat_sil(x):
        for k, c in enumerate(x.get("children", []) or []):
            if c["name"] == "Silhouette" and c["type"] == "FRAME":
                m = next(g for g in c["children"] if g["name"] == "IconMask")
                f = copy.deepcopy(m["fills"][0]); f["tint"] = "#000000"
                x["children"][k] = {"id": c["id"], "name": "Silhouette", "type": "RECTANGLE", "x": c["x"], "y": c["y"], "w": c["w"], "h": c["h"], "fills": [f]}
            else:
                flat_sil(c)
    flat_sil(cards)
    sil["fills"] = [dict(sil["fills"][0], tint="#000000")]
    cards["children"] = [tpl] + kids
    cards["cls"] = "ScrollingFrame"; cards["scrollY"] = True; cards["clip"] = True
    cards["grid"] = {"cw": round(72 / cards["w"], 5), "ch": round(64 / cards["h"], 5), "px": round(5 / cards["w"], 5), "py": round(5 / cards["h"], 5), "cols": 4}
    # --- ItemPanel : ItemClaimButton (vue C) + NotFoundLabel (vue B), cachés
    ip = next(c for c in body["children"] if c["name"] == "ItemPanel")
    cip = next(c for c in cbody["children"] if c["name"] == "ItemPanel")
    icb = copy.deepcopy(next(c for c in cip["children"] if c["name"] == "ItemClaimButton"))
    icb["hidden"] = True; icb["cls"] = "TextButton"
    ip["children"].append(icb)
    el = next(c for c in ip["children"] if c["name"] == "EarnsLabel")
    nf = _reid(copy.deepcopy(el), "NF")
    nf["name"] = "NotFoundLabel"; nf["x"] = 0; nf["w"] = 149; nf["hidden"] = True
    nf["text"]["chars"] = "NOT FOUND YET"; nf["text"]["segs"][0]["s"] = "NOT FOUND YET"
    ip["children"].append(nf)
    # --- ZonePanel : ClaimButton = bouton
    zp = next(c for c in body["children"] if c["name"] == "ZonePanel")
    next(c for c in zp["children"] if c["name"] == "ClaimButton")["cls"] = "TextButton"
    # --- UnlockedBar (A) + ClaimAllButton (C, même place, caché)
    ub = next(c for c in body["children"] if c["name"] == "UnlockedBar")
    cub = next(c for c in cbody["children"] if c["name"] == "UnlockedBar")
    cab = copy.deepcopy(next(c for c in cub["children"] if c["name"] == "ClaimAllButton"))
    cab["x"] = ub["x"]; cab["y"] = ub["y"]; cab["hidden"] = True; cab["cls"] = "TextButton"
    body["children"].append(cab)
    # --- Zone2Tab = bouton ; onglets WORLD / LIMITED : Alert caché (point rouge du rail)
    next(c for c in panel["children"] if c["name"] == "Zone2Tab")["cls"] = "TextButton"
    al = {"id": "TAb", "name": "Alert", "type": "FRAME", "x": 52, "y": -7, "w": 16, "h": 16, "hidden": True, "radius": 8,
          "fills": alert["fills"], "stroke": alert["stroke"], "children": copy.deepcopy(alert["children"])}
    for t in tabs["children"]:
        t["cls"] = "TextButton"
        a2 = _reid(copy.deepcopy(al), t["name"][:2])
        t["children"].append(a2)
    next(c for c in win["children"] if c["name"] == "CloseButton")["cls"] = "TextButton"
    # --- Root : onglets (rail) + fenêtre, en-tête compris (il dépasse de 9,6 px des deux côtés de la fenêtre)
    hdr = next(c for c in win["children"] if c["name"] == "Header")
    left = tabs["x"]
    right = max(win["x"] + win["w"], win["x"] + hdr["x"] + hdr["w"])
    top = win["y"] + hdr["y"]
    bottom = win["y"] + win["h"]
    root = {"id": "R1", "name": "Root", "type": "FRAME", "x": left, "y": top, "w": round(right - left, 3), "h": round(bottom - top, 3), "children": []}
    tabs["x"] = round(tabs["x"] - left, 3); tabs["y"] = round(tabs["y"] - top, 3)
    win["x"] = round(win["x"] - left, 3); win["y"] = round(win["y"] - top, 3)
    root["children"] = [tabs, win]
    tree["children"] = [root]
    tree.pop("fills", None); tree.pop("clip", None)
    tree["name"] = screen_name
    A["meta"]["name"] = screen_name
    save(A, dst)

if __name__ == "__main__" and sys.argv[1] == "index_v6d":
    index_v6d(sys.argv[2], sys.argv[3], sys.argv[4])


def rewards_fit(path):
    """Récompenses : les textes du Figma débordent de leur cadre de quelques px (nom d'un objet de 74 px dans un cadre de 66, titre d'onglet)
    et les « Day N » mordent le haut de la carte. Le cadre prend la largeur du texte (rendu identique) ; « Day N » descend à y = 0,4 (1,1 px de plus).
    Les « ! » des pastilles restent signalés par le contrôle (hauteur de ligne de la police) : le glyphe tient dans le rond, faux positif connu."""
    d = json.load(open(path, encoding="utf-8"))
    n = [0]
    def walk(x, path_):
        p = path_ + [x["name"]]
        kids = x.get("children") or []
        if x["name"] in ("RewardName", "RewardSpeed", "TabLabel") and len(kids) == 1 and kids[0].get("text"):
            c = kids[0]
            if c["w"] > x["w"] + 0.05 and c["x"] < 0:
                x["x"] = round(x["x"] + c["x"], 3); x["w"] = round(c["w"], 3); c["x"] = 0; n[0] += 1
        if x["name"] == "DayLabel" and len(kids) == 1 and kids[0].get("text") and kids[0]["y"] < 0.35:
            kids[0]["y"] = 0.4; n[0] += 1
        for c in kids: walk(c, p)
    walk(d["tree"], [])
    json.dump(d, open(path, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print("rewards_fit : %d ajustements" % n[0])

if __name__ == "__main__" and sys.argv[1] == "rewards_fit":
    rewards_fit(sys.argv[2])


def admin_fit_views(path):
    """Admin : f2r_fit_boxes sur une vue par section visible (les sections sont cachées sauf Give)."""
    import subprocess, tempfile
    d = load(path)
    views = []
    tmp = tempfile.mkdtemp(prefix="adm_views_")
    secs = [c["name"] for c in _find(d["tree"], "Body")["children"] if c["name"].endswith("Section")]
    for s in secs:
        v = copy.deepcopy(d)
        for c in _find(v["tree"], "Body")["children"]:
            if c["name"].endswith("Section"): c["hidden"] = (c["name"] != s)
        p = os.path.join(tmp, "v_%s.json" % s); save(v, p); views.append(p)
    here = os.path.dirname(os.path.abspath(__file__))
    r = subprocess.run([sys.executable, "-X", "utf8", os.path.join(here, "f2r_fit_boxes.py"), path, path] + views, capture_output=True, text=True, encoding="utf-8", cwd=here)
    print(r.stdout.strip().splitlines()[-1] if r.stdout.strip() else r.stderr[-300:])

if __name__ == "__main__" and sys.argv[1] == "admin_fit_views":
    admin_fit_views(sys.argv[2])
