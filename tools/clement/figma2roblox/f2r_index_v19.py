#!/usr/bin/env python
"""Index v19 version A v2 (validée par Clément le 16/12, Figma 1348:4294 zone 1, 1348:5436 zone 2) -> data/idx19_ready.json, puis retouche des scripts générés.

  python -I -X utf8 f2r_index_v19.py prep           # data/idx18_base.json (socle v18c) + data/idx19_secs_raw.json (v19) -> data/idx19_ready.json (+ data/images_idx19.json)
  python -I -X utf8 f2r_index_v19.py post <luau>... # après f2r_convert.py : liste qui défile zone par zone (UIListLayout, sections à hauteur de rangées)
  python -I -X utf8 f2r_index_v19.py digests <json> # empreintes (une par noeud) pour comparer à la maquette (voir « verif » plus bas)

Ce qui change depuis la v18c (tâche IDX-001, « Résultat v19 » et « Mise à jour v19 ») :
  - ItemPanel sans Rarity ni ClaimedLabel, objet agrandi (141 x 70), « EARNS » et « $11/s » côte à côte (espace) ;
  - ZonePanel (frère de ItemPanel, en bas à droite) : ZonePrizeLabel, PrizeIcon.Icon, ZonePrizeName, ClaimButton (Label, Dim, PrizeLock) ;
  - ZoneHeader (92 px de large, à gauche des cartes) = ZoneIcon, ZoneName, ZoneCount (racine) ; ni ZoneBar ni ZonePercent ;
  - cartes 70 x 64 sur 4 colonnes (écart 4), section = 3 rangées 200 px + 4 px d'écart = 204 ; 4 rangées = 272.
Socle v18c gardé : onglets WORLD / LIMITED / MUTATIONS (Relief / Pressed), UNLOCKED, états cachés de la v17 (ClaimAllButton, ItemClaimButton, NotFoundLabel, Alert).
Sources lues dans Figma le 16/12 par use_figma (extracteur f2r_tool/ex) :
  data/idx19_secs_raw.json : modèle ZoneSection (1348:4328) et ZoneSection_1 / _2 (1348:4369 / 1348:4532), sous-arbres identiques dédupliqués
                             (T = tableau, c = indices des enfants) ; empreintes de contrôle : modèle f758a175, zone 1 eb1387c3, zone 2 bbedf7a8 ;
  le reste du cadre (Window, Tabs, UnlockedBar : identiques à la v18c) vient de data/idx18_base.json ; ItemPanel et ZonePanel sont écrits ci-dessous
  d'après la lecture de 1348:4294 ; `figma_like()` rebâtit le cadre tel que Figma le donne pour que `digests` le compare noeud par noeud.
"""
import copy, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import f2r_prep as PR
import f2r_index_v18 as V18

DATA = os.path.join(HERE, "data")
SEC_H = 204.0     # section de 3 rangées : 200 de contenu + 4 d'écart (la section porte son écart, sans Padding)
LIST_W = 394.0
LIST_H = 200.0
child, find, box = V18.child, V18.find, V18.box

H = {"lock": "cc4074692c21b9d918366774ce1f92d6f0bf6483", "wrench": "2e08c17ceabd554aae43f77a068e1575f55ca59e", "patt": "214bdeef748053e1c63765b14e2ec51104a10e3c",
     "choc": "5b558fb5786928de3f204e6e7f91db2f061d6bc0", "rays": "799494ab615c217939d438972a0e945fd8170734"}


def expand(raw, i):
    n = dict(raw["T"][i])
    c = n.pop("c", None)
    if c is not None:
        n["children"] = [expand(raw, j) for j in c]
    return n


def reid(n, pre):
    cnt = [0]
    def f(x):
        cnt[0] += 1
        x["id"] = "%s%d" % (pre, cnt[0])
    PR.walk(n, f)


def solid(c, a=1):
    return {"a": a, "t": "solid", "c": c}


def text_node(name, x, y, w, h, chars, size, color, sw, ha="CENTER", va="CENTER", auto="NONE", fx=None):
    n = {"name": name, "type": "TEXT", "x": x, "y": y, "w": w, "h": h,
         "stroke": {"paints": [solid("#0d0f16")], "w": sw, "align": "OUTSIDE"}}
    if fx:
        n["fx"] = fx
    n["text"] = {"chars": chars, "ha": ha, "va": va, "auto": auto,
                 "segs": [{"s": chars, "font": "Montserrat", "style": "Black", "size": size, "fills": [solid(color)]}]}
    return n


def img_rect(name, x, y, w, h, hash_, scale="FIT", a=1):
    return {"name": name, "type": "RECTANGLE", "x": x, "y": y, "w": w, "h": h, "fills": [{"a": a, "t": "image", "hash": hash_, "scale": scale}]}


def item_panel(old):
    """ItemPanel v19 (Figma 1348:5402) : 149 x 124, objet 141 x 70, nom en haut, EARNS $11/s, mutations ; plus de Rarity ni de ClaimedLabel."""
    ip = {k: v for k, v in old.items() if k != "children"}
    ip.pop("id", None)
    ip.update(x=425, y=6, w=149, h=124)
    bi0 = child(old, "BigIcon")
    bi = {k: v for k, v in bi0.items() if k != "children"}
    bi.update(x=4, y=19, w=141, h=70)
    rays = {"name": "Rays", "type": "RECTANGLE", "x": -8.5, "y": -33.5, "w": 158, "h": 137, "fills": [{"a": 0.5, "t": "image", "hash": H["rays"], "scale": "FILL"}]}
    shine = {"name": "Shine", "type": "VECTOR", "x": 0, "y": 0, "w": 141, "h": 70, "fills": [{"a": 0.1, "t": "solid", "c": "#ffffff"}], "vector": True}
    bi["children"] = [rays, shine, img_rect("Icon", 35.5, 0, 70, 70, H["choc"])]
    ip["children"] = [bi,
                      text_node("ItemName", 7, 3, 135, 15, "Dubai Chocolate", 12, "#ffffff", 1),
                      text_node("EarnsLabel", 39, 92, 41, 13, "EARNS", 11, "#ffffff", 0.9, auto="WIDTH_AND_HEIGHT"),
                      text_node("EarnsValue", 83, 92, 27, 13, "$11/s", 11, "#8dff4a", 0.9, auto="WIDTH_AND_HEIGHT"),
                      text_node("DetailMutations", 7, 107, 135, 14, "Shiny · Gold", 11, "#ffffff", 0.9, va="TOP")]
    return ip


def zone_panel():
    """ZonePanel (Figma 1348:6578) : 149 x 124 sous ItemPanel ; état zone 1 (WRENCH, LOCKED)."""
    r1 = {"name": "Rectangle 1", "type": "RECTANGLE", "x": 0, "y": 0, "w": 133, "h": 44, "fills": [solid("#467b25")],
          "stroke": {"paints": [solid("#000000")], "w": 2.44, "align": "OUTSIDE"}, "radius": 2.42}
    r2 = {"name": "Rectangle 2", "type": "RECTANGLE", "x": 0, "y": 0, "w": 133, "h": 39,
          "fills": [{"a": 1, "t": "linear", "stops": [{"p": 0, "c": "#48ff14", "a": 1}, {"p": 1, "c": "#9aff09", "a": 1}], "from": [0.5, 1], "to": [0.5, 0], "ctr": [0.5, 0.5], "ex": [0.5, 0], "ey": [1, 0.5]}],
          "stroke": {"paints": [{"a": 1, "t": "linear", "stops": [{"p": 0, "c": "#9aff09", "a": 1}, {"p": 1, "c": "#ffffff", "a": 0.75}], "from": [0.5, 0], "to": [0.5, 1], "ctr": [0.5, 0.5], "ex": [0.5, 1], "ey": [0, 0.5]}], "w": 2.44, "align": "INSIDE"},
          "radius": 2.42}
    r3 = {"name": "Rectangle 3", "type": "RECTANGLE", "x": 0, "y": 0, "w": 133, "h": 39, "fills": [{"a": 0.5, "t": "image", "hash": H["patt"], "scale": "TILE", "sf": 0.034}], "radius": 2.42}
    lab = text_node("Label", 12, 0, 125, 39, "LOCKED", 13, "#ffffff", 1.599, fx=[{"t": "drop", "c": "#000000", "a": 1, "ox": 0, "oy": 1.3, "blur": 0, "spread": 0}])
    dim = {"name": "Dim", "type": "RECTANGLE", "x": 0, "y": 0, "w": 133, "h": 44, "fills": [solid("#05070d", 0.5)], "radius": 2.42}
    lock = img_rect("PrizeLock", 29.5, 15, 14, 14, H["lock"])
    cb = {"name": "ClaimButton", "type": "FRAME", "x": 8, "y": 76, "w": 133, "h": 44, "children": [r1, r2, r3, lab, dim, lock]}
    pi = {"name": "PrizeIcon", "type": "FRAME", "x": 56.5, "y": 18, "w": 36, "h": 36, "children": [img_rect("Icon", 0, 0, 36, 36, H["wrench"])]}
    return {"name": "ZonePanel", "type": "FRAME", "x": 425, "y": 134, "w": 149, "h": 124, "fills": [solid("#0a0d18", 0.85)], "radius": 6,
            "children": [text_node("ZonePrizeLabel", 7, 4, 135, 13, "ZONE 1 PRIZE", 11, "#ffd91c", 1.1),
                         pi,
                         text_node("ZonePrizeName", 7, 56, 135, 16, "WRENCH", 13, "#ffffff", 1.4),
                         cb]}


IDS = {"ItemPanel": "1348:5402", "BigIcon": "1348:5403", "Rays": "1348:5404", "Shine": "1348:5405", "ItemName": "1348:5407", "EarnsLabel": "1348:5409",
       "EarnsValue": "1348:5410", "DetailMutations": "1348:5412", "ZonePanel": "1348:6578", "ZonePrizeLabel": "1348:6589", "PrizeIcon": "1348:6590",
       "ZonePrizeName": "1348:6592", "ClaimButton": "1348:6593", "Rectangle 1": "1348:6594", "Rectangle 2": "1348:6595", "Rectangle 3": "1348:6596",
       "Label": "1348:6597", "Dim": "1348:6598", "PrizeLock": "1348:6599"}


def give_ids(n, pre):
    """Identifiants de Figma (attribut F2R) pour ItemPanel et ZonePanel ; un id synthétique pour ce que Figma n'a pas lu."""
    cnt = [0]
    def f(x):
        if "id" not in x:
            cnt[0] += 1
            x["id"] = IDS.get(x["name"]) if x["name"] in IDS and not (x["name"] == "Icon") else "%s%d" % (pre, cnt[0])
    PR.walk(n, f)
    for x in (n.get("children") or []):
        pass


def figma_like(base, raw):
    """Le cadre 1348:4294 tel que Figma le donne (sections lues en PRUNE) : socle v18c corrigé, sans conversion. Sert à `digests`."""
    tree = copy.deepcopy(base["tree"])
    tree["name"] = "A · en-tête à gauche · zone 1 (Mini Mart à l'écran) · 844×390"
    win = child(tree, "Window"); body = child(win, "Body"); panel = child(body, "Panel")
    lst = child(panel, "List"); lst["h"] = LIST_H
    content = child(lst, "Content")
    content.update(w=388, h=1288)
    pruned = [{"name": "ZoneSection_%d" % n, "type": "FRAME", "x": 0, "y": y, "w": 388, "h": hh, "pruned": True}
              for n, y, hh in ((1, 0, 200), (2, 204, 200), (3, 408, 200), (4, 612, 200), (5, 816, 200), (6, 1020, 268))]
    content["children"] = [expand(raw, raw["roots"]["model"])] + pruned
    st = child(panel, "ScrollTrack"); st["h"] = LIST_H
    ip = child(body, "ItemPanel")
    body["children"][body["children"].index(ip)] = item_panel(ip)
    body["children"].append(zone_panel())
    give_ids(tree, "V19_")
    pi = child(child(body, "ItemPanel"), "BigIcon")
    child(pi, "Icon")["id"] = "1348:5406"
    child(child(child(body, "ZonePanel"), "PrizeIcon"), "Icon")["id"] = "1348:6591"
    return tree


# ---------------------------------------------------------------------------------------------------------------- empreintes (contrôle de la copie)
def _canon(v):
    if isinstance(v, float) and v.is_integer():
        return int(v)
    if isinstance(v, dict):
        return {k: _canon(x) for k, x in sorted(v.items())}
    if isinstance(v, list):
        return [_canon(x) for x in v]
    return v


def fnv(s):
    h = 0x811c9dc5
    for ch in s:
        h ^= ord(ch)
        h = (h * 0x01000193) & 0xffffffff
    return "%x" % h


def digests(tree):
    """[chemin, empreinte] par noeud ; chemin = noms (avec #k pour les homonymes d'un même parent) ; empreinte = FNV-1a du JSON trié, sans id ni enfants."""
    out = []
    def rec(n, path):
        own = {k: v for k, v in n.items() if k not in ("id", "children", "cls", "grid", "pruned_", "scrollY", "clip_")}
        out.append([path, fnv(json.dumps(_canon(own), ensure_ascii=False, separators=(",", ":")))])
        seen = {}
        for c in n.get("children") or []:
            k = seen.get(c["name"], 0); seen[c["name"]] = k + 1
            rec(c, path + "/" + c["name"] + ("#%d" % k if k else ""))
    rec(tree, tree["name"][:1])
    return out


def verif():
    base = PR.load(os.path.join(DATA, "idx18_base.json"))
    raw = json.load(open(os.path.join(DATA, "idx19_secs_raw.json"), encoding="utf-8"))
    for p, d in digests(figma_like(base, raw)):
        print(p, d)


# ---------------------------------------------------------------------------------------------------------------- prep
def section_common(sec, drop_template=False):
    """Réglages communs du modèle et des aperçus : hauteur au pas de la liste, cartes = boutons, grille 4 colonnes."""
    sec["h"] = SEC_H
    cards = child(sec, "Cards")
    if drop_template:
        cards["children"] = [c for c in cards["children"] if not (c["name"] == "Template" and c.get("hidden"))]
    cards["grid"] = {"cw": round(70 / cards["w"], 5), "ch": round(64 / cards["h"], 5), "px": round(4 / cards["w"], 5), "py": round(4 / cards["h"], 5), "cols": 4}
    for c in cards.get("children") or []:
        c["cls"] = "TextButton"
        for k in c.get("children") or []:
            if k["name"] == "ItemName" and k.get("text"):
                k["ts_range"] = [10, 10, 26.0]
            elif k["name"] == "Rarity" and k.get("text"):
                k["ts_range"] = [8, 10, 12.0]
    V18.flat_sil(sec)


def model_section(raw):
    """Modèle caché que le code clone : la structure d'une section de 3 rangées (ZoneSection_2 de la maquette) sans cartes, avec son Template.
    Le modèle de Figma (1348:4328) n'a qu'une rangée de 64 px et un en-tête de 64 px : on le met au gabarit des sections (200 px), même construction."""
    s2 = expand(raw, raw["roots"]["s2"])
    fm = expand(raw, raw["roots"]["model"])
    m = copy.deepcopy(s2)
    m["name"] = "ZoneSection"; m["hidden"] = True
    cards = child(m, "Cards")
    cards["children"] = [child(fm and child(fm, "Cards"), "Template")]
    # le Template du modèle de Figma fait 72 x 64 : on garde sa construction (pas de grille : la cellule fait 70 x 64)
    return m


def zone_claim_button(zp):
    cb = child(zp, "ClaimButton")
    cb["cls"] = "TextButton"
    PR.rim_recipe(cb)


def v17_graft(d):
    """Remet les états cachés de la v17 comme en v18c ; ItemClaimButton n'a plus de ClaimedLabel où se poser : bas du ItemPanel, sous l'objet."""
    vc = json.load(open(V18.V17_CACHES, encoding="utf-8"))
    nodes = {k: copy.deepcopy(v) for k, v in vc["nodes"].items()}
    d["images"].update({h: e for h, e in vc["images"].items() if h not in d["images"]})
    tree = d["tree"]
    for tab in ("WorldTab", "LimitedTab"):
        t = find(tree, tab); a = nodes[tab + ".Alert"]
        a["x"], a["y"] = round(t["w"] - 12, 3), -7
        t["children"].append(a)
    tpl = find(find(tree, "ZoneSection"), "Template"); a = nodes["Template.Alert"]
    a["x"], a["y"] = round(tpl["w"] - 18, 3), 2
    tpl["children"].append(a)
    body = find(tree, "Body"); ub = child(body, "UnlockedBar"); ca = nodes["ClaimAllButton"]
    box(ca, ub["x"], ub["y"], ub["w"], ub["h"])
    face = ub["h"] - 5
    for c in ca["children"]:
        if c["name"] == "Rectangle 1":
            box(c, 0, 0, ub["w"], ub["h"])
        elif c["name"] in ("Rectangle 2", "Rim", "Rectangle 3"):
            box(c, 0, 0, ub["w"], face)
        elif c["name"] == "Label":
            cnt = child(ub, "Counter"); box(c, cnt["x"], 0, cnt["w"], face)
        elif c["name"] == "BookIcon":
            bi = child(ub, "BookIcon"); box(c, bi["x"], bi["y"], bi["w"], bi["h"])
    body["children"].insert(body["children"].index(ub) + 1, ca)
    # CLAIM par objet (caché) : plus de ClaimedLabel où se poser ; bas du panneau de 124 px (colonne de 135, 40 px de haut comme en v18c) : il recouvre
    # le bas de la plaque de l'objet (7 px) et la ligne EARNS / mutations, que le code cache quand le bouton est visible (à confirmer par Clément)
    ip = child(body, "ItemPanel"); ic = nodes["ItemClaimButton"]
    h = 40.0
    dx = (135 - ic["w"]) / 2
    box(ic, 7, ip["h"] - h - 2, 135, h)
    for c in ic["children"]:
        if c["name"] == "Rectangle 1":
            box(c, 0, 0, 135, h)
        elif c["name"] in ("Rectangle 2", "Rim", "Rectangle 3"):
            box(c, 0, 0, 135, h - 5)
        elif c["name"] == "Label":
            box(c, 0, 1, 135, c["h"])
        else:
            box(c, c["x"] + dx, c["y"] - 2, c["w"], c["h"])
    ip["children"].append(ic)
    nf = nodes["NotFoundLabel"]; el = child(ip, "EarnsLabel")
    box(nf, 0, el["y"], ip["w"], el["h"])
    ip["children"].append(nf)
    return len(nodes)


def prep():
    base = PR.load(os.path.join(DATA, "idx18_base.json"))
    raw = json.load(open(os.path.join(DATA, "idx19_secs_raw.json"), encoding="utf-8"))
    tree = figma_like(base, raw)
    base["tree"] = tree
    base["meta"].update(rootId="1348:4294", name="UI_Index v19 A v2 (IDX-001) · zone 1 · 844×390")
    base["meta"]["prune"] = base["meta"]["prune"]
    for h, e in raw["images"].items():
        pass
    win = child(tree, "Window"); tabs = child(tree, "Tabs")
    body = child(win, "Body"); panel = child(body, "Panel")
    lst = child(panel, "List"); content = child(lst, "Content")
    # « EARNS » et « $11/s » dépassent de 0,5 et 1,2 px leur boîte de Figma (Roblox les rétrécirait) : boîtes élargies autour du même centre, sans chevauchement
    ip_ = child(body, "ItemPanel"); el_, ev_ = child(ip_, "EarnsLabel"), child(ip_, "EarnsValue")
    # 16/12, DEV : Studio monte les textes à 13 px et « EARNS » touchait « $1.0/s ». Écart garanti : EARNS à droite de sa boîte, la valeur à gauche de la
    # sienne, 4 px entre les deux boîtes (centre de l'écart à x = 77) ; la valeur longue ($999.99T/s) rétrécit dans sa boîte au lieu de toucher EARNS.
    box(el_, 7, el_["y"], 68, el_["h"]); box(ev_, 79, ev_["y"], 63, ev_["h"])
    el_["text"]["ha"] = "RIGHT"; ev_["text"]["ha"] = "LEFT"
    old_model = child(content, "ZoneSection")
    # --- aperçus : zones 1 et 2 de la maquette (le code remplit tout le reste)
    previews = []
    for n, key in ((1, "s1"), (2, "s2")):
        s = expand(raw, raw["roots"][key])
        assert s["name"] == "ZoneSection_%d" % n
        reid(s, "Z%d_" % n)
        s["name"] = "Preview_Zone%d" % n
        pr = child(content, "ZoneSection_%d" % n)
        s["x"] = round(content["x"] + pr["x"], 3); s["y"] = round(content["y"] + pr["y"], 3)
        section_common(s, drop_template=True)
        previews.append(s)
    tpl = model_section(raw)
    reid(tpl, "M_")
    tpl["x"] = round(content["x"], 3); tpl["y"] = round(content["y"], 3)
    section_common(tpl)
    lst["children"] = [tpl] + previews
    lst["cls"] = "ScrollingFrame"; lst["scrollY"] = True; lst["clip"] = True
    zp = child(body, "ZonePanel")
    zone_claim_button(zp)
    for t in tabs["children"]:
        t["cls"] = "TextButton"
    child(win, "CloseButton")["cls"] = "TextButton"
    hdrw = child(win, "Header")
    left = tabs["x"]
    right = max(win["x"] + win["w"], win["x"] + hdrw["x"] + hdrw["w"])
    top = win["y"] + hdrw["y"]
    bottom = max(win["y"] + win["h"], tabs["y"] + tabs["h"])
    root = {"id": "R1", "name": "Root", "type": "FRAME", "x": left, "y": top, "w": round(right - left, 3), "h": round(bottom - top, 3), "children": []}
    for c in (tabs, win):
        c["x"] = round(c["x"] - left, 3); c["y"] = round(c["y"] - top, 3)
    root["children"] = [tabs, win]
    tree["children"] = [root]
    tree.pop("fills", None); tree.pop("clip", None)
    tree["name"] = "UI_Index"
    base["meta"]["name"] = "UI_Index"
    out = os.path.join(DATA, "idx19_ready.json")
    PR.save(base, out)
    PR.RIM_FRAME[0] = True
    n2 = PR.two_states(out, {"Tabs"})
    n3 = PR.tabs_rim_v2(out)
    d = PR.load(out)
    n4 = v17_graft(d)
    # images : un seul document propre à l'Index v19 (images_daily.json n'est pas touché)
    for h, e in raw["images"].items():
        pass
    PR.save(d, out)
    imgs = json.load(open(os.path.join(DATA, "images_idx18.json"), encoding="utf-8"))
    json.dump(imgs, open(os.path.join(DATA, "images_idx19.json"), "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
    print("écrit %s : onglets à deux états %s, liseré v2 %s, aperçus %d, états cachés de la v17 remis %d" % (out, n2, n3, len(previews), n4))


# ---------------------------------------------------------------------------------------------------------------- post
LIST_LAYOUT = V18.LIST_LAYOUT


def _num(v):
    s = ("%.5f" % v).rstrip("0").rstrip(".")
    return s if s not in ("", "-0") else "0"


def _tint_header(lines):
    """Motif de l'en-tête de zone (Figma : Rectangle 3 en OVERLAY 50 %, losanges fins plus foncés que l'aplat). Le PNG de Figma (214bdeef) n'est pas publié :
    le code lit le Quilt, un gris opaque. Sans teinte, ce gris délave le vert / le rouge (mesure sur la planche DEV : B 96 au lieu de 55). Comme pour
    les onglets (_tint_blended_image) : image teintée de la couleur moyenne du dégradé, ramenée à sa composante la plus forte ; transparence 0,7 et tuile x 2 (moyenne 0,95 de l'aplat, lignes à 0,7 ; Figma : 0,97 et 0,6)."""
    n = 0; in_hdr = False; cols = None
    for i, ln in enumerate(lines):
        if 'n="ZoneHeader"' in ln:
            in_hdr = True; cols = None; continue
        if not in_hdr:
            continue
        if cols is None and "ColorSequence.new" in ln and "UIGradient" in ln:
            cols = re.findall(r'Color3\.fromHex\("#([0-9a-fA-F]{6})"\)', ln)
            continue
        if 'n="Rectangle 3",c="ImageLabel"' in ln:
            if not cols:
                raise SystemExit("ZoneHeader : dégradé de Rectangle 2 introuvable")
            rgb = [[int(c[j:j + 2], 16) for j in (0, 2, 4)] for c in cols]
            mean = [sum(c[k] for c in rgb) / len(rgb) for k in range(3)]
            mx = max(mean)
            tint = "#%02x%02x%02x" % tuple(int(round(v / mx * 255)) for v in mean)
            ln2 = ln.replace('ImageTransparency=0.5,', 'ImageColor3=Color3.fromHex("%s"),ImageTransparency=0.7,' % tint, 1)
            if ln2 == ln:
                raise SystemExit("ZoneHeader : ImageTransparency=0.5 introuvable : " + ln[:160])
            # Le Quilt a deux fois plus de losanges par tuile que le PNG de Figma : tuile x 2 pour retrouver le même espacement
            ln2, kt = re.subn(r'TileSize=UDim2\.new\(([-\d.e]+),0,([-\d.e]+),0\)', lambda m: 'TileSize=UDim2.new(%s,0,%s,0)' % (_num(float(m.group(1)) * 2), _num(float(m.group(2)) * 2)), ln2, count=1)
            if not kt:
                raise SystemExit("ZoneHeader : TileSize introuvable : " + ln[:160])
            lines[i] = ln2; n += 1; in_hdr = False
    return n


def post(path):
    """List : CanvasSize 0 + AutomaticCanvasSize Y + UIListLayout ; ZoneSection et Preview_ZoneN : largeur de List, hauteur en échelle de la
    largeur (SizeConstraint RelativeXX : la hauteur ne dépend plus du canvas), LayoutOrder = numéro de zone. Hauteur = rangées x 68 (3 rangées 204)."""
    src = open(path, encoding="utf-8").read()
    lines = src.split("\n")
    n_list = n_sec = 0
    n_hdr = _tint_header(lines)
    for i, ln in enumerate(lines):
        m = re.match(r'^(\s*)\{n="List",c="ScrollingFrame",(.*)$', ln)
        if m:
            ln2 = re.sub(r'CanvasSize=UDim2\.new\([^)]*\)(,AutomaticCanvasSize=Enum\.AutomaticSize\.Y)?', 'CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y', ln, count=1)
            if "k={" not in ln2:
                raise SystemExit("List sans k={ sur sa ligne : format inattendu")
            ln2 = ln2.replace("k={", "k={\n%s\t\t%s," % (m.group(1), LIST_LAYOUT), 1) if ln2.rstrip().endswith("k={") else ln2
            lines[i] = ln2
            n_list += 1
            continue
        m = re.match(r'^(\s*)\{n="(ZoneSection|Preview_Zone(\d))",c="Frame",', ln)
        if m:
            order = int(m.group(3) or 0)
            ln2, k = re.subn(r'Size=UDim2\.new\(([-\d.e]+),0,([-\d.e]+),0\)', lambda mm: 'Size=UDim2.new(%s,0,%s,0),SizeConstraint=Enum.SizeConstraint.RelativeXX,LayoutOrder=%d'
                             % (mm.group(1), _num(float(mm.group(1)) * SEC_H / 388.0), order), ln, count=1)
            if not k:
                raise SystemExit("Size introuvable : " + ln[:120])
            lines[i] = ln2
            n_sec += 1
    out = "\n".join(lines)
    if n_list != 1:
        raise SystemExit("List trouvée %d fois dans %s" % (n_list, path))
    open(path, "w", encoding="utf-8", newline="\n").write(out)
    print("post %s : List (UIListLayout, canvas automatique) + %d section(s) en largeur de List + %d motif(s) d'en-tête teinté(s)" % (os.path.basename(path), n_sec, n_hdr))


if __name__ == "__main__":
    if sys.argv[1] == "prep":
        prep()
    elif sys.argv[1] == "verif":
        verif()
    elif sys.argv[1] == "post":
        for p in sys.argv[2:]:
            post(p)
