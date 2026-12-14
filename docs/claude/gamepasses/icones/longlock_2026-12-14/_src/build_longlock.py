# -*- coding: utf-8 -*-
"""Long Lock (ex-Quick Lock, clé FastOpen ; PLAN-001 E1, décision de Clément du 13/12) : 2 variantes d'icône
512 x 512 (PNG transparent) et la planche de contrôle.

Famille des icônes de la boutique (recette du 26/11, offres_2026-11-26/_src/build_offres.py, lue telle quelle) :
  - sceau dentelé bleu 2FA8F0 (couleur de la carte FastOpen), contour 14142B, anneau, reflet : celui de Quick Lock ;
  - cadenas : l'image de Clément 22_Icon_Lock (celle de Quick Lock), même taille ;
  - sablier (A) et cadran (B) dessinés ici dans le style du chronomètre de Quick Lock : contour #040435,
    boîtier rouge E8343C, lumière en haut à gauche, reflets blancs ;
  - « ×2 » : Montserrat Black blanc, contour sombre ARRONDI (règle de Clément du 13/12, label_round d'ICO-001),
    ombre en marches, penché de 8°, en bas à droite, rapproché du centre jusqu'à tenir dans la découpe ronde de
    Roblox (rayon 247). Pas de réduction de toute l'icône : le sceau garde la taille de Quick Lock.
Aucune image générée, aucune image d'un autre jeu.

  A  « sablier »  cadenas + sablier (haut presque plein : beaucoup de temps) + ×2
  B  « cadran »   cadenas dont la serrure devient un cadran aux trois quarts plein + ×2

Relançable : py -B build_longlock.py   (Pillow, numpy, OpenCV)
"""
import importlib.util
import math
import os
import sys

sys.dont_write_bytecode = True

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)                                   # ...\icones\longlock_2026-12-14
ICONES = os.path.dirname(OUT)                                 # ...\icones (lecture seule)
OFFRES = os.path.join(ICONES, "offres_2026-11-26")
ART = r"C:\Users\Charment\Documents\StealAShop-Art"
ICO = os.path.join(ART, r"Icons\Manquantes_2026-12-13")
PLANCHE = os.path.join(ART, r"Captures\2026-12-14_LongLock\planche_long_lock.png")


def _load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


bo = _load("build_offres_2611", os.path.join(OFFRES, "_src", "build_offres.py"))   # recette du 26/11
sys.path.insert(0, os.path.join(ICO, "_src"))
import label_round as lr                                        # chiffre à contour arrondi (ICO-001, 13/12)

SS = bo.SS
assert SS == lr.SS
S = bo.S
NAVY, WHITE = bo.NAVY, bo.WHITE
DARK = (20, 20, 43)                                             # 14142B, contour des chiffres
SEAL = "2FA8F0"                                                 # CardColor de FastOpen (Config/Monetization)
R_SAFE = 247.0                                                  # Roblox découpe gamepasses et produits en cercle (r = 256)

# ---------------------------------------------------------------- « ×2 »
LBL = dict(size=142.0, angle=8.2, stroke=20.0, steps=2, step=(0.5, 4.5), center=(380.0, 338.0))


def label_x2(size=LBL["size"], center=LBL["center"]):
    """Calque 512 du « ×2 » ; rapproché du centre pas à pas (1 px) jusqu'à tenir dans le cercle sûr."""
    g, full, anc = lr.render("×2", size, LBL["angle"], LBL["stroke"], LBL["steps"], LBL["step"])
    fm = np.array(Image.fromarray(full).resize((full.shape[1] // SS, full.shape[0] // SS), Image.BOX)) > 60
    ys, xs = np.nonzero(fm)
    cx, cy = center
    for _ in range(80):
        r = float(np.hypot(xs + 0.5 + cx - anc[0] - 256, ys + 0.5 + cy - anc[1] - 256).max())
        if r <= R_SAFE:
            break
        cx, cy = cx - 1.0, cy - 1.0
    else:
        raise RuntimeError("le ×2 ne tient pas dans le cercle")
    big_full = Image.new("L", (bo.B, bo.B), 0)
    big_g = Image.new("L", (bo.B, bo.B), 0)
    x, y = int(round((cx - anc[0]) * SS)), int(round((cy - anc[1]) * SS))
    big_full.paste(Image.fromarray(full), (x, y), Image.fromarray(full))
    big_g.paste(Image.fromarray(g), (x, y), Image.fromarray(g))
    L = bo.new_layer()
    bo.fill_mask(L, big_full, DARK)
    bo.fill_mask(L, big_g, WHITE)
    return bo.down(L), (cx, cy, r)


# ---------------------------------------------------------------- sablier (variante A)
RED, RED_LIGHT, RED_DEEP = bo.RED, bo.RED_LIGHT, bo.RED_DEEP
GLASS, GLASS_SH, GLASS_IN = bo.hexrgb("E4F6FF"), bo.hexrgb("B4E2F8"), bo.hexrgb("CDEEFF")
SAND, SAND_LIGHT, SAND_SH = bo.hexrgb("FFC21A"), bo.hexrgb("FFE066"), bo.hexrgb("E08A00")


def _profile(H, cap_h, bulge, neck, inset=0.0):
    """Demi-largeur du verre à la hauteur y (repère local, 0 = col), rentrée de `inset`."""
    g = H / 2 - cap_h + 2.0                                     # le verre passe un peu sous les bouchons

    def w(y):
        t = 1.0 - min(abs(y), g) / g                            # 0 au bouchon, 1 au col
        return max(1.0, neck + (bulge - neck) * (1.0 - t ** 2.0) ** 0.72 - inset)
    return g, w


def draw_hourglass(d, cx, cy, H=196.0, W=124.0, ang=-12.0, ow_out=9.0, ow_in=4.5, fill_top=0.78):
    """Sablier debout tourné de `ang` degrés autour de (cx, cy) : bouchons rouges, verre clair, sable doré.
    fill_top : part du bulbe du haut remplie de sable (beaucoup de temps qui reste = verrou long)."""
    cap_h, bulge, neck = 24.0, 52.0, 8.0
    g, w = _profile(H, cap_h, bulge, neck)
    gi, wi = _profile(H, cap_h, bulge, neck, inset=ow_in + 1.0)
    a = math.radians(ang)
    ca, sa = math.cos(a), math.sin(a)

    def T(pts):
        return [(S(cx + x * ca - y * sa), S(cy + x * sa + y * ca)) for x, y in pts]

    ys = np.linspace(-g, g, 121)
    glass = [(-w(y), y) for y in ys] + [(w(y), y) for y in ys[::-1]]
    caps = [bo.rrect_pts(-W / 2, -H / 2, W / 2, -H / 2 + cap_h, 9.0),
            bo.rrect_pts(-W / 2, H / 2 - cap_h, W / 2, H / 2, 9.0)]
    # 1. contour extérieur commun
    for poly in [glass] + caps:
        bo.stroke_poly(d, T(poly), S(ow_out), NAVY)
    # 2. verre : clair, ombre à droite, contour fin
    bo.stroke_poly(d, T(glass), S(ow_in), NAVY)
    inner = [(-wi(y), y) for y in ys] + [(wi(y), y) for y in ys[::-1]]
    d.polygon(T(inner), fill=GLASS)
    shade = [(wi(y) * 0.45, y) for y in ys] + [(wi(y), y) for y in ys[::-1]]
    d.polygon(T(shade), fill=GLASS_IN)
    # 3. sable du haut : rempli depuis le col jusqu'à fill_top du bulbe, surface un peu creusée au milieu
    y_s = -gi * fill_top
    top_ys = np.linspace(y_s, -1.0, 60)
    xs = np.linspace(-wi(y_s), wi(y_s), 41)
    surf = [(x, y_s + 7.0 * (1 - (x / wi(y_s)) ** 2)) for x in xs]
    sand_top = surf + [(wi(y), y) for y in top_ys] + [(-wi(y), y) for y in top_ys[::-1]]
    d.polygon(T(sand_top), fill=SAND)
    light = [(x, y + 0.0) for x, y in surf] + [(x * 0.92, y + 13.0) for x, y in surf[::-1]]
    d.polygon(T(light), fill=SAND_LIGHT)
    right = [(wi(y) * 0.55, y) for y in top_ys] + [(wi(y), y) for y in top_ys[::-1]]
    d.polygon(T(right), fill=SAND_SH)
    # 4. filet de sable et petit tas en bas
    y_b = gi * 0.80
    st = T([(0.0, -2.0), (0.0, y_b - 4.0)])
    d.line(st, fill=SAND, width=int(S(4.6)))
    pile_top = [(x, y_b + (gi - y_b) * (abs(x) / wi(gi * 0.97)) ** 1.6) for x in np.linspace(-wi(gi * 0.97), wi(gi * 0.97), 41)]
    pile = pile_top + [(wi(gi * 0.97), gi + 1.0), (-wi(gi * 0.97), gi + 1.0)]
    d.polygon(T(pile), fill=SAND)
    d.polygon(T([(x, y) for x, y in pile_top if x > 0] + [(wi(gi * 0.97), gi + 1.0), (0.0, gi + 1.0)]), fill=SAND_SH)
    # 5. reflets blancs du verre (à gauche des deux bulbes)
    for (y0, y1) in ((-gi * 0.86, -gi * 0.55), (gi * 0.30, gi * 0.52)):
        p = T([(-wi(y0) * 0.62, y0), (-wi(y1) * 0.62, y1)])
        bo.seg(d, p[0], p[1], 6.0)
    # 6. bouchons rouges par-dessus : ombre en bas, lumière en haut, reflet
    for poly, (y0, y1) in zip(caps, ((-H / 2, -H / 2 + cap_h), (H / 2 - cap_h, H / 2))):
        bo.stroke_poly(d, T(poly), S(ow_in), NAVY)
        d.polygon(T(poly), fill=RED_DEEP)
        d.polygon(T(bo.rrect_pts(-W / 2, y0, W / 2, y1 - 6.0, 8.0)), fill=RED)
        d.polygon(T(bo.rrect_pts(-W / 2 + 6.0, y0 + 3.0, W / 2 - 10.0, y0 + 9.0, 3.0)), fill=RED_LIGHT)
        p = T([(-W / 2 + 12.0, y0 + 6.0), (-W / 2 + 34.0, y0 + 6.0)])
        bo.seg(d, p[0], p[1], 4.4)


# ---------------------------------------------------------------- cadran sur la serrure (variante B)
KEYHOLE = (142.2, 158.0)        # centre de la serrure de 22_Icon_Lock (256 px), mesuré ; cadran centré un peu plus bas


def draw_dial(d, cx, cy, R, sweep=(-90.0, 180.0), ow=6.0):
    """Cadran rond : contour #040435, cadran blanc, trois quarts écoulables en bleu clair (le temps qui reste),
    4 graduations, une aiguille vers la fin du secteur, moyeu doré, reflet."""
    bo.circ(d, cx, cy, R + ow, NAVY)
    bo.circ(d, cx, cy, R, bo.hexrgb("D7DEEC"))
    bo.circ(d, cx - R * 0.04, cy - R * 0.05, R * 0.95, bo.hexrgb("F7F9FD"))
    pts = [(S(cx), S(cy))]
    for i in range(61):
        t = math.radians(sweep[0] + (sweep[1] - sweep[0]) * i / 60)
        pts.append((S(cx + R * 0.90 * math.cos(t)), S(cy + R * 0.90 * math.sin(t))))
    d.polygon(pts, fill=bo.hexrgb("5CBCFF"))
    for k in range(4):
        t = math.radians(k * 90 - 90)
        p0 = (S(cx + R * 0.62 * math.cos(t)), S(cy + R * 0.62 * math.sin(t)))
        p1 = (S(cx + R * 0.86 * math.cos(t)), S(cy + R * 0.86 * math.sin(t)))
        bo.seg(d, p0, p1, 5.5, NAVY)
    t = math.radians(sweep[1])
    bo.seg(d, (S(cx), S(cy)), (S(cx + R * 0.70 * math.cos(t)), S(cy + R * 0.70 * math.sin(t))), 7.5, NAVY)
    bo.seg(d, (S(cx), S(cy)), (S(cx), S(cy - R * 0.50)), 7.5, NAVY)
    bo.circ(d, cx, cy, 8.0, NAVY)
    bo.circ(d, cx, cy, 3.6, bo.GOLD)


# ---------------------------------------------------------------- les deux variantes
LOCK_SCALE = 0.96               # Quick Lock : load("lock", 0.96) au centre (244, 232)


def variant_a():
    """Comme Quick Lock (cadenas au centre, minuteur posé devant un coin), mais le minuteur est un sablier en bas à
    gauche et le « ×2 » prend la place du chronomètre en bas à droite."""
    img = bo.seal_layer(SEAL)
    bo.paste_c(img, bo.load("lock", 0.92), 252.0, 222.0)
    img.alpha_composite(bo.layer_down(lambda d, L: draw_hourglass(d, 152.0, 300.0, H=156.0, W=100.0, ang=-14.0)))
    lab, info = label_x2()
    img.alpha_composite(lab)
    return img, info


def variant_b():
    img = bo.seal_layer(SEAL)
    lock = bo.load("lock", LOCK_SCALE)
    cx, cy = 240.0, 228.0
    bb = lock.getbbox()
    ox, oy = int(round(cx - (bb[0] + bb[2]) / 2)), int(round(cy - (bb[1] + bb[3]) / 2))
    bo.note_r(lock, ox, oy)
    img.alpha_composite(lock, (ox, oy))
    kx, ky = ox + KEYHOLE[0] * LOCK_SCALE, oy + (KEYHOLE[1] + 6.0) * LOCK_SCALE
    img.alpha_composite(bo.layer_down(lambda d, L: draw_dial(d, kx, ky, 49.0)))
    lab, info = label_x2()
    img.alpha_composite(lab)
    return img, info


# ---------------------------------------------------------------- planche
FONT_T = r"C:\Windows\Fonts\segoeuib.ttf"
FONT_N = r"C:\Windows\Fonts\segoeui.ttf"
BG = (28, 28, 36)
CARD = bo.hexrgb(SEAL)


def small(im, n):
    return im.convert("RGBa").resize((n, n), Image.LANCZOS).convert("RGBA")


def build_planche(icons):
    refs = [
        ("UI_Icon_GP_FastOpen", "Quick Lock actuelle (26/11)", os.path.join(OFFRES, "UI_Icon_GP_FastOpen.png")),
        ("UI_Icon_GP_x2Cash", "×2 Cash, billets v2 (13/12)", os.path.join(ICO, "UI_Icon_GP_x2Cash.png")),
        ("UI_Icon_GP_AutoCollect", "Auto Collect (26/11)", os.path.join(OFFRES, "UI_Icon_GP_AutoCollect.png")),
    ]
    W, H = 1840, 1500
    pl = Image.new("RGBA", (W, H), BG + (255,))
    d = ImageDraw.Draw(pl)
    ft, fs, fn, fx = (ImageFont.truetype(FONT_T, 34), ImageFont.truetype(FONT_T, 24),
                      ImageFont.truetype(FONT_T, 18), ImageFont.truetype(FONT_N, 18))
    grey = (170, 170, 190)
    d.text((40, 22), "Long Lock (ex-Quick Lock, clé FastOpen) · 2 variantes · 512, 128 et 64 px · à valider par Clément",
           font=ft, fill=(235, 235, 245))
    d.text((40, 70), "Carte : « Long Lock » · « Shop lock lasts 2× longer ».   Page Roblox : « Your shop lock lasts twice as long. »",
           font=fx, fill=(175, 175, 195))

    def centered(text, cx, y, font, fill):
        d.text((cx - d.textlength(text, font=font) / 2, y), text, font=font, fill=fill)

    # 1. les variantes : 512, puis 128 et 64 à droite
    y0 = 112
    for i, (key, title, im) in enumerate(icons):
        x = 40 + i * 900
        d.text((x, y0), title, font=fs, fill=(255, 214, 90))
        pl.alpha_composite(im, (x, y0 + 40))
        col = x + 512 + 40 + 64                                   # axe de la colonne des petites tailles
        pl.alpha_composite(small(im, 128), (col - 64, y0 + 40 + 90))
        centered("128 px", col, y0 + 40 + 90 + 136, fx, grey)
        pl.alpha_composite(small(im, 64), (col - 32, y0 + 40 + 320))
        centered("64 px", col, y0 + 40 + 320 + 72, fx, grey)
        d.text((x, y0 + 40 + 520), "UI_Icon_GP_LongLock_%s.png" % key, font=fn, fill=(220, 220, 232))
    # 2. dans la famille : 128 et 64 px, sur le fond sombre de la boutique, puis sur la carte bleue de FastOpen
    y1 = y0 + 40 + 520 + 50
    d.text((40, y1), "Dans la famille : fond sombre de la boutique, puis carte 2FA8F0 (128 px et 64 px)",
           font=fs, fill=(255, 214, 90))
    row = [("Long Lock " + k, im) for (k, _t, im) in icons] + [(t, Image.open(p).convert("RGBA")) for (_k, t, p) in refs]
    for j, bgcol in enumerate((BG, CARD)):
        yy = y1 + 50 + j * 230
        if bgcol != BG:
            d.rounded_rectangle([30, yy - 16, W - 30, yy + 196], radius=14, fill=CARD + (255,))
        for i, (t, im) in enumerate(row):
            x = 50 + i * 356
            pl.alpha_composite(small(im, 128), (x, yy))
            pl.alpha_composite(small(im, 64), (x + 150, yy + 32))
            d.text((x, yy + 140), t, font=fn, fill=(230, 230, 240) if bgcol == BG else (8, 22, 58))
    # 3. les 64 px, pixels agrandis 3 fois (contrôle de lisibilité)
    y2 = y1 + 50 + 2 * 230 + 20
    d.text((40, y2), "64 px, pixels agrandis 3 fois (ce que voit un téléphone)", font=fs, fill=(255, 214, 90))
    for i, (t, im) in enumerate(row[:4]):
        x = 50 + i * 440
        pl.alpha_composite(small(im, 64).resize((192, 192), Image.NEAREST), (x, y2 + 44))
        d.text((x + 204, y2 + 44 + 84), t, font=fn, fill=(220, 220, 232))
    os.makedirs(os.path.dirname(PLANCHE), exist_ok=True)
    pl.convert("RGB").save(PLANCHE, optimize=True)
    return pl.size


def main():
    out = []
    for key, fn, title in (("A", variant_a, "Variante A · cadenas + sablier + ×2"),
                           ("B", variant_b, "Variante B · cadenas-cadran + ×2")):
        bo.RMAX.clear()
        im, (cx, cy, r) = fn()
        assert im.size == (512, 512) and im.mode == "RGBA"
        a = np.array(im.getchannel("A")) > 60
        yy, xx = np.nonzero(a)
        rr = float(np.hypot(xx + 0.5 - 256, yy + 0.5 - 256).max())
        path = os.path.join(OUT, "UI_Icon_GP_LongLock_%s.png" % key)
        im.save(path, optimize=True)
        sym = max(bo.RMAX) if bo.RMAX else 0.0
        print("écrit %s | ×2 au centre (%.0f, %.0f), rayon %.1f | symboles %.0f px | icône %.1f px %s"
              % (os.path.basename(path), cx, cy, r, sym, rr, "OK" if rr <= 248.0 else "SORT DU CERCLE"))
        out.append((key, title, im))
    print("planche", build_planche(out), PLANCHE)


if __name__ == "__main__":
    main()
