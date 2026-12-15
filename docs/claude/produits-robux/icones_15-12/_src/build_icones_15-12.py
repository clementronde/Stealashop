# -*- coding: utf-8 -*-
"""Icônes du 15/12 pour Cantin (L-831, L-910 point 5).

Offres Robux encore grises sur le Creator Hub (PNG 512 x 512, fond transparent, découpés en cercle par Roblox) et icône
du tapis du bandeau « Unlocked » (UI_NextPurchase). Tout est composé à partir d'images déjà validées, sans rien redessiner :
  - sceau dentelé, chiffres (contour arrondi) et durées « 10 MIN » : la recette d'ICO-001, importée en lecture seule depuis
    StealAShop-Art\\Icons\\Manquantes_2026-12-13\\_src (jamais relancée : elle réécrirait les icônes validées) ;
  - images : celles de la boutique v9 (PNG Figma de tools\\clement\\figma2roblox\\data\\images et leurs versions 512 publiées
    le 14/12, StealAShop-Art\\Icons\\Manquantes_2026-12-14), posées comme dans la maquette (data\\boutique_v9_390.json :
    position, côté, rotation, ordre) ;
  - bulles : la bulle de BB_TrainBubblePaid (disque, icône Speed du HUD, « ×N » en bas) revue par Clément le 15/12 : plus
    de liseré doré, contour sombre de la famille (14142B), fond aux couleurs de rareté (Config/Rarities, cases de la
    boutique v26) : ×10 Epic, ×20 Mythic, ×50 et ×100 arc-en-ciel Secret avec les rayons validés de la boutique ;
  - Sleeping Guards : l'icône du jeu UI_Icon_Sleep ; tapis : la chaussure de la carte pub du tapis + les chevrons Upgrades.

Lancer (Pillow, numpy, OpenCV) :  py -B "C:\\...\\icones_15-12\\_src\\build_icones_15-12.py"
Écrit les PNG, planche_icones_15-12.jpg, planche_bulles_15-12.jpg et planche_bulles_fond_qui_tourne_15-12.jpg (6 images
du dégradé qui tourne, pour l'animer en jeu) dans le dossier parent ; contrôle chaque image (512, RGBA, coins vides,
rien hors du cercle sûr de Roblox pour les offres, rien de coupé au bord pour l'icône du bandeau).
"""
import math
import os
import sys

sys.dont_write_bytecode = True
ICO001 = r"C:\Users\Charment\Documents\StealAShop-Art\Icons\Manquantes_2026-12-13\_src"
sys.path.insert(0, ICO001)

import cv2  # noqa: E402
import numpy as np  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

import build_offres as bo  # noqa: E402  sceau, durées « 10 MIN », chiffres 26/11
import compose as cp  # noqa: E402       chiffre des échelles ×N
import label_round as lr  # noqa: E402   contour arrondi (règle de Clément du 13/12)

cp.render_label = lr.render

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
ART = bo.ART
M14 = os.path.join(ART, r"Icons\Manquantes_2026-12-14")
F2R = r"C:\Users\Charment\Documents\Stealashop\tools\clement\figma2roblox\data\images"
GEN = os.path.join(ART, r"References\UI\_Notre_jeu\Images_UI\generees")
SS = bo.SS
NAVY = bo.NAVY
R_SAFE = 247.0  # Roblox découpe gamepasses et produits en cercle (r = 256) : 1 px de marge sous 248, comme ICO-001

SRC = {
    "pile": os.path.join(M14, "UI_F2R_Pile.png"),                 # carte ×4 Cash (Figma 765a8148)
    "coffre": os.path.join(M14, "UI_F2R_CoffreBillets.png"),      # carte ×8 Cash (Figma f53d7292)
    "coffre_max": os.path.join(M14, "UI_F2R_CoffreMax.png"),      # carte ×16 Cash, 6 fois (Figma 393d2642)
    "shoe_red": os.path.join(F2R, "3416a49c.png"),                # Speed de la boutique et carte pub du tapis
    "shoe_blue": os.path.join(ART, r"UI\_A_importer\UI_Icon_Speed.png"),  # icône Speed du HUD, dans les bulles
    "sleep": os.path.join(GEN, "UI_Icon_Sleep.png"),              # carte et bouton Sleeping Guards
    "upgrades": os.path.join(GEN, "UI_Icon_Upgrades.png"),        # bouton Upgrades du HUD
}
_cache = {}


def src(name):
    if name not in _cache:
        _cache[name] = Image.open(SRC[name]).convert("RGBA")
    return _cache[name]


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def resized(im, k):
    w, h = im.size
    return im.convert("RGBa").resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS).convert("RGBA")


# ---------------------------------------------------------------- piles d'images de la boutique v9 (Figma)
# (x, y, côté, rotation Figma en degrés, sens inverse des aiguilles) ; image en FIT dans le carré ; ordre = ordre de dessin.
CASH16 = [(0, 15.22, 69.61, -8), (76.68, 20.74, 69.61, 7), (37.74, 0, 64.97, 0),
          (29.62, 8.12, 88.17, 0), (91.99, 50.72, 58.01, 8), (9.61, 45.85, 58.01, -6)]
BOOST_SPEED = {   # cartes Boosts ×2, ×4, ×8, ×16 : 1, 2, 3 chaussures, puis la pile de 8
    1: [(0, 0, 86, 0)],
    2: [(0, 0, 72.73, -8), (6.68, 25.27, 72.73, 4)],
    3: [(0, 0, 65.29, -10), (4.33, 35.72, 72.28, 0), (17.59, 17.5, 65.29, 8)],
    8: [(19.92, 0, 47.45, 0), (14.34, 48.85, 58.62, 0), (34.69, 70.55, 47.45, 5), (5.99, 64.25, 53.04, -3),
        (29.99, 46.03, 50.24, 6), (0, 41.06, 53.04, -5), (33.41, 21.89, 50.24, 8), (4.12, 16.29, 50.24, -8)],
}
BUY_SPEED = {     # tuiles « Buy Speed » : 10 min, 30 min, 1 h, 3 h, 8 h
    10: [(1.2, 28.8, 87.5, 0)],
    30: [(6.4, 36.4, 86.4, -8), (14.4, 66.5, 86.4, 4)],
    60: [(-3.9, 17.8, 80.6, -10), (1.4, 61.9, 89.2, 0), (17.8, 39.4, 80.6, 8)],
    180: [(-17.8, 7.3, 109.4, -8), (8.6, 109.4, 120.9, 0), (32.6, 71.4, 115.2, 5), (-16.0, 65.2, 115.2, -4),
          (33.2, 16.8, 109.4, 8)],
    480: [(8.6, -5.8, 97.9, 0), (-2.9, 95, 120.9, 0), (39.1, 139.8, 97.9, 5), (-20.1, 126.8, 109.4, -3),
          (29.4, 89.2, 103.6, 6), (-32.4, 78.9, 109.4, -5), (36.5, 39.4, 103.6, 8), (-23.9, 27.8, 103.6, -8)],
}


def stack(image, items, unit=4.0):
    """Pose les copies comme Figma (centre du cadre tourné, cf. f2r_plan.convert) ; rend le calque recadré."""
    pieces = []
    for (x, y, s, rot) in items:
        th = math.radians(rot)
        cx = x + (s / 2) * math.cos(th) + (s / 2) * math.sin(th)
        cy = y - (s / 2) * math.sin(th) + (s / 2) * math.cos(th)
        im = resized(image, s * unit / max(image.size))
        if rot:
            im = im.rotate(rot, resample=Image.BICUBIC, expand=True)
        pieces.append((im, cx * unit, cy * unit))
    x0 = min(px - im.width / 2 for im, px, py in pieces)
    y0 = min(py - im.height / 2 for im, px, py in pieces)
    x1 = max(px + im.width / 2 for im, px, py in pieces)
    y1 = max(py + im.height / 2 for im, px, py in pieces)
    canvas = Image.new("RGBA", (int(x1 - x0) + 4, int(y1 - y0) + 4), (0, 0, 0, 0))
    for im, px, py in pieces:
        canvas.alpha_composite(im, (int(round(px - im.width / 2 - x0)) + 2, int(round(py - im.height / 2 - y0)) + 2))
    return canvas.crop(canvas.getbbox())


def fit_into(im, w, h):
    """Réduit (ou agrandit) l'image recadrée pour tenir dans w x h."""
    im = im.crop(im.getbbox())
    return resized(im, min(w / im.width, h / im.height))


def put(canvas, im, cx, cy):
    bb = im.getbbox()
    canvas.alpha_composite(im, (int(round(cx - (bb[0] + bb[2]) / 2)), int(round(cy - (bb[1] + bb[3]) / 2))))


# ---------------------------------------------------------------- chiffres ×N des gamepasses (= ICO-001, après réduction)
def label_rmax_shrunk(text, p):
    g, full, anc = lr.render(text, p["size"], p["angle"], 20.0, 2, (0.5, 4.5))
    fm = np.array(Image.fromarray(full).resize((full.shape[1] // SS, full.shape[0] // SS), Image.BOX)) > 60
    ys, xs = np.nonzero(fm)
    X = xs + 0.5 + p["center"][0] - anc[0]
    Y = ys + 0.5 + p["center"][1] - anc[1]
    return float(np.hypot(22 + X * 467 / 512 - 256, 22 + Y * 467 / 512 - 256).max())


def fit_label(text, size, angle, center):
    cx, cy = center
    for _ in range(60):
        p = dict(size=size, angle=angle, center=(cx, cy))
        if label_rmax_shrunk(text, p) <= R_SAFE:
            return p
        cx, cy = cx - 1.0, cy - 1.0
    raise RuntimeError(text)


# ---------------------------------------------------------------- 1. gamepasses ×4, ×8, ×16 Cash
# Sceau vert de ×2 Cash (45D63A, CardColor de DoubleCash) ; chiffre et réduction d'ICO-001 (validés le 13/12) ;
# image de la carte de la boutique : ×4 pile, ×8 coffre, ×16 pile de 6 coffres (13/12 soir : jamais la même image).
CASH_TIERS = [
    ("GP_CashTier4", "×4", (155.0, 8.0, (376.0, 334.5))),
    ("GP_CashTier8", "×8", (155.0, 8.0, (377.5, 337.0))),
    ("GP_CashTier16", "×16", (123.0, 8.25, (370.5, 356.0))),
]


def cash_symbol(name):
    if name == "GP_CashTier4":
        return fit_into(src("pile"), 330, 270), (236, 238)
    if name == "GP_CashTier8":
        return fit_into(src("coffre"), 312, 300), (238, 236)
    return fit_into(stack(src("coffre_max"), CASH16), 372, 316), (242, 236)


def cash_tier(name, text, lab):
    p = fit_label(text, *lab)
    label, _full = cp.label_layer(text, **p)
    img = bo.seal_layer("45D63A")
    sym, c = cash_symbol(name)
    put(img, sym, *c)
    img.alpha_composite(label)
    return cp.shrink(img)


# ---------------------------------------------------------------- 2. packs de Speed (famille DP_Cash du 26/11)
# Sceau de la CardColor de chaque produit (Config/Monetization) ; chaussures rouges de la tuile « Buy Speed » de la
# boutique (1, 2, 3, 5, 8) ; durée en gros, comme DP_Cash10 (« 10 MIN », « 1H »).
SPEED_PACKS = [
    ("DP_Speed10", "5BC8FF", "10 MIN", 10),
    ("DP_Speed30", "3FB1F5", "30 MIN", 30),
    ("DP_Speed60", "2F95E8", "1H", 60),
    ("DP_Speed180", "2A76D6", "3H", 180),
    ("DP_Speed480", "2A57C2", "8H", 480),
]
SPEED_BOX = {10: (300, 230), 30: (292, 282), 60: (292, 292), 180: (300, 300), 480: (300, 304)}


def speed_pack(color, label, minutes):
    img = bo.seal_layer(color)
    w, h = SPEED_BOX[minutes]
    put(img, fit_into(stack(src("shoe_red"), BUY_SPEED[minutes]), w, h), 240, 232)
    top = bo.new_layer()
    bo.cash_label(top, label, (374, 348) if label.endswith("MIN") else bo.LABEL_C)
    img.alpha_composite(bo.down(top))
    return img


# ---------------------------------------------------------------- 3. Sleeping Guards 60s
def sleep_guards():
    img = bo.seal_layer("5B4BE0")  # CardColor de la carte (Config/Monetization, ShopBoosts)
    put(img, fit_into(src("sleep"), 300, 300), 236, 232)
    top = bo.new_layer()
    bo.add_label(top, None, (376, 350), size=bo.LBL["size"],
                 lines=[("60", bo.MIN_LINES["size_num"]), ("SEC", bo.MIN_LINES["size_unit"])])
    img.alpha_composite(bo.down(top))
    return img


# ---------------------------------------------------------------- 4. bulles payantes du tapis (BB_TrainBubblePaid)
# Retour de Clément (15/12) : « varie les couleurs, ×50 et ×100 multicolores avec fond qui bouge, retire les contours
# jaunes, ×20 fond rouge mythique, ×10 fond violet épique ». Disque de la bulle du jeu (icône Speed du HUD en haut,
# « ×N » en bas), sans liseré doré, contour sombre de la famille (14142B), fond aux couleurs de rareté :
#   - Epic A855F7 et Mythic FF3B5C (Config/Rarities, textes EPIC et MYTHIC des cases de la boutique v26), plus clairs en haut
#     et plus sombres en bas comme les cartes de la boutique (carte Exclusive Crate C76BFF -> 4B1C9E ; badge NEW FF6B6B ->
#     FF3B5C -> C81E3C) ;
#   - Secret : l'arc-en-ciel de Config/Rarities (FF3B3B, FFC21A, 3BE15A, 2F9BFF, A855F7, = case SECRET de la boutique) en
#     UIGradient à 45°, avec les rayons blancs validés de la boutique (Rays 799494ab de la case DIVINE, à 50 %) ;
#     ×100, plus riche : l'arc-en-ciel deux fois, les rayons fins (Rays 7a1521f2), la lueur or pâle du Divine (FFE9A8) et
#     les étincelles de la famille.
# En jeu, le fond bouge : le dégradé (UIGradient) tourne, et les rayons aussi pour ×100 (planche de 6 images à part).
BUBBLE_R, BUBBLE_EDGE = 226.0, 16.0          # disque, puis contour 14142B : rayon total 242 (cercle sûr de Roblox : 247)
SECRET = ["FF3B3B", "FFC21A", "3BE15A", "2F9BFF", "A855F7"]
FONDS = {
    "epic": [(0.0, "C76BFF"), (0.55, "A855F7"), (1.0, "4B1C9E")],
    "mythic": [(0.0, "FF6B6B"), (0.55, "FF3B5C"), (1.0, "C81E3C")],
    "secret": [(i / 4, c) for i, c in enumerate(SECRET)],
    "secret2": [(i / 9, c) for i, c in enumerate(SECRET + SECRET)],
}
BUBBLES = [   # nom, chiffre, chaussures (1, 2, 3, puis la pile de 8 des cartes Speed), fond
    ("DP_Bubble10", "×10", 1, dict(fond="epic", rot=90.0, note="Epic A855F7")),
    ("DP_Bubble20", "×20", 2, dict(fond="mythic", rot=90.0, note="Mythic FF3B5C")),
    ("DP_Bubble50", "×50", 3, dict(fond="secret", rot=45.0, rays="799494ab", rays_a=0.5, note="Secret + rayons")),
    ("DP_Bubble100", "×100", 8, dict(fond="secret2", rot=45.0, rays="7a1521f2", rays_a=0.6, glow=True, spin=True,
                                     sparks=[(128.0, 136.0, 21.0), (392.0, 118.0, 16.0), (400.0, 250.0, 11.0),
                                             (112.0, 252.0, 12.0)],
                                     note="Secret x2 + rayons, lueur Divine")),
]


def gradient_img(keys, rot, R):
    """UIGradient de Roblox sur le disque : t = 0,5 + projection sur l'axe tourné de `rot` (sens horaire) / diamètre."""
    xs = (np.arange(bo.B, dtype=np.float32) + 0.5) / SS - 256.0
    X, Y = np.meshgrid(xs, xs)
    th = math.radians(rot)
    t = np.clip(0.5 + (X * math.cos(th) + Y * math.sin(th)) / (2 * R), 0, 1)
    del X, Y
    pos = [k[0] for k in keys]
    chans = [np.interp(t, pos, [hexrgb(k[1])[c] for k in keys]).astype(np.float32) for c in range(3)]
    return Image.fromarray(np.clip(np.dstack(chans) + 0.5, 0, 255).astype(np.uint8), "RGB")


def rays_layer(hash8, R, spin, alpha, clip):
    """Rayons blancs validés (PNG Figma de la boutique) : bout des rayons au bord du disque, tournés de `spin`."""
    im = Image.open(os.path.join(F2R, hash8 + ".png")).convert("RGBA")
    bb = im.getbbox()
    im = resized(im, (2 * R * SS) / (bb[2] - bb[0]))
    if spin:
        im = im.rotate(-spin, resample=Image.BICUBIC)            # sens horaire, comme Rotation de Roblox
    L = bo.new_layer()
    x, y = (bo.B - im.width) // 2, (bo.B - im.height) // 2
    L.alpha_composite(im.crop((max(0, -x), max(0, -y), im.width, im.height)), (max(0, x), max(0, y)))
    a = np.array(L.getchannel("A"), np.float32) * alpha * (np.array(clip, np.float32) / 255)
    L.putalpha(Image.fromarray(a.astype(np.uint8), "L"))
    return L


def bubble_bg(spec, rot, spin):
    R = BUBBLE_R
    L = bo.new_layer()
    bo.fill_mask(L, bo.circle_mask(R + BUBBLE_EDGE), bo.SEAL_DARK)
    disc = bo.circle_mask(R)
    bo.fill_mask(L, disc, gradient_img(FONDS[spec["fond"]], rot, R))
    if spec.get("rays"):
        L.alpha_composite(rays_layer(spec["rays"], R, spin, spec["rays_a"], disc))
    if spec.get("glow"):
        bo.fill_mask(L, bo.glow_mask(256, 200, 0.8 * R, disc), hexrgb("FFE9A8"), 0.55)
    return bo.down(L)


def bubble(text, shoes, spec, turn=0.0):
    """La bulle ; `turn` : quart de tour du fond (UIGradient et, pour ×100, rayons) pour les images du fond qui bouge."""
    R, D = BUBBLE_R, 2 * BUBBLE_R
    img = bubble_bg(spec, spec["rot"] + turn, turn / 6 if spec.get("spin") else 0.0)
    top_y = 256 - R
    icon_c = (256, top_y + 0.36 * D)                                # Icon : position (0,5 ; 0,36), taille 0,5 du disque
    if shoes == 1:
        put(img, fit_into(src("shoe_blue"), 0.5 * D, 0.5 * D), *icon_c)
    else:                                                           # 2, 3 puis 8 chaussures : cartes Speed de la boutique
        put(img, fit_into(stack(src("shoe_blue"), BOOST_SPEED[shoes]), 0.60 * D, 0.50 * D), icon_c[0], icon_c[1] - 4)
    if spec.get("sparks"):
        img.alpha_composite(cp.sparkles_layer(spec["sparks"]))
    # « ×N » en bas du disque, centré (0,5 ; 0,7), penché comme dans le jeu (-10° Roblox) ; chiffres de la famille.
    size = 150.0 if len(text) <= 3 else 118.0
    center = (256.0, top_y + 0.70 * D)
    for _ in range(40):
        g, full, anc = lr.render(text, size, 10.0, 20.0, 2, (0.5, 4.5))
        fm = np.array(Image.fromarray(full).resize((full.shape[1] // SS, full.shape[0] // SS), Image.BOX)) > 60
        ys, xs = np.nonzero(fm)
        r = np.hypot(xs + 0.5 + center[0] - anc[0] - 256, ys + 0.5 + center[1] - anc[1] - 256).max()
        if r <= R_SAFE - 4:
            break
        size -= 2.0
    lab, _ = cp.label_layer(text, size=size, angle=10.0, center=center)
    img.alpha_composite(lab)
    return img


def frames_sheet(path):
    """Le fond qui bouge (pas un livrable Creator Hub) : 6 images du dégradé qui tourne de 60° en 60°."""
    font = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 24)
    small = ImageFont.truetype(r"C:\Windows\Fonts\segoeui.ttf", 19)
    S = 240
    rows = [b for b in BUBBLES if b[3].get("rays")]
    sheet = Image.new("RGB", (20 + 6 * (S + 14), 20 + len(rows) * (S + 112)), (38, 38, 52))
    d = ImageDraw.Draw(sheet)
    for r, (name, text, shoes, spec) in enumerate(rows):
        y = 20 + r * (S + 112)
        extra = " ; rayons : +0, 10 ... 50°" if spec.get("spin") else ""
        d.text((20, y), "%s : UIGradient.Rotation %d° + 0, 60 ... 300° (en jeu : tourne sans arrêt)%s"
               % (name, spec["rot"], extra), font=font, fill=(255, 255, 255))
        keys = ", ".join("%s %.2f" % (c, p) for p, c in FONDS[spec["fond"]])
        d.text((20, y + 32), "ColorSequence : " + keys, font=small, fill=(190, 190, 205))
        for k in range(6):
            im = bubble(text, shoes, spec, turn=60.0 * k)
            th = im.convert("RGBa").resize((S, S), Image.LANCZOS).convert("RGBA")
            sheet.paste(th, (20 + k * (S + 14), y + 62), th)
            d.text((20 + k * (S + 14) + S // 2 - 22, y + 62 + S + 4), "+%d°" % (60 * k), font=small, fill=(190, 190, 205))
    sheet.save(path, quality=92)


# ---------------------------------------------------------------- 5. icône du tapis du bandeau Unlocked
def navy_outline(im, T=90.0):
    """Contour noir d'une source -> #040435 (pixels sombres seulement, en proportion) ; = ICO-001."""
    a = np.array(im.convert("RGBA")).astype(float)
    k = np.clip((T - a[..., :3].max(2)) / T, 0, 1)
    a[..., :3] = a[..., :3] + k[..., None] * np.array(NAVY, float)
    return Image.fromarray(a.round().clip(0, 255).astype(np.uint8), "RGBA")


def sticker(im, extra_navy=5.0, white=8.0, margin=14):
    """Liseré des tuiles d'ICO-001 (et des icônes de trails du bandeau) : contour #040435 puis bord blanc ; 512, centré."""
    a = np.array(im.getchannel("A"))
    up = cv2.resize(a, None, fx=SS, fy=SS, interpolation=cv2.INTER_LINEAR)
    dist = cv2.distanceTransform((up < 128).astype(np.uint8), cv2.DIST_L2, cv2.DIST_MASK_PRECISE)

    def ring(w):
        r = np.clip(w * SS + 0.5 - dist, 0, 1)
        return Image.fromarray((r * 255).astype(np.uint8)).resize(im.size, Image.BOX)
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    for w, col in ((extra_navy + white, (255, 255, 255)), (extra_navy, NAVY)):
        lay = Image.new("RGBA", im.size, col + (255,))
        lay.putalpha(ring(w))
        out.alpha_composite(lay)
    out.alpha_composite(im)
    crop = out.crop(out.getbbox())
    s = min(1.0, (512 - 2 * margin) / max(crop.size))
    if s < 1.0:
        crop = resized(crop, s)
    fin = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    fin.alpha_composite(crop, ((512 - crop.width) // 2, (512 - crop.height) // 2))
    return fin


def treadmill_upgrade():
    W = Image.new("RGBA", (800, 800), (0, 0, 0, 0))
    put(W, fit_into(src("shoe_red"), 560, 400), 350, 320)
    put(W, navy_outline(fit_into(src("upgrades"), 330, 330)), 580, 530)
    return sticker(W)


# ---------------------------------------------------------------- contrôles, planche
def rmax(im, thr=8):
    a = np.array(im.getchannel("A")) > thr
    ys, xs = np.nonzero(a)
    return float(np.hypot(xs + 0.5 - 256, ys + 0.5 - 256).max())


def check(name, im, round_crop):
    errs = []
    if im.size != (512, 512):
        errs.append("taille %s" % (im.size,))
    if im.mode != "RGBA":
        errs.append("mode %s" % im.mode)
    a = np.array(im.getchannel("A"))
    if max(a[0, 0], a[0, -1], a[-1, 0], a[-1, -1]) != 0:
        errs.append("coins non transparents")
    edge = max(a[0, :].max(), a[-1, :].max(), a[:, 0].max(), a[:, -1].max())
    if edge > 0:
        errs.append("pixel opaque sur le bord (coupé)")
    r = rmax(im)
    if round_crop and r > 248.0:
        errs.append("sort du cercle de Roblox (r = %.1f)" % r)
    print("%-28s r_max %.1f  %s" % (name, r, "OK" if not errs else "ERREUR : " + ", ".join(errs)))
    return not errs


def planche(items, path, cols=3):
    font = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 26)
    small = ImageFont.truetype(r"C:\Windows\Fonts\segoeui.ttf", 20)
    cw, ch, top = 512 + 24 + 100 + 40, 512 + 96, 74
    rows = (len(items) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cw + 20, rows * ch + 20), (38, 38, 52))
    d = ImageDraw.Draw(sheet)
    for i, (name, im, note) in enumerate(items):
        x, y = 20 + (i % cols) * cw, 20 + (i // cols) * ch
        sheet.paste(im, (x, y + top), im)
        th = im.convert("RGBa").resize((100, 100), Image.LANCZOS).convert("RGBA")
        sheet.paste(th, (x + 512 + 24, y + top + 206), th)
        d.text((x, y + 4), name + ".png", font=font, fill=(255, 255, 255))
        d.text((x, y + 40), note, font=small, fill=(190, 190, 205))
        d.text((x + 512 + 24, y + top + 316), "100 px", font=small, fill=(190, 190, 205))
    sheet.save(path, quality=92)


def zoom_sheet(items, path):
    """Contrôle : chaque vignette de 100 px agrandie 3 fois (pas un livrable)."""
    cols = 7
    rows = (len(items) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * 310 + 10, rows * 310 + 10), (38, 38, 52))
    for i, (name, im, note) in enumerate(items):
        th = im.convert("RGBa").resize((100, 100), Image.LANCZOS).convert("RGBA")
        z = th.resize((300, 300), Image.NEAREST)
        sheet.paste(z, (10 + (i % cols) * 310, 10 + (i // cols) * 310), z)
    sheet.save(path, quality=92)


def main():
    made = []
    for name, text, lab in CASH_TIERS:
        made.append((name, cash_tier(name, text, lab), "sceau ×2 Cash + carte boutique", True))
    for name, color, label, minutes in SPEED_PACKS:
        made.append((name, speed_pack(color, label, minutes), "tuile Buy Speed", True))
    made.append(("DP_SleepGuards", sleep_guards(), "UI_Icon_Sleep", True))
    for name, text, shoes, spec in BUBBLES:
        made.append((name, bubble(text, shoes, spec), "bulle " + spec["note"], True))
    made.append(("UI_Icon_Upgrade_Treadmill", treadmill_upgrade(), "bandeau Unlocked", False))
    ok = True
    for name, im, note, round_crop in made:
        im.save(os.path.join(OUT, name + ".png"))
        ok = check(name, im, round_crop) and ok
    order = [m for m in made if m[0].startswith("DP_Bubble")] + [m for m in made if not m[0].startswith("DP_Bubble")]
    planche([(n, im, note) for n, im, note, _ in order], os.path.join(OUT, "planche_icones_15-12.jpg"))
    planche([(n, im, note) for n, im, note, _ in order if n.startswith("DP_Bubble")],
            os.path.join(OUT, "planche_bulles_15-12.jpg"), cols=2)
    frames_sheet(os.path.join(OUT, "planche_bulles_fond_qui_tourne_15-12.jpg"))
    if len(sys.argv) > 1:
        zoom_sheet([(n, im, note) for n, im, note, _ in order], sys.argv[1])
    print("tout est bon" if ok else "ERREURS : voir plus haut")


if __name__ == "__main__":
    main()
