#!/usr/bin/env python
"""f2r_plan.py : JSON Figma (figma_extract.js) -> plan d'instances Roblox.

Module partagé par f2r_convert.py (écrit le Luau) et f2r_render.py (dessine le PNG) : le rendu montre
donc ce que le script Roblox construira, pas une copie du JSON. Aucune dépendance hors Pillow (lecture
de la taille des images) et la bibliothèque standard.

Un « nœud du plan » est un dict :
  name, cls, figma_id, box=(x, y, w, h) en px Figma dans le parent, parent=(pw, ph), rot (degrés Roblox,
  sens horaire), visible, clip, bg=(hex, transparence) | None, grad={stops:[(pos, hex, transp)], rot} | None,
  corner (échelle UICorner) | None, strokes=[{kind: border|text, color, transp, thick, pos, join, grad}],
  image={key, scale_type, transp, tile, color} | None, text={...} | None, padding=(l, r, t, b) | None,
  aspect (UIAspectRatioConstraint) | None, anchor (0 ou 0.5), kids=[...]
Les nœuds fabriqués par l'outil portent le préfixe F2R_ (ombres, remplissages en plus) : le code du jeu
ne doit jamais les lire.
"""
import json
import math
import os

# --- constantes de calibrage Figma -> Roblox (à mesurer une fois dans Studio, voir README) -------------
CALIB = {
    "text_k": 1.0,          # TextSize Roblox = taille Figma x text_k (arrondie à l'entier : TextSize est un entier)
    "line_natural": 1.2,    # hauteur de ligne naturelle de la police, en fraction du corps (LineHeight = lh Figma / line_natural)
    "text_stroke_k": 1.0,   # UIStroke de texte (ScaledSize) : Thickness = épaisseur Figma / corps Figma x text_stroke_k
    "frame_stroke_k": 1.0,  # UIStroke de cadre (FixedSize) : Thickness = épaisseur Figma en px x frame_stroke_k
    "corner_k": 1.0,        # UICorner : échelle = rayon Figma / plus petit côté x corner_k
}

FONT_FILES = {
    "Montserrat": "rbxasset://fonts/families/Montserrat.json",
    "Luckiest Guy": "rbxasset://fonts/families/LuckiestGuy.json",
    "Fredoka One": "rbxasset://fonts/families/FredokaOne.json",
}
WEIGHTS = {
    "Thin": "Thin", "Extra Light": "ExtraLight", "ExtraLight": "ExtraLight", "Light": "Light", "Regular": "Regular",
    "Medium": "Medium", "Semi Bold": "SemiBold", "SemiBold": "SemiBold", "Bold": "Bold", "Extra Bold": "ExtraBold",
    "ExtraBold": "ExtraBold", "Black": "Heavy",
}
SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"  # étoile (STAR) : texture de particule livrée avec le client


def hex_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def clamp01(v):
    return max(0.0, min(1.0, v))


class Ctx:
    def __init__(self, image_dir=None, calib=None, ref_width=None, button_names=None):
        self.calib = dict(CALIB)
        self.calib.update(calib or {})
        self.image_dir = image_dir
        self.ref_width = ref_width
        self.frame_width = None
        self.button_names = button_names or {}
        self.warnings = {}
        self.images = {}  # clé (8 car. du hash) -> {"w", "h", "names": set, "visible": bool}
        self.merged = []  # (frame, texte) fusionnés en un TextLabel
        self._sizes = {}

    def warn(self, msg):
        self.warnings[msg] = self.warnings.get(msg, 0) + 1

    def px(self):
        """Facteur appliqué aux tailles fixes (texte, contours) : ref_width / largeur du cadre."""
        if self.ref_width and self.frame_width:
            return self.ref_width / self.frame_width
        return 1.0

    def image_size(self, key):
        if key not in self._sizes:
            size = None
            if self.image_dir:
                p = os.path.join(self.image_dir, key + ".png")
                if os.path.exists(p):
                    try:
                        from PIL import Image
                        with Image.open(p) as im:
                            size = im.size
                    except Exception:
                        size = None
            self._sizes[key] = size
        return self._sizes[key]


# --- dégradés -------------------------------------------------------------------------------------------
def _interp(stops, t):
    """stops : [(pos, (r, g, b), alpha)] triés ; valeur interpolée en t."""
    if t <= stops[0][0]:
        return stops[0][1], stops[0][2]
    if t >= stops[-1][0]:
        return stops[-1][1], stops[-1][2]
    for (p0, c0, a0), (p1, c1, a1) in zip(stops, stops[1:]):
        if p0 <= t <= p1:
            k = 0 if p1 == p0 else (t - p0) / (p1 - p0)
            return tuple(c0[i] + (c1[i] - c0[i]) * k for i in range(3)), a0 + (a1 - a0) * k
    return stops[-1][1], stops[-1][2]


def linear_gradient(fill, w, h, alpha_mul):
    """Figma linéaire -> UIGradient : {stops:[(pos, hex, transparence)], rot}. Le sens vient des points
    from/to (normalisés), les positions sont recalées sur la projection de la boîte comme le fait Roblox."""
    fx, fy = fill["from"]
    tx, ty = fill["to"]
    p0 = (fx * w, fy * h)
    dx, dy = tx * w - p0[0], ty * h - p0[1]
    length = math.hypot(dx, dy)
    if length < 1e-6:
        return None
    ux, uy = dx / length, dy / length
    projs = [(cx - p0[0]) * ux + (cy - p0[1]) * uy for cx, cy in ((0, 0), (w, 0), (0, h), (w, h))]
    tmin, tmax = min(projs), max(projs)
    span = max(tmax - tmin, 1e-6)
    raw = [(((s["p"] * length) - tmin) / span, hex_rgb(s["c"]), s["a"]) for s in fill["stops"]]
    raw.sort(key=lambda s: s[0])
    pts = sorted({0.0, 1.0} | {clamp01(p) for p, _, _ in raw})
    out = []
    last = -1.0
    for t in pts:
        c, a = _interp(raw, t)
        if t - last < 1e-4 and out:
            t = last + 1e-4
        last = t
        out.append((round(t, 4), "#%02x%02x%02x" % tuple(int(round(v)) for v in c), round(1 - clamp01(a * alpha_mul), 3)))
    out[-1] = (1.0, out[-1][1], out[-1][2])
    return {"stops": out, "rot": round(math.degrees(math.atan2(dy, dx)), 2)}


# --- conversion -----------------------------------------------------------------------------------------
def new_node(name, cls, box, parent, figma_id=None):
    return {
        "name": name, "cls": cls, "figma_id": figma_id, "box": tuple(box), "parent": tuple(parent), "rot": 0.0,
        "anchor": 0, "visible": True, "clip": False, "bg": None, "grad": None, "corner": None, "strokes": [],
        "image": None, "text": None, "padding": None, "aspect": None, "kids": [],
    }


def corner_scale(radius, w, h, ctx, name):
    if radius is None:
        return None
    if radius == "ellipse":
        return 0.5
    if isinstance(radius, list):
        if len(set(radius)) > 1:
            ctx.warn("coins de rayons différents (UICorner n'en a qu'un) : moyenne utilisée")
        radius = sum(radius) / len(radius)
    if radius <= 0:
        return None
    return round(min(0.5, radius / max(min(w, h), 1e-6) * ctx.calib["corner_k"]), 5)


def apply_fill(pn, fill, w, h, eff, ctx, base=True):
    """Pose un remplissage Figma sur un nœud du plan. Renvoie True si c'est une image."""
    a = fill["a"] * eff
    t = fill["t"]
    if fill.get("bm"):
        ctx.warn("mode de fusion %s ignoré (Roblox n'en a pas)" % fill["bm"])
    if t == "solid":
        pn["bg"] = (fill["c"], round(1 - clamp01(a), 3))
    elif t == "linear":
        g = linear_gradient(fill, w, h, a)
        pn["bg"] = ("#ffffff", 0.0)
        pn["grad"] = g
    elif t == "image":
        key = fill["hash"][:8]
        sz = ctx.image_size(key)
        im = {"key": key, "scale_type": "Crop", "transp": round(1 - clamp01(a), 3), "tile": None, "color": "#ffffff"}
        sc = fill.get("scale")
        if sc == "FIT":
            im["scale_type"] = "Fit"
        elif sc == "TILE":
            im["scale_type"] = "Tile"
            sf = fill.get("sf") or 1.0
            iw, ih = sz if sz else (w, h)
            im["tile"] = (iw * sf / max(w, 1e-6), ih * sf / max(h, 1e-6))
        if fill.get("filters"):
            ctx.warn("filtres d'image Figma ignorés")
        if fill.get("irot"):
            ctx.warn("rotation de remplissage d'image ignorée")
        pn["image"] = im
        pn["bg"] = None
        return True
    elif t in ("radial", "angular", "diamond"):
        ctx.warn("dégradé %s non géré par Roblox : couleur moyenne des arrêts" % t)
        cols = [hex_rgb(s["c"]) for s in fill["stops"]]
        avg = tuple(sum(c[i] for c in cols) // len(cols) for i in range(3))
        pn["bg"] = ("#%02x%02x%02x" % avg, round(1 - clamp01(a), 3))
    else:
        ctx.warn("type de remplissage %s non géré" % t)
    return False


def make_stroke(st, eff, w, h, ctx, kind, font_size=None):
    p = st["paints"][0]
    if len(st["paints"]) > 1:
        ctx.warn("plusieurs contours superposés : seul le premier est posé")
    d = {"kind": kind, "color": "#000000", "transp": 0.0, "grad": None}
    if p["t"] == "solid":
        d["color"] = p["c"]
        d["transp"] = round(1 - clamp01(p["a"] * eff), 3)
    elif p["t"] == "linear":
        d["color"] = "#ffffff"
        d["grad"] = linear_gradient(p, w, h, p["a"] * eff)
    else:
        ctx.warn("contour de type %s non géré" % p["t"])
    if st.get("dash"):
        ctx.warn("contour en pointillés non géré : trait plein")
    if kind == "text":
        d["thick"] = round(st["w"] / max(font_size, 1e-6) * ctx.calib["text_stroke_k"], 4)
        d["pos"] = None
        d["join"] = "Round" if st.get("join") == "ROUND" else "Miter"
        if st["align"] != "OUTSIDE":
            ctx.warn("contour de texte %s : traité comme extérieur" % st["align"])
    else:
        d["thick"] = round(st["w"] * ctx.calib["frame_stroke_k"] * ctx.px(), 3)
        d["pos"] = {"INSIDE": "Inner", "OUTSIDE": "Outer", "CENTER": "Center"}[st["align"]]
        d["join"] = "Round" if st.get("join") == "ROUND" else "Miter"
    return d


def make_text(tn, eff, ctx):
    t = tn["text"]
    segs = t["segs"]
    if len(segs) > 1:
        ctx.warn("texte à plusieurs styles : seul le premier est posé")
    s0 = segs[0]
    chars = t["chars"]
    case = s0.get("case")
    if case == "UPPER":
        chars = chars.upper()
    elif case == "LOWER":
        chars = chars.lower()
    if s0.get("ls"):
        ctx.warn("espacement des lettres ignoré (Roblox n'en a pas)")
    if s0.get("deco"):
        ctx.warn("soulignement / barré ignoré")
    size_fig = s0["size"]
    size = max(1, int(round(size_fig * ctx.calib["text_k"] * ctx.px())))
    fam = FONT_FILES.get(s0["font"])
    if fam is None:
        ctx.warn("police %s inconnue : Montserrat utilisée" % s0["font"])
        fam = FONT_FILES["Montserrat"]
    weight = WEIGHTS.get(s0["style"], "Regular")
    lh = 1.0
    if s0.get("lh"):
        lh_fig = s0["lh"]["v"] / 100.0 if s0["lh"]["u"] == "%" else s0["lh"]["v"] / size_fig
        lh = round(lh_fig / ctx.calib["line_natural"], 3)
    color, transp, grad = "#ffffff", 0.0, None
    fills = s0.get("fills") or []
    if fills:
        f = fills[0]
        if f["t"] == "solid":
            color, transp = f["c"], round(1 - clamp01(f["a"] * eff), 3)
        elif f["t"] == "linear":
            color = "#ffffff"
            grad = linear_gradient(f, tn["w"], tn["h"], f["a"] * eff)
        else:
            ctx.warn("remplissage de texte %s non géré" % f["t"])
    return {
        "text": chars, "family": fam, "weight": weight, "size": size, "size_fig": size_fig, "color": color, "transp": transp,
        "grad": grad, "ha": {"LEFT": "Left", "CENTER": "Center", "RIGHT": "Right", "JUSTIFIED": "Left"}[t["ha"]],
        "va": {"TOP": "Top", "CENTER": "Center", "BOTTOM": "Bottom"}[t["va"]],
        "wrap": t["auto"] in ("NONE", "HEIGHT"), "line_h": lh, "family_name": s0["font"],
    }


def is_text_wrapper(n):
    kids = n.get("children") or []
    if n["type"] != "FRAME" or len(kids) != 1 or kids[0]["type"] != "TEXT" or kids[0].get("hidden"):
        return False
    if n.get("rot") or kids[0].get("rot") or any(f["t"] == "image" for f in n.get("fills", [])):
        return False
    fr_grad = any(f["t"] != "solid" for f in n.get("fills", []))
    tx_grad = any(f["t"] != "solid" for f in kids[0]["text"]["segs"][0].get("fills", []))
    has_bg = bool(n.get("fills"))
    # un UIGradient colore à la fois le fond et le texte d'un TextLabel : pas de fusion dans ces cas
    if fr_grad or (tx_grad and has_bg):
        return False
    return True


def shadow_node(pn, fx, eff, ctx, text_like=False):
    x, y, w, h = pn["box"]
    sp = fx.get("spread", 0)
    sh = new_node("F2R_Shadow_" + pn["name"], "TextLabel" if text_like else "Frame",
                  (x + fx["ox"] - sp, y + fx["oy"] - sp, w + 2 * sp, h + 2 * sp), pn["parent"])
    sh["rot"], sh["anchor"], sh["visible"] = pn["rot"], pn["anchor"], pn["visible"]
    sh["corner"] = pn["corner"]
    transp = round(1 - clamp01(fx["a"] * eff), 3)
    if fx["blur"]:
        ctx.warn("ombre floue (blur %.1f) rendue nette (Roblox n'a pas d'ombre portée)" % fx["blur"])
    if text_like:
        sh["text"] = dict(pn["text"], color=fx["c"], transp=transp, grad=None)
        sh["strokes"] = [dict(s, color=fx["c"], transp=transp, grad=None) for s in pn["strokes"] if s["kind"] == "text"]
        sh["padding"] = pn["padding"]
    else:
        sh["bg"] = (fx["c"], transp)
    return sh


def inner_shadow_nodes(pn, fx, eff, ctx):
    """Ombre intérieure sans flou = liseré de |offset| px le long d'un bord (haut si oy > 0, bas si oy < 0...)."""
    x, y, w, h = pn["box"]
    r = (pn["corner"] or 0) * min(w, h)
    transp = round(1 - clamp01(fx["a"] * eff), 3)
    if fx["blur"]:
        ctx.warn("ombre intérieure floue rendue nette")
    out = []
    # le liseré est un enfant du nœud : coordonnées relatives au nœud
    if fx["oy"]:
        th = abs(fx["oy"])
        by = 0 if fx["oy"] > 0 else h - th
        out.append(new_node("F2R_Inner", "Frame", (r, by, max(w - 2 * r, 0), th), (w, h)))
    elif fx["ox"]:
        tw = abs(fx["ox"])
        bx = 0 if fx["ox"] > 0 else w - tw
        out.append(new_node("F2R_Inner", "Frame", (bx, r, tw, max(h - 2 * r, 0)), (w, h)))
    for o in out:
        o["bg"] = (fx["c"], transp)
        o["visible"] = pn["visible"]
    return out


def convert(n, pbox, eff, ctx, top=False):
    """Nœud Figma -> liste de nœuds du plan (ombres d'abord, le nœud en dernier)."""
    pw, ph = pbox
    eff = eff * n.get("op", 1.0)
    out_shadows = []
    wrapper = is_text_wrapper(n)
    tn = n["children"][0] if wrapper else (n if n["type"] == "TEXT" else None)
    x, y, w, h = n["x"], n["y"], n["w"], n["h"]
    rot = n.get("rot", 0.0)
    anchor = 0
    if rot:
        th = math.radians(rot)
        cx = x + (w / 2) * math.cos(th) + (h / 2) * math.sin(th)
        cy = y - (w / 2) * math.sin(th) + (h / 2) * math.cos(th)
        x, y, anchor = cx, cy, 0.5  # AnchorPoint 0,5 : la position est le centre
    if n.get("flip"):
        ctx.warn("miroir ignoré")
    if n.get("mask"):
        ctx.warn("masque Figma ignoré (Roblox n'a pas de masque)")
    if n.get("bm"):
        ctx.warn("mode de fusion %s ignoré" % n["bm"])
    for fxx in n.get("fx", []):
        if fxx["t"] in ("layer_blur", "background_blur"):
            ctx.warn("%s ignoré" % fxx["t"])

    cls = "Frame"
    if n["type"] == "TEXT" or wrapper:
        cls = "TextLabel"
    fills = n.get("fills") or []
    if fills and fills[0]["t"] == "image":
        cls = "ImageLabel"
    if n["type"] == "STAR":
        cls = "ImageLabel"
    forced = ctx.button_names.get(n["name"])
    if forced:
        cls = forced
    elif n["name"].endswith("Button") and cls in ("Frame", "TextLabel", "ImageLabel"):
        cls = {"Frame": "TextButton", "TextLabel": "TextButton", "ImageLabel": "ImageButton"}[cls]

    pn = new_node(n["name"], cls, (x, y, w, h), (pw, ph), n["id"])
    pn["rot"] = round(-rot, 3)
    pn["anchor"] = anchor
    pn["visible"] = not n.get("hidden", False)
    pn["clip"] = bool(n.get("clip"))
    pn["corner"] = corner_scale(n.get("radius"), w, h, ctx, n["name"])

    # remplissages
    is_img = False
    if n["type"] == "STAR":
        col = fills[0]["c"] if fills else "#ffffff"
        pn["image"] = {"key": None, "raw": SPARKLE, "scale_type": "Fit", "transp": round(1 - clamp01((fills[0]["a"] if fills else 1) * eff), 3), "tile": None, "color": col}
    elif fills:
        is_img = apply_fill(pn, fills[0], w, h, eff, ctx)
        for i, f in enumerate(fills[1:], start=2):
            extra = new_node("F2R_Fill%d" % i, "ImageLabel" if f["t"] == "image" else "Frame", (0, 0, w, h), (w, h))
            extra["corner"] = pn["corner"]
            apply_fill(extra, f, w, h, eff, ctx)
            if extra["image"]:
                extra["cls"] = "ImageLabel"
            pn["kids"].append(extra)
    if pn["image"] and pn["image"].get("key"):
        key = pn["image"]["key"]
        info = ctx.images.setdefault(key, {"names": set(), "visible": False})
        info["names"].add(n["name"])
        info["visible"] = info["visible"] or pn["visible"]
    for ex in pn["kids"]:
        if ex["image"] and ex["image"].get("key"):
            info = ctx.images.setdefault(ex["image"]["key"], {"names": set(), "visible": False})
            info["names"].add(n["name"])
            info["visible"] = info["visible"] or pn["visible"]
    # contour du cadre
    if n.get("stroke") and n["type"] != "TEXT":
        pn["strokes"].append(make_stroke(n["stroke"], eff, w, h, ctx, "border"))

    # texte (fusionné ou propre)
    if tn is not None:
        eff_t = eff * (tn.get("op", 1.0) if wrapper else 1.0)
        pn["text"] = make_text(tn, eff_t, ctx)
        if wrapper:
            ctx.merged.append((n["name"], tn["name"]))
            tx, ty, tw, th_ = tn["x"], tn["y"], tn["w"], tn["h"]
            pad = (tx / w, max(w - tx - tw, 0) / w, ty / h, max(h - ty - th_, 0) / h)
            if max(abs(tx), abs(ty), abs(w - tx - tw), abs(h - ty - th_)) > 0.3:
                pn["padding"] = tuple(round(v, 5) for v in pad)
            pn["text_box"] = (tx, ty, tw, th_)
        if tn.get("stroke"):
            pn["strokes"].append(make_stroke(tn["stroke"], eff_t, tn["w"], tn["h"], ctx, "text", pn["text"]["size_fig"]))
        if len(pn["strokes"]) == 2:
            ctx.warn("deux UIStroke (cadre + texte) sur un TextLabel : à vérifier en Studio")

    # ombres portées (frère placé juste avant)
    node_fx = [f for f in n.get("fx", []) if f["t"] == "drop"]
    inner_fx = [f for f in n.get("fx", []) if f["t"] == "inner"]
    text_fx = [f for f in (tn.get("fx", []) if (wrapper and tn) else []) if f["t"] == "drop"]
    for f in node_fx:
        if tn is not None and not wrapper:
            out_shadows.append(shadow_node(pn, f, eff, ctx, text_like=True))
        elif fills:
            out_shadows.append(shadow_node(pn, f, eff, ctx))
        else:
            ctx.warn("ombre d'un calque sans remplissage ignorée (contour seul)")
    for f in text_fx:
        tsh = shadow_node(pn, f, eff, ctx, text_like=True)
        tsh["bg"] = None
        out_shadows.append(tsh)
    for f in inner_fx:
        pn["kids"].extend(inner_shadow_nodes(pn, f, eff, ctx))

    # enfants
    if not wrapper:
        for c in n.get("children", []) or []:
            pn["kids"].extend(convert(c, (w, h), eff, ctx))
    if n.get("pruned"):
        ctx.warn("contenu de %s volontairement non lu (PRUNE)" % n["name"])
    return out_shadows + [pn]


def build_plan(data, image_dir=None, calib=None, ref_width=None, button_names=None, aspect_names=("Root",)):
    ctx = Ctx(image_dir, calib, ref_width, button_names)
    tree = data["tree"]
    ctx.frame_width = tree["w"]
    kids = []
    for c in tree.get("children", []):
        kids.extend(convert(c, (tree["w"], tree["h"]), 1.0, ctx, top=True))
    for k in kids:
        if k["name"] in aspect_names and not k["name"].startswith("F2R_"):
            x, y, w, h = k["box"]
            k["aspect"] = round(w / h, 5)
            k["anchor"] = 0.5
            k["box"] = (x + w / 2, y + h / 2, w, h)  # position = centre (AnchorPoint 0,5)
    root = new_node(data["meta"].get("screen", "ScreenGui"), "ScreenGui", (0, 0, tree["w"], tree["h"]), (tree["w"], tree["h"]), tree["id"])
    root["kids"] = kids
    assign_z(root)
    return root, ctx


def assign_z(pn):
    for i, k in enumerate(pn["kids"], start=1):
        k["z"] = i
        assign_z(k)


def walk(pn):
    yield pn
    for k in pn["kids"]:
        yield from walk(k)


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)
