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
import re

# --- constantes de calibrage Figma -> Roblox (à mesurer une fois dans Studio, voir README) -------------
CALIB = {
    "text_k": 1.0,          # réglage fin en plus du calcul par police (voir roblox_em) ; 1,0 = aucun
    "roblox_em": 1.053,     # MESURÉ (14/12, 2 polices, 5 textes) : le corps réellement dessiné par Roblox = TextSize x roblox_em / (ascendante + descendante de la police, en em)
    "line_natural": 1.0,    # MESURÉ : Roblox écarte les lignes de LineHeight x corps dessiné (pas x TextSize) ; 1,0 = LineHeight = hauteur de ligne Figma / corps dessiné
    "text_stroke_k": 1.0,   # UIStroke de texte (ScaledSize) : Thickness = épaisseur Figma x échelle / TextSize x text_stroke_k
    "frame_stroke_k": 1.0,  # UIStroke de cadre : épaisseur Figma x frame_stroke_k
    "scaled": 1.0,          # 1 = tout suit la taille de l'écran (texte en TextScaled, contours en ScaledSize) ; 0 = tailles en pixels, exactes seulement à 844 de large
    "scaled_k": 1.0,        # TextScaled : réglage fin en plus du facteur de police (roblox_em / ligne de la police, déjà compté). 1,0 = aucun ; lot 21 : sans ce facteur, Montserrat 0,83 à 0,90, Luckiest Guy 1,02 à 1,06
    "scaled_margin": 1.0,   # marge de la boîte d'un texte TextScaled (1,02 = 2 % de plus, évite qu'un arrondi fasse perdre un pixel)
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
# ascendante + descendante (hhea) de chaque police, en fraction du corps : lues dans les .ttf livrés avec Roblox
# (content/fonts : Montserrat-Black 0,968 + 0,251 ; LuckiestGuy 1440 + 608 sur 2048 ; FredokaOne 0,974 + 0,236).
def roblox_fonts():
    """Chemins des vraies polices livrées avec le client Roblox (Montserrat Black, Luckiest Guy, Fredoka One) ; {} si absentes."""
    import glob
    names = {"Montserrat": "Montserrat-Black.ttf", "Luckiest Guy": "LuckiestGuy-Regular.ttf", "Fredoka One": "FredokaOne-Regular.ttf"}
    base = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions", "*", "content", "fonts")
    for d in sorted(glob.glob(base), key=os.path.getmtime, reverse=True):
        found = {k: os.path.join(d, v) for k, v in names.items() if os.path.exists(os.path.join(d, v))}
        if len(found) == len(names):
            return found
    return {}


_FONTS = {}


def text_length(text, family, em):
    """Largeur (px) d'une ligne de texte au corps `em` ; 0 si la police est introuvable."""
    try:
        from PIL import ImageFont
        if not _FONTS:
            _FONTS.update(roblox_fonts())
        path = _FONTS.get(family)
        if not path:
            return 0.0
        return ImageFont.truetype(path, 200).getlength(text) * em / 200.0
    except Exception:
        return 0.0


def wrapped_lines(text, family, em, width, wrap):
    """Nombre de lignes d'un texte au corps `em` dans `width` px (retours à la ligne de Figma gardés, mots à la suite)."""
    paras = text.split("\n")
    if not wrap:
        return len(paras)
    try:
        from PIL import ImageFont
        if not _FONTS:
            _FONTS.update(roblox_fonts())
        path = _FONTS.get(family)
        if not path:
            return len(paras)
        f = ImageFont.truetype(path, 200)
    except Exception:
        return len(paras)
    k = em / 200.0
    n = 0
    for para in paras:
        cur, lines = "", 1
        for wd in para.split(" "):
            trial = (cur + " " + wd).strip()
            if cur and f.getlength(trial) * k > width:
                lines += 1
                cur = wd
            else:
                cur = trial
        n += lines
    return n


SMALL_SCALE = 0.79   # échelle de Root à 667 x 317 (min(667/844, 317/390))
MIN_EM_PX = 11.0     # corps dessiné minimal d'un texte sur petit téléphone
MIN_BOX_H = 13.0    # hauteur minimale (px de maquette) de la boîte d'un texte TextScaled à plancher MinTextSize
FIT_MARGIN = 0.9     # le texte agrandi doit tenir dans 90 % de la largeur de sa boîte (marge de contour et d arrondi)
FONT_LINE = {"Montserrat": 1.219, "Luckiest Guy": 1.0, "Fredoka One": 1.21}
STAR_KEY = "etoile4"  # image de l'étoile à 4 branches (STAR de Figma) : data/images/etoile4.png, publiée par publier_f2r_images.ps1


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
        self.hoisted = []  # (nouveau nom, cadre) : calques de recouvrement sortis d'un cadre qui coupe
        self._sizes = {}

    def warn(self, msg):
        self.warnings[msg] = self.warnings.get(msg, 0) + 1

    def px(self):
        """Facteur appliqué aux tailles fixes (texte, contours) : ref_width / largeur du cadre."""
        if self.ref_width and self.frame_width:
            return self.ref_width / self.frame_width
        return 1.0

    def image_size(self, key):
        # Taille d'ORIGINE de l'image dans Figma (getImageByHash().getSizeAsync()) : le PNG exporté est parfois réduit
        # (ex. croisillon 700 px exporté en 128 px) et une tuile se mesure sur l'original : tuile = original x sf.
        if key not in self._sizes:
            size = None
            try:
                import json as _j
                _p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data", "image_orig_sizes.json")
                if os.path.exists(_p):
                    _o = _j.load(open(_p, encoding="utf-8")).get(key)
                    if _o:
                        self._sizes[key] = tuple(_o)
                        return self._sizes[key]
            except Exception:
                pass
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
        if fill.get("tint"):
            im["color"] = fill["tint"]   # silhouette : image teintée (ImageColor3), posée par la préparation de l'écran (Index)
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


def make_stroke(st, eff, w, h, ctx, kind, font_size=None, rounded=False):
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
        d["thick"] = round(st["w"] * ctx.px() / max(font_size, 1e-6) * ctx.calib["text_stroke_k"], 4)
        d["pos"] = None
        d["join"] = "Round" if st.get("join") == "ROUND" else "Miter"
        if st["align"] != "OUTSIDE":
            ctx.warn("contour de texte %s : traité comme extérieur" % st["align"])
    else:
        if ctx.calib["scaled"]:
            # ScaledSize : l'épaisseur suit la taille de l'élément (mesuré sur la fenêtre Trail Shop : Root 0,006 pour 4 px sur 717 px de large ; voir plus bas : c'est le plus petit côté,
            # croix 0,055 pour 3 px sur 53 px de large) : Thickness = épaisseur Figma / largeur de l'élément
            # 14/12 : mesuré dans le DEV (Feedback), Roblox calcule l'épaisseur sur le PLUS PETIT côté de l'élément, pas sur sa largeur :
            # un cadre large et bas (bandeau, onglet, champ de texte) avait un contour 3 à 10 fois trop fin ou invisible.
            d["thick"] = round(st["w"] * ctx.calib["frame_stroke_k"] / max(min(w, h), 1e-6), 5)
            d["scaled"] = True
        else:
            d["thick"] = round(st["w"] * ctx.calib["frame_stroke_k"] * ctx.px(), 3)
        d["pos"] = {"INSIDE": "Inner", "OUTSIDE": "Outer", "CENTER": "Center"}[st["align"]]
        # un cadre à coins arrondis garde un contour arrondi : en Miter, Roblox dessine un carré noir autour d'un rond (pastille « ! »)
        d["join"] = "Round" if (st.get("join") == "ROUND" or rounded) else "Miter"
    return d


def make_text(tn, eff, ctx):
    t = tn["text"]
    segs = t["segs"]
    s0 = segs[0]
    chars = t["chars"]
    rich = False
    if len(segs) > 1:
        # plusieurs couleurs unies, même police et même corps : RichText (<font color="#rrggbb">) ; sinon seul le premier style est posé
        same = all(g["font"] == s0["font"] and g["style"] == s0["style"] and g.get("fills") and g["fills"][0]["t"] == "solid" and g["fills"][0]["a"] == s0["fills"][0]["a"] for g in segs) if s0.get("fills") and s0["fills"][0]["t"] == "solid" else False
        if same:
            esc = lambda x: x.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
            parts = []
            for g in segs:
                c = g["fills"][0]["c"]
                parts.append(esc(g["s"]) if c == s0["fills"][0]["c"] else '<font color="%s">%s</font>' % (c, esc(g["s"])))
            chars = "".join(parts)
            rich = True
        else:
            ctx.warn("texte à plusieurs styles : seul le premier est posé")
    case = s0.get("case")
    if case == "UPPER":
        chars = chars.upper()
    elif case == "LOWER":
        chars = chars.lower()
    ls_k = 1.0
    if s0.get("ls") and "\n" not in chars and ctx.calib.get("ls_fit"):
        # Roblox n'a pas d'espacement des lettres : le corps est agrandi pour que le texte garde sa largeur de Figma (titre des odds : 15 % trop
        # étroit dans le DEV, 14/12). Plafonné à +12 % pour ne pas déformer les glyphes.
        ls = s0["ls"]
        ls_px = ls["v"] / 100.0 * s0["size"] if ls.get("u") == "%" else float(ls["v"])
        nat = text_length(chars, s0["font"], s0["size"])
        if nat and ls_px > 0:
            ls_k = min(1.12, (nat + len(chars) * ls_px) / nat)
    if s0.get("ls") and ls_k == 1.0:
        ctx.warn("espacement des lettres ignoré (Roblox n'en a pas)")
    if s0.get("deco"):
        ctx.warn("soulignement / barré ignoré")
    size_fig = s0["size"] * ls_k
    fam = FONT_FILES.get(s0["font"])
    if fam is None:
        ctx.warn("police %s inconnue : Montserrat utilisée" % s0["font"])
        fam = FONT_FILES["Montserrat"]
    # Roblox ne dessine pas le corps demandé : son corps réel = TextSize x roblox_em / (ascendante + descendante de la police).
    # Pour avoir le corps de Figma, TextSize = corps Figma x (ascendante + descendante) / roblox_em (entier).
    line_em = FONT_LINE.get(s0["font"], FONT_LINE["Montserrat"])
    kfont = line_em / ctx.calib["roblox_em"]
    size = max(1, int(round(size_fig * ctx.calib["text_k"] * kfont * ctx.px())))
    em = size / kfont  # corps réellement dessiné par Roblox, en px de maquette (l'arrondi de TextSize compris)
    weight = WEIGHTS.get(s0["style"], "Regular")
    # hauteur de ligne de Figma, en fraction du corps (AUTO = celle de la police : ascendante + descendante)
    lh_fig = line_em
    if s0.get("lh"):
        lh_fig = s0["lh"]["v"] / 100.0 if s0["lh"]["u"] == "%" else s0["lh"]["v"] / s0["size"]
    lh = round(lh_fig * size_fig * ctx.px() / em / ctx.calib["line_natural"], 3)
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
        "text": chars, "family": fam, "weight": weight, "size": size, "em": em, "size_fig": size_fig, "lh_fig": lh_fig, "scaled": False, "color": color, "transp": transp,
        "grad": grad, "ha": {"LEFT": "Left", "CENTER": "Center", "RIGHT": "Right", "JUSTIFIED": "Left"}[t["ha"]],
        "va": {"TOP": "Top", "CENTER": "Center", "BOTTOM": "Bottom"}[t["va"]],
        "wrap": t["auto"] in ("NONE", "HEIGHT"), "line_h": lh, "family_name": s0["font"], "rich": rich,
    }


def is_text_wrapper(n):
    kids = n.get("children") or []
    if n.get("keep"):   # cadre dont le nom et celui de son texte sont au contrat (ex. Hint > HintLabel) : jamais fusionnés
        return False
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
    sh["sh_base"], sh["sh_d"] = pn, (fx["ox"] - sp, fx["oy"] - sp, 2 * sp)   # l'ombre suit son texte quand le convertisseur le déplace ou l'agrandit
    if pn.get("cons"): sh["cons"] = pn["cons"]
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


def scaled_text_rect(pn, tn, ty, th, tw, parent_h, ctx, quiet=False):
    """Texte qui suit la taille de l'écran : TextScaled, dont le corps dessiné est (hauteur de la boîte) / (lignes x interligne).
    La boîte du texte est donc ramenée à lignes x interligne de Figma, en gardant son ancrage (haut, centre ou bas).
    Renvoie le (y, hauteur) de la boîte du texte dans son parent. Sans effet si calib scaled = 0."""
    t = pn["text"]
    if not ctx.calib["scaled"]:
        return ty, th
    fam_name = t["family_name"]
    lines = wrapped_lines(t["text"], fam_name, t["size_fig"], tw, t["wrap"])
    # Mesuré en Studio (lot 21) : TextScaled choisit le TextSize d'après (hauteur de la boîte / lignes) et ignore LineHeight, puis Roblox
    # dessine un corps de TextSize x (roblox_em / hauteur de ligne de la police) : 0,863 en Montserrat, 1,055 en Luckiest Guy. Le corps
    # voulu (celui de Figma) demande donc une boîte de lignes x corps x kfont, quelle que soit l'interligne de Figma (c'est lui qui
    # faisait sortir les textes en interligne 100 % 12 % trop étroits et ceux en interligne automatique à la bonne taille).
    kfont = FONT_LINE.get(t["family_name"], FONT_LINE["Montserrat"]) / ctx.calib["roblox_em"]
    nh = lines * t["size_fig"] * kfont * ctx.calib["scaled_margin"] / ctx.calib["scaled_k"]
    va = tn["text"]["va"]
    if va == "TOP":
        ny = ty
    elif va == "BOTTOM":
        ny = ty + th - nh
    else:
        ny = ty + (th - nh) / 2
    t["scaled"] = True
    t["lines"] = lines
    # Petit téléphone : le texte ne descend pas sous MIN_EM_PX (corps dessiné) quand la fenêtre est réduite à SMALL_SCALE (667 x 317).
    # Le plancher n'est posé que si le texte, agrandi à 11, tient encore dans sa boîte rétrécie (même nombre de lignes) ;
    # sinon il reste proportionnel et on le signale.
    small = ctx.calib.get("small_scale", SMALL_SCALE)
    floor_em = ctx.calib.get("min_em_px", MIN_EM_PX)
    if floor_em and t["size_fig"] * small < floor_em - 0.05:
        if wrapped_lines(t["text"], fam_name, floor_em, tw * small * FIT_MARGIN, t["wrap"]) <= lines:
            t["min_ts"] = round(floor_em * kfont, 3)
        else:
            key = "texte sous %g px à 667 x 317 : %s « %s » (ne tient pas à %g px dans sa boîte)" % (floor_em, tn["name"], t["text"].replace("\n", " "), floor_em)
            if key not in getattr(ctx, "_below", set()):
                ctx._below = getattr(ctx, "_below", set()) | {key}
                ctx.warn(key)
    # Mesuré dans le DEV (boutique v9) : un texte à plancher MinTextSize est dessiné à 12 px de haut au moins ; si sa boîte est plus basse
    # (étiquettes de rareté de 7 px), il est rogné (TextFits = false). Sa boîte prend donc MIN_BOX_H px de haut par ligne, ancrage gardé.
    if t.get("min_ts") and nh < MIN_BOX_H * lines:
        nh2 = MIN_BOX_H * lines
        ny = ny if va == "TOP" else (ny + nh - nh2 if va == "BOTTOM" else ny + (nh - nh2) / 2)
        nh = nh2
    if not quiet and (ny < -0.3 or ny + nh > parent_h + 0.3):
        ctx.warn("texte TextScaled plus haut que son cadre (%s) : boîte débordante, à vérifier" % tn["name"])
    return ny, nh



def _tint_blended_image(got, prev_kids, bm, ctx):
    """Roblox n'a pas de mode de fusion. Un motif en OVERLAY / MULTIPLY (croisillons des onglets, des CLAIM, de BUY) posé sur un
    fond de couleur : on teinte l'image (ImageColor3) avec la couleur de ce fond assombrie, comme le fait Overlay (lignes de la
    même teinte, plus foncées), au lieu de lignes grises. Règle générale, pour tous les écrans."""
    base = None
    for k in reversed(prev_kids):
        if k.get("grad") and k["grad"].get("stops"):
            st = k["grad"]["stops"]
            cs = [hex_rgb(s[1] if isinstance(s, (tuple, list)) else s["c"]) for s in st]
            base = tuple(sum(c[i] for c in cs) / len(cs) for i in range(3))
            break
        if k.get("bg") and k["bg"][0]:
            base = hex_rgb(k["bg"][0]); break
    for pn in got:
        im = pn.get("image")
        if not im or not base:
            continue
        # Le motif est sombre (rainures) : multiplié tel quel il fait des lignes grises. Teinté de la couleur du fond et
        # rendu transparent à 50 %, il donne des lignes de la teinte du bouton, plus foncées, comme Overlay.
        mx = max(base) or 1.0
        im["color"] = "#%02x%02x%02x" % tuple(int(max(0, min(255, c / mx * 255))) for c in base)
        # Motif C (Clément, 14/12) : dans Figma l'opacité et l'échelle de tuile du croisillon sont déjà divisées par 2 ;
        # Roblox : opacité = 0,5 x l'opacité de Figma (transparence 0,5 pour 1 ; 0,75 pour 0,5), sans autre facteur.
        im["transp"] = round(1 - 0.5 * (1 - im["transp"]), 3)
        ctx.warn("fusion %s approchée : image teintée de la couleur du fond, transparence 0,5" % bm)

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
    forced = n.get("cls") or ctx.button_names.get(n["name"])
    if forced:
        cls = forced
    # 17/12 (chantier F2R, L-943) : un nom de bouton suivi d'un numéro (BuyButton1 à 3 de la caisse) est aussi un bouton ;
    # avant, ils sortaient en Frame (sans survol ni Activated). Seule la boutique a de tels noms (relevé de tous les f2r_ui*.luau).
    elif re.search(r"Button\d*$", n["name"]) and cls in ("Frame", "TextLabel", "ImageLabel"):
        cls = {"Frame": "TextButton", "TextLabel": "TextButton", "ImageLabel": "ImageButton"}[cls]

    pn = new_node(n["name"], cls, (x, y, w, h), (pw, ph), n["id"])
    pn["rot"] = round(-rot, 3)
    pn["anchor"] = anchor
    if top and not rot and (n.get("ch") in ("MAX", "CENTER") or n.get("cv") in ("MAX", "CENTER")):
        pn["cons"] = (n.get("ch", "MIN"), n.get("cv", "MIN"))  # contraintes Figma : ancrage droite / bas / centre, lu par f2r_convert.spec
    for ax_ in ((n.get("ch"), n.get("cv")) if top else ()):
        if ax_ in ("SCALE", "LEFT_RIGHT", "TOP_BOTTOM"):
            ctx.warn("contrainte %s traitée comme MIN (le cadre reste en Scale)" % ax_)
    pn["visible"] = not n.get("hidden", False)
    if n.get("placeholder_c"): pn["placeholder_c"] = n["placeholder_c"]   # TextBox : couleur grise de l'invite (PlaceholderColor3), lue dans la maquette
    pn["clip"] = bool(n.get("clip"))
    if n.get("pad"): pn["padding"] = tuple(n["pad"])  # UIPadding (l, r, t, b) en fractions, posé à la main (ex. liste dont les en-têtes restent fixes)
    pn["max_ts"] = n.get("max_ts")       # plafond du corps (UITextSizeConstraint.MaxTextSize) : en PC le texte ne grossit pas au point de toucher les bords
    pn["ts_range"] = n.get("ts_range")   # [min, max, hauteur réelle de la boîte] : TextScaled borné (noms d'objets et raretés de l'Index)
    pn["fixed_px"] = n.get("fixed_px")   # texte dont le corps réel est le même partout (noms d'objets de l'Index) : UITextSizeConstraint Min = Max
    pn["grid"] = n.get("grid")  # {cw, ch, px, py, cols} : grille que le code remplit en clonant Template
    pn["scrollY"] = bool(n.get("scrollY"))  # liste qui défile à la verticale (ChoiceList, ZoneList...)
    pn["corner"] = corner_scale(n.get("radius"), w, h, ctx, n["name"])

    # remplissages
    is_img = False
    if n["type"] == "STAR":
        col = (fills[0].get("c") or "#ffffff") if fills else "#ffffff"
        # l'étoile de Figma (STAR, contour intérieur jaune) devient une image d'étoile à 4 branches (data/images/etoile4.png), sans UIStroke :
        # le contour de cadre dessinait un carré jaune autour d'un point (lot 21) ; la texture de particule de Roblox n'est qu'un point
        pn["image"] = {"key": STAR_KEY, "scale_type": "Fit", "transp": round(1 - clamp01((fills[0]["a"] if fills else 1) * eff), 3), "tile": None, "color": "#ffffff"}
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
    if n.get("stroke") and n["type"] not in ("TEXT", "STAR"):
        pn["strokes"].append(make_stroke(n["stroke"], eff, w, h, ctx, "border", rounded=bool(pn["corner"])))

    # texte (fusionné ou propre)
    if tn is not None:
        eff_t = eff * (tn.get("op", 1.0) if wrapper else 1.0)
        pn["text"] = make_text(tn, eff_t, ctx)
        if wrapper:
            ctx.merged.append((n["name"], tn["name"]))
            tx, ty, tw, th_ = tn["x"], tn["y"], tn["w"], tn["h"]
            ty, th_ = scaled_text_rect(pn, tn, ty, th_, tw, h, ctx, quiet=True)
            if pn["text"]["scaled"] and pn["text"].get("rich"):   # texte riche : mêmes marges que plus bas (+3 px, >= 13 px et texte + 2 px)
                ha = pn["text"]["ha"]; tx -= (1.5 if ha == "Center" else 3.0 if ha == "Right" else 0.0); tw += 3.0
                nh2 = max(13.0, th_ * 1.06 + 2.0); ty -= (nh2 - th_) / 2 if pn["text"]["va"] == "Center" else (nh2 - th_ if pn["text"]["va"] == "Bottom" else 0.0); th_ = nh2
            if pn["text"]["scaled"] and (ty < -0.3 or ty + th_ > h + 0.3) and not (pn["bg"] or pn["grad"] or pn["image"] or pn["strokes"]):
                # cadre sans aucun dessin : il s'agrandit pour contenir le texte (la boîte du texte doit avoir sa hauteur)
                bx, by, bw, bh = pn["box"]
                pn["box"] = (bx, by + ty, bw, th_)
                h = th_
                ty = 0
            elif pn["text"]["scaled"] and (ty < -0.3 or ty + th_ > h + 0.3):
                ctx.warn("texte TextScaled plus haut que son cadre (%s) : boîte débordante, à vérifier" % tn["name"])
            pad = (tx / w, max(w - tx - tw, 0) / w, max(ty, 0) / h, max(h - ty - th_, 0) / h)
            if max(abs(tx), abs(ty), abs(w - tx - tw), abs(h - ty - th_)) > 0.3:
                pn["padding"] = tuple(round(v, 5) for v in pad)
            pn["text_box"] = (tx, ty, tw, th_)
        else:
            # texte nu : la boîte du calque est la boîte du texte
            ny, nh = scaled_text_rect(pn, tn, 0, h, w, h, ctx)
            if pn["text"]["scaled"]:
                bx, by, bw, bh = pn["box"]
                if pn["text"].get("rich"):
                    # texte riche (plusieurs couleurs, taille fixe) : même marge que les autres textes, +3 px en largeur (ancrage gardé),
                    # hauteur >= 13 px et >= texte + 2 px (Studio le trouvait coupé d'1 px : cadre 84 x 18, texte 83 x 19)
                    ha = pn["text"]["ha"]
                    bx = bx - (1.5 if ha == "Center" else 3.0 if ha == "Right" else 0.0)
                    bw += 3.0
                    nh2 = max(13.0, nh * 1.06 + 2.0)
                    ny -= (nh2 - nh) / 2 if pn["text"]["va"] == "Center" else (nh2 - nh if pn["text"]["va"] == "Bottom" else 0.0)
                    nh = nh2
                pn["box"] = (bx, by + ny, bw, nh)
        if tn.get("stroke"):
            pn["strokes"].append(make_stroke(tn["stroke"], eff_t, tn["w"], tn["h"], ctx, "text", pn["text"]["size"]))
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
    ch_ = h
    if pn["scrollY"]:
        # liste qui défile : si son contenu visible dépasse sa hauteur, les enfants se placent en Scale d'un canvas aussi haut que ce contenu
        ext = max([c["y"] + c["h"] for c in n.get("children", []) or [] if not c.get("hidden")] or [0])
        if ext > h + 1.0:
            ch_ = round(ext + 2.0, 3)
            pn["canvas_h"] = ch_
    if not wrapper:
        for c in n.get("children", []) or []:
            if c.get("mask") and n["type"] == "GROUP":
                # Masque Figma : sa forme coupe ses frères et ne se dessine pas. Roblox : le groupe devient un cadre qui coupe
                # (ClipsDescendants) avec les coins du masque ; la forme du masque n'est pas dessinée (sinon un aplat vert
                # recouvre le bouton : BUG de Feedback). Règle générale, pour tous les écrans.
                pn["clip"] = True
                pn["corner"] = corner_scale(c.get("radius"), c["w"], c["h"], ctx, n["name"])
                continue
            got = convert(c, (w, ch_), eff, ctx)
            if c.get("bm") in ("OVERLAY", "SOFT_LIGHT", "MULTIPLY", "COLOR_BURN"):
                _tint_blended_image(got, pn["kids"], c["bm"], ctx)
            pn["kids"].extend(got)
    if n.get("pruned"):
        ctx.warn("contenu de %s volontairement non lu (PRUNE)" % n["name"])
    # Un cadre qui coupe (ClipsDescendants) coupe aussi le contour extérieur d'un calque de recouvrement (Today : contour jaune du jour
    # courant, lot 21) : ce calque sort du cadre et se pose juste après lui, nommé <calque>_<cadre> (Today_Day3), même boîte, même ordre.
    hoisted = []
    if pn["clip"] and not top:
        for k in list(pn["kids"]):
            outer = [s for s in k["strokes"] if s["kind"] == "border" and s.get("pos") == "Outer"]
            kx, ky, kw, kh = k["box"]
            if outer and not (k["bg"] or k["grad"] or k["image"]) and max(abs(kx), abs(ky), abs(kw - w), abs(kh - h)) < 0.3:
                pn["kids"].remove(k)
                k["name"] = "%s_%s" % (k["name"], pn["name"])
                k["box"], k["parent"], k["anchor"] = pn["box"], pn["parent"], pn["anchor"]
                k["rot"] = pn["rot"]
                if pn.get("cons"): k["cons"] = pn["cons"]
                hoisted.append(k)
                ctx.hoisted.append((k["name"], pn["name"]))
    return out_shadows + [pn] + hoisted


def build_plan(data, image_dir=None, calib=None, ref_width=None, button_names=None, aspect_names=("Root",)):
    ctx = Ctx(image_dir, calib, ref_width, button_names)
    tree = data["tree"]
    ctx.frame_width = tree["w"]
    kids = []
    for c in tree.get("children", []):
        kids.extend(convert(c, (tree["w"], tree["h"]), 1.0, ctx, top=True))
    for k in kids:
        if k["name"] in aspect_names and not k["name"].startswith("F2R_"):
            k.pop("cons", None)   # le Root garde son centrage par AspectRatio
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
