#!/usr/bin/env python
"""f2r_render.py : dessine en PNG (Pillow + numpy) le plan d'instances Roblox tiré du JSON Figma, et le compare
à l'export PNG de Figma, avant même d'ouvrir Studio.

  python -I f2r_render.py data/daily844.json --image-dir data/images --figma-png figma844.png --out rendu844.png [--diff diff844.png]

Ce qui est dessiné suit les règles de Roblox, pas celles de Figma : UICorner (échelle), UIStroke Inner / Outer /
Center, UIGradient (sens + arrêts), images (Stretch / Fit / Crop / Tile), contours de texte, ClipsDescendants
rectangulaire, ZIndex = ordre du plan. Le texte est dessiné avec des polices Windows proches (Arial Black pour
Montserrat Black, Impact pour Luckiest Guy) faute des vraies : les pixels de texte ne sont PAS comparables, le
rapport donne l'écart avec et sans les boîtes de texte.
"""
import argparse
import math
import os
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import f2r_plan as P  # noqa: E402

FONT_FALLBACK = {
    "Montserrat": r"C:\Windows\Fonts\ariblk.ttf",
    "Luckiest Guy": r"C:\Windows\Fonts\impact.ttf",
    "Fredoka One": r"C:\Windows\Fonts\comicbd.ttf",
}
# Les vraies polices, celles que Roblox charge (Montserrat Black, Luckiest Guy, Fredoka One) : livrées avec le client, dans
# %LOCALAPPDATA%\Roblox\Versions\<version>\content\fonts. Trouvées ici ; sinon les polices de remplacement ci-dessus.
ROBLOX_FONT_FILES = {
    "Montserrat": "Montserrat-Black.ttf", "Luckiest Guy": "LuckiestGuy-Regular.ttf", "Fredoka One": "FredokaOne-Regular.ttf",
}


def _find_roblox_fonts():
    import glob
    base = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions", "*", "content", "fonts")
    for d in sorted(glob.glob(base), key=os.path.getmtime, reverse=True):
        found = {k: os.path.join(d, v) for k, v in ROBLOX_FONT_FILES.items() if os.path.exists(os.path.join(d, v))}
        if len(found) == len(ROBLOX_FONT_FILES):
            return found
    return {}


FONT_FALLBACK.update(P.roblox_fonts() or _find_roblox_fonts())
SS = 4  # suréchantillonnage
UI_SCALE = 1.0  # échelle de l'écran simulé (--screen) : sert au plafond de 100 du TextSize d'un texte TextScaled
ROBLOX_EM = 1.053  # corps dessiné = TextSize x ROBLOX_EM / (ascendante + descendante), voir calib.json
_font_cache = {}
_img_cache = {}


def font_for(family_name, size_px):
    key = (family_name, size_px)
    if key not in _font_cache:
        path = FONT_FALLBACK.get(family_name, FONT_FALLBACK["Montserrat"])
        _font_cache[key] = ImageFont.truetype(path, max(1, int(round(size_px))))
    return _font_cache[key]


def load_img(image_dir, key):
    if key not in _img_cache:
        p = os.path.join(image_dir, key + ".png") if image_dir else None
        try:
            _img_cache[key] = Image.open(p).convert("RGBA") if p and os.path.exists(p) else None
        except Exception:
            _img_cache[key] = None
    return _img_cache[key]


def rgb(h):
    return P.hex_rgb(h)


def rr_mask(size, rect, radius):
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    x0, y0, x1, y1 = rect
    if x1 <= x0 or y1 <= y0:
        return m
    if radius > 0.5:
        d.rounded_rectangle([x0, y0, x1 - 1, y1 - 1], radius=min(radius, (x1 - x0) / 2, (y1 - y0) / 2), fill=255)
    else:
        d.rectangle([x0, y0, x1 - 1, y1 - 1], fill=255)
    return m


def gradient_rgba(size, rect, g):
    """Image RGBA (couleur, alpha) d'un UIGradient sur la boîte rect=(x0,y0,x1,y1) d'une image de taille size."""
    w, h = size
    x0, y0, x1, y1 = rect
    th = math.radians(g["rot"])
    ux, uy = math.cos(th), math.sin(th)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    corners = [((x - cx) * ux + (y - cy) * uy) for x, y in ((x0, y0), (x1, y0), (x0, y1), (x1, y1))]
    tmin, tmax = min(corners), max(corners)
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    t = (((xs + 0.5 - cx) * ux + (ys + 0.5 - cy) * uy) - tmin) / max(tmax - tmin, 1e-6)
    t = np.clip(t, 0, 1)
    pos = np.array([s[0] for s in g["stops"]], dtype=np.float32)
    out = np.zeros((h, w, 4), dtype=np.float32)
    for c in range(3):
        vals = np.array([rgb(s[1])[c] for s in g["stops"]], dtype=np.float32)
        out[..., c] = np.interp(t, pos, vals)
    out[..., 3] = np.interp(t, pos, np.array([1 - s[2] for s in g["stops"]], dtype=np.float32)) * 255
    return out


def to_img(arr):
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def paste_masked(tile, layer, mask):
    """Superpose layer (RGBA) sur tile, l'alpha de layer étant multiplié par mask."""
    a = ImageChops.multiply(layer.getchannel("A"), mask)
    layer = layer.copy()
    layer.putalpha(a)
    tile.alpha_composite(layer)


class Renderer:
    def __init__(self, W, H, bg, image_dir):
        self.W, self.H = W, H
        self.canvas = Image.new("RGBA", (W * SS, H * SS), bg + (255,))
        self.image_dir = image_dir
        self.text_boxes = []  # rectangles de texte (px de sortie) pour l'écart hors texte

    # rect : (x, y, w, h) en px de sortie
    def draw(self, pn, px, py, pw, ph, clip):
        if not pn["visible"]:
            return
        x, y, w, h = pn["box"]
        ppw, pph = pn["parent"]
        aw, ah = w / ppw * pw, h / pph * ph
        ax = px + x / ppw * pw - aw * pn["anchor"]
        ay = py + y / pph * ph - ah * pn["anchor"]
        rect = (ax, ay, ax + aw, ay + ah)
        rot = pn.get("rot") or 0.0
        if abs(rot) > 0.01:
            # cadre incliné (tampon DONE, Rotation de Roblox, sens horaire) : le cadre et ses enfants sont dessinés sur un calque transparent,
            # tourné autour du centre du cadre, puis posé sur l'écran
            main = self.canvas
            self.canvas = Image.new("RGBA", main.size, (0, 0, 0, 0))
            try:
                self.draw_self(pn, rect, clip)
                nclip = clip
                if pn["clip"]:
                    nclip = (max(clip[0], rect[0]), max(clip[1], rect[1]), min(clip[2], rect[2]), min(clip[3], rect[3]))
                for k in pn["kids"]:
                    self.draw(k, ax, ay, aw, ah, nclip)
                layer = self.canvas
            finally:
                self.canvas = main
            c = ((rect[0] + rect[2]) / 2 * SS, (rect[1] + rect[3]) / 2 * SS)
            layer = layer.rotate(-rot, resample=Image.BICUBIC, center=c)
            main.alpha_composite(layer)
            return
        self.draw_self(pn, rect, clip)
        nclip = clip
        if pn["clip"]:
            nclip = (max(clip[0], rect[0]), max(clip[1], rect[1]), min(clip[2], rect[2]), min(clip[3], rect[3]))
        for k in pn["kids"]:
            self.draw(k, ax, ay, aw, ah, nclip)

    def draw_self(self, pn, rect, clip):
        S = SS
        x0, y0, x1, y1 = [v * S for v in rect]
        w, h = x1 - x0, y1 - y0
        if w <= 0 or h <= 0:
            return
        strokes = [s for s in pn["strokes"] if s["kind"] == "border"]
        margin = int(max([(s["thick"] * min(w, h) if s.get("scaled") else s["thick"] * S) for s in strokes] + [0]) + 3 * S)  # scaled : fraction de la largeur de l'élément
        tx0, ty0 = int(math.floor(x0)) - margin, int(math.floor(y0)) - margin
        tw, th = int(math.ceil(w)) + 2 * margin, int(math.ceil(h)) + 2 * margin
        # zone visible (clip)
        cx0, cy0 = max(tx0, int(clip[0] * S)), max(ty0, int(clip[1] * S))
        cx1, cy1 = min(tx0 + tw, int(math.ceil(clip[2] * S))), min(ty0 + th, int(math.ceil(clip[3] * S)))
        if cx1 <= cx0 or cy1 <= cy0:
            return
        size = (tw, th)
        r = (pn["corner"] or 0) * min(w, h)
        local = (x0 - tx0, y0 - ty0, x1 - tx0, y1 - ty0)
        mask = rr_mask(size, local, r)
        tile = Image.new("RGBA", size, (0, 0, 0, 0))
        # fond
        if pn["bg"] and pn["cls"] != "ScreenGui":
            col, tr = pn["bg"]
            if pn["grad"]:
                g = gradient_rgba(size, local, pn["grad"])
                base = np.array(rgb(col), dtype=np.float32) / 255.0
                g[..., :3] *= base
                g[..., 3] *= (1 - tr)
                layer = to_img(g)
            else:
                layer = Image.new("RGBA", size, rgb(col) + (int(round(255 * (1 - tr))),))
            paste_masked(tile, layer, mask)
        # image
        im = pn["image"]
        if im and pn["cls"] in ("ImageLabel", "ImageButton"):
            self.draw_image(tile, im, local, mask, r)
        # contours du cadre
        for s in strokes:
            t = s["thick"] * min(w, h) if s.get("scaled") else s["thick"] * S  # ScaledSize : fraction du plus petit côté
            if s["pos"] == "Inner":
                outer = rr_mask(size, local, r)
                inner = rr_mask(size, (local[0] + t, local[1] + t, local[2] - t, local[3] - t), max(r - t, 0))
            elif s["pos"] == "Outer":
                outer = rr_mask(size, (local[0] - t, local[1] - t, local[2] + t, local[3] + t), r + t)
                inner = rr_mask(size, local, r)
            else:
                outer = rr_mask(size, (local[0] - t / 2, local[1] - t / 2, local[2] + t / 2, local[3] + t / 2), r + t / 2)
                inner = rr_mask(size, (local[0] + t / 2, local[1] + t / 2, local[2] - t / 2, local[3] - t / 2), max(r - t / 2, 0))
            ring = ImageChops.subtract(outer, inner)
            if s["grad"]:
                g = gradient_rgba(size, local, s["grad"])
                layer = to_img(g)
            else:
                layer = Image.new("RGBA", size, rgb(s["color"]) + (int(round(255 * (1 - s["transp"]))),))
            paste_masked(tile, layer, ring)
        # texte
        if pn["text"] and pn["cls"] in ("TextLabel", "TextButton", "TextBox") and pn["text"]["text"]:
            if pn.get("placeholder_c"):   # TextBox vide : l'invite se dessine dans sa couleur grise (PlaceholderColor3)
                pn = dict(pn, text=dict(pn["text"], color=pn["placeholder_c"]))
            self.draw_text(tile, pn, local, size)
        crop = tile.crop((cx0 - tx0, cy0 - ty0, cx1 - tx0, cy1 - ty0))
        self.canvas.alpha_composite(crop, (cx0, cy0))

    def draw_image(self, tile, im, local, mask, r):
        if im.get("raw"):
            return self.draw_sparkle(tile, im, local)
        src = load_img(self.image_dir, im["key"])
        if src is None:
            return
        x0, y0, x1, y1 = local
        w, h = int(round(x1 - x0)), int(round(y1 - y0))
        layer = Image.new("RGBA", tile.size, (0, 0, 0, 0))
        st = im["scale_type"]
        if st == "Stretch":
            layer.paste(src.resize((w, h), Image.LANCZOS), (int(round(x0)), int(round(y0))))
        elif st in ("Fit", "Crop"):
            k = min(w / src.width, h / src.height) if st == "Fit" else max(w / src.width, h / src.height)
            rs = src.resize((max(1, int(round(src.width * k))), max(1, int(round(src.height * k)))), Image.LANCZOS)
            ox, oy = int(round(x0 + (w - rs.width) / 2)), int(round(y0 + (h - rs.height) / 2))
            layer.paste(rs, (ox, oy))
        elif st == "Tile":
            tw_, th_ = max(1, int(round(im["tile"][0] * w))), max(1, int(round(im["tile"][1] * h)))
            one = src.resize((tw_, th_), Image.LANCZOS)
            for yy in range(int(round(y0)), int(round(y1)), th_):
                for xx in range(int(round(x0)), int(round(x1)), tw_):
                    layer.paste(one, (xx, yy))
        arr = np.array(layer, dtype=np.float32)
        col = np.array(rgb(im["color"]), dtype=np.float32) / 255.0
        arr[..., :3] *= col
        arr[..., 3] *= (1 - im["transp"])
        paste_masked(tile, to_img(arr), mask)

    def draw_sparkle(self, tile, im, local):
        """Étoile de particule (STAR) : étoile à 4 branches fines, approximation de sparkles_main."""
        x0, y0, x1, y1 = local
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        rx, ry = (x1 - x0) / 2, (y1 - y0) / 2
        k = 0.18
        pts = [(cx, cy - ry), (cx + rx * k, cy - ry * k), (cx + rx, cy), (cx + rx * k, cy + ry * k), (cx, cy + ry),
               (cx - rx * k, cy + ry * k), (cx - rx, cy), (cx - rx * k, cy - ry * k)]
        d = ImageDraw.Draw(tile)
        d.polygon(pts, fill=rgb(im["color"]) + (int(round(255 * (1 - im["transp"]))),))

    def draw_text(self, tile, pn, local, size):
        S = SS
        t = dict(pn["text"])
        cols = None  # couleur de chaque caractère (RichText : balises <font color="#rrggbb"> dessinées avec leur vraie couleur)
        if t.get("rich"):
            import re as _re
            raw_txt, cols, cur, i, plain = t["text"], [], None, 0, []
            while i < len(raw_txt):
                m = _re.match(r'<font color="(#[0-9a-fA-F]{6})">', raw_txt[i:])
                if m:
                    cur = m.group(1); i += m.end(); continue
                if raw_txt.startswith("</font>", i):
                    cur = None; i += 7; continue
                plain.append(raw_txt[i]); cols.append(cur); i += 1
            t["text"] = "".join(plain)
        x0, y0, x1, y1 = local
        pad = pn["padding"] or (0, 0, 0, 0)
        bx0, bx1 = x0 + pad[0] * (x1 - x0), x1 - pad[1] * (x1 - x0)
        by0, by1 = y0 + pad[2] * (y1 - y0), y1 - pad[3] * (y1 - y0)
        em = t["em"]
        if t.get("scaled"):
            # TextScaled : Roblox plafonne le TextSize à 100 ; l'écran simulé multiplie tous les corps par UI_SCALE
            kfont = P.FONT_LINE.get(t["family_name"], P.FONT_LINE["Montserrat"]) / ROBLOX_EM
            em = min(em * UI_SCALE, 100 / kfont)
            if t.get("min_ts"):
                em = max(em, t["min_ts"] / kfont)  # UITextSizeConstraint.MinTextSize
            em = em / UI_SCALE
        fsize = em * S  # corps réellement dessiné par Roblox (TextSize x roblox_em / police), pas TextSize
        words = t["text"].replace("\n", " ").split(" ")
        f = font_for(t["family_name"], fsize)
        # police de remplacement plus large que Montserrat : on réduit le corps jusqu'à ce que le plus long mot tienne
        # (uniquement pour ce rendu ; Roblox ne le fait pas)
        longest = max(words, key=len)
        while f.getlength(longest) > (bx1 - bx0) and fsize > 4 * S:
            fsize *= 0.96
            f = font_for(t["family_name"], fsize)
        pitch = em * S * t["line_h"]  # mesuré : Roblox écarte les lignes de LineHeight x corps dessiné
        lines = []
        maxw = bx1 - bx0
        for para in t["text"].split("\n"):  # un retour à la ligne de Figma reste un retour à la ligne
            cur = ""
            for wd in para.split(" "):
                trial = (cur + " " + wd).strip()
                if t["wrap"] and cur and f.getlength(trial) > maxw:
                    lines.append(cur)
                    cur = wd
                else:
                    cur = trial
            lines.append(cur)
        total = pitch * len(lines)
        if t["va"] == "Top":
            ty = by0
        elif t["va"] == "Bottom":
            ty = by1 - total
        else:
            ty = (by0 + by1) / 2 - total / 2
        layer = Image.new("L", size, 0)
        d = ImageDraw.Draw(layer)
        text_strokes = [s for s in pn["strokes"] if s["kind"] == "text"]
        sw = int(round(text_strokes[0]["thick"] * t["size"] * S)) if text_strokes else 0
        mask_fill = Image.new("L", size, 0)
        mask_all = Image.new("L", size, 0)
        df, da = ImageDraw.Draw(mask_fill), ImageDraw.Draw(mask_all)
        run_masks = {}  # couleur -> masque, pour le texte RichText multicolore
        pos = 0
        for i, ln in enumerate(lines):
            wl = f.getlength(ln)
            if t["ha"] == "Left":
                lx = bx0
            elif t["ha"] == "Right":
                lx = bx1 - wl
            else:
                lx = (bx0 + bx1) / 2 - wl / 2
            ly = ty + pitch * (i + 0.5)
            st = t["text"].find(ln, pos) if ln else pos
            if st < 0: st = pos
            pos = st + len(ln)
            if cols and any(cols[st:st + len(ln)]):
                j = 0
                while j < len(ln):
                    k = j
                    while k < len(ln) and cols[st + k] == cols[st + j]: k += 1
                    c = cols[st + j]
                    if c not in run_masks:
                        run_masks[c] = Image.new("L", size, 0)
                    ImageDraw.Draw(run_masks[c]).text((lx + f.getlength(ln[:j]), ly), ln[j:k], font=f, fill=255, anchor="lm")
                    j = k
            else:
                df.text((lx, ly), ln, font=f, fill=255, anchor="lm")
            da.text((lx, ly), ln, font=f, fill=255, anchor="lm", stroke_width=sw)
        if text_strokes and sw > 0:
            s = text_strokes[0]
            ring = mask_all
            paste_masked(tile, Image.new("RGBA", size, rgb(s["color"]) + (int(round(255 * (1 - s["transp"]))),)), ring)
        if t["grad"]:
            g = gradient_rgba(size, local, t["grad"])
            paste_masked(tile, to_img(g), mask_fill)
        else:
            paste_masked(tile, Image.new("RGBA", size, rgb(t["color"]) + (int(round(255 * (1 - t["transp"]))),)), mask_fill)
            for c, mk in run_masks.items():
                paste_masked(tile, Image.new("RGBA", size, rgb(c or t["color"]) + (255,)), mk)
        self.text_boxes.append((pn["figma_id"], local, lines))

    def result(self):
        return self.canvas.resize((self.W, self.H), Image.LANCZOS)


def render(root, data, image_dir):
    tree = data["tree"]
    W, H = int(tree["w"]), int(tree["h"])
    bgfill = (tree.get("fills") or [{"c": "#3a3a3a", "t": "solid"}])[0]
    bg = rgb(bgfill["c"]) if bgfill["t"] == "solid" else (58, 58, 58)
    R = Renderer(W, H, bg, image_dir)
    clip = (0, 0, W, H)
    for k in root["kids"]:
        R.draw(k, 0, 0, W, H, clip)
    return R


def render_screen(R, root, data, W, H, bg):
    """L'écran de Roblox à W x H : la fenêtre (Root, rapport fixe) garde ses proportions et prend l'échelle s = min(W / 844, H / 390) ;
    tout ce qu'elle contient (texte compris, car TextScaled et contours en ScaledSize) suit. Renvoie (image W x H, s)."""
    tree = data["tree"]
    Wd, Hd = tree["w"], tree["h"]
    s = min(W / Wd, H / Hd)
    img = R.canvas.resize((max(1, int(round(Wd * s))), max(1, int(round(Hd * s)))), Image.LANCZOS)
    r0 = next((k for k in root["kids"] if k["name"] == "Root"), root["kids"][0])  # écran sans Root : le premier cadre (bandeau)
    x, y, w, h = r0["box"]  # Root : position = centre (AnchorPoint 0,5)
    cx_frac, cy_frac = x / Wd, y / Hd
    out = Image.new("RGBA", (W, H), bg + (255,))
    out.paste(img, (int(round(cx_frac * W - x * s)), int(round(cy_frac * H - y * s))))
    return out, s


def figma_abs_boxes(tree):
    out = {}

    def rec(n, ox, oy):
        ax, ay = ox + n["x"], oy + n["y"]
        out[n["id"]] = (ax, ay, n["w"], n["h"])
        for c in n.get("children", []) or []:
            rec(c, ax, ay)
    for c in tree.get("children", []):
        rec(c, 0, 0)
    return out


def plan_abs_boxes(root, W, H):
    out = {}

    def rec(pn, px, py, pw, ph):
        x, y, w, h = pn["box"]
        ppw, pph = pn["parent"]
        aw, ah = w / ppw * pw, h / pph * ph
        ax = px + x / ppw * pw - aw * pn["anchor"]
        ay = py + y / pph * ph - ah * pn["anchor"]
        if pn["figma_id"]:
            out[pn["figma_id"]] = (ax, ay, aw, ah)
        for k in pn["kids"]:
            rec(k, ax, ay, aw, ah)
    for k in root["kids"]:
        rec(k, 0, 0, W, H)
    return out


def box_report(data, root):
    fb = figma_abs_boxes(data["tree"])
    pb = plan_abs_boxes(root, data["tree"]["w"], data["tree"]["h"])
    bad, n = [], 0
    for fid, (x, y, w, h) in fb.items():
        if fid not in pb:
            continue  # fusionné dans un TextLabel (le calque texte n'existe plus) ou ignoré
        n += 1
        px_, py_, pw_, ph_ = pb[fid]
        d = max(abs(px_ - x), abs(py_ - y), abs(pw_ - w), abs(ph_ - h))
        if d > 1.0:
            bad.append((fid, round(d, 2)))
    return n, bad, len(fb) - n


def compare(render_img, figma_png, text_rects):
    ref = Image.open(figma_png).convert("RGBA")
    if ref.size != render_img.size:
        ref = ref.resize(render_img.size, Image.LANCZOS)
    a = np.array(ref.convert("RGB"), dtype=np.int16)
    b = np.array(render_img.convert("RGB"), dtype=np.int16)
    d = np.abs(a - b).max(axis=2)
    mask = np.ones(d.shape, dtype=bool)
    for (x0, y0, x1, y1) in text_rects:
        mask[max(0, int(y0) - 2):int(math.ceil(y1)) + 2, max(0, int(x0) - 2):int(math.ceil(x1)) + 2] = False
    thr = 24
    stats = {
        "pixels": d.size,
        "diff_all": int((d > thr).sum()), "pct_all": float((d > thr).mean() * 100), "mae_all": float(d.mean()),
        "diff_notext": int(((d > thr) & mask).sum()), "pct_notext": float(((d > thr) & mask).sum() / mask.sum() * 100),
        "mae_notext": float(d[mask].mean()), "text_area_pct": float((~mask).mean() * 100),
    }
    heat = np.zeros(d.shape + (3,), dtype=np.uint8)
    heat[..., 0] = np.clip(d * 4, 0, 255)
    heat[..., 1] = np.where(mask, 0, 60)
    return stats, Image.fromarray(heat, "RGB")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("json")
    ap.add_argument("--image-dir", required=True)
    ap.add_argument("--figma-png")
    ap.add_argument("--out", required=True)
    ap.add_argument("--diff")
    ap.add_argument("--calib")
    ap.add_argument("--classes")
    ap.add_argument("--screen", nargs=2, type=int, metavar=("W", "H"), help="simule l'écran W x H (Root à l'échelle, texte TextScaled)")
    ap.add_argument("--crop", nargs=4, type=int, metavar=("X0", "Y0", "X1", "Y1"), help="rogne la sortie (px de sortie) avant --zoom")
    ap.add_argument("--zoom", type=int, default=1, help="agrandissement entier du rognage (règle du vault : x3)")
    a = ap.parse_args()
    import json
    data = P.load(a.json)
    data["meta"]["screen"] = "UI_Rewards_F2R"
    calib = json.load(open(a.calib, encoding="utf-8")) if a.calib else None
    classes = json.load(open(a.classes, encoding="utf-8")) if a.classes else None
    root, ctx = P.build_plan(data, a.image_dir, calib, None, classes)
    global UI_SCALE
    if a.screen:
        UI_SCALE = min(a.screen[0] / data["tree"]["w"], a.screen[1] / data["tree"]["h"])
    R = render(root, data, a.image_dir)
    if a.screen:
        bgc = R.canvas.getpixel((0, 0))[:3]  # le même fond que la maquette
        img, s = render_screen(R, root, data, a.screen[0], a.screen[1], bgc)
        print("écran %dx%d : échelle de la fenêtre %.3f" % (a.screen[0], a.screen[1], s))
        if a.crop:
            img = img.crop(tuple(a.crop))
        if a.zoom > 1:
            img = img.resize((img.width * a.zoom, img.height * a.zoom), Image.LANCZOS)
        img.convert("RGB").save(a.out)
        return
    img = R.result()
    img.save(a.out)
    n, bad, skipped = box_report(data, root)
    print("boîtes comparées : %d, décalées de plus de 1 px : %d, calques absents du plan (texte fusionné) : %d" % (n, len(bad), skipped))
    if bad:
        print("  ", bad[:20])
    if a.figma_png:
        rects = []
        for fid, local, lines in R.text_boxes:
            pass
        # boîtes de texte en px de sortie : celles des nœuds du plan qui portent du texte
        pb = plan_abs_boxes(root, data["tree"]["w"], data["tree"]["h"])
        for pn in P.walk(root):
            if pn["text"] and pn["figma_id"] in pb and pn["visible"]:
                x, y, w, h = pb[pn["figma_id"]]
                rects.append((x, y, x + w, y + h))
        stats, heat = compare(img, a.figma_png, rects)
        print(json.dumps(stats, indent=1))
        if a.diff:
            heat.save(a.diff)


if __name__ == "__main__":
    main()
