# Image du sondage « Pick your pirate treasure » (MKT-001, plan K-36), 1080 × 1080, sans Studio.
# Grille 2 × 2 des 4 trésors Rares de la zone 2 (Config/Items, L-648, L-665), à partir des aperçus Blender
# de nos modèles (StealAShop-Art/Items/Z2_Pirates/Final/<Nom>/apercu_<Nom>.png, fond gris uni détouré ici),
# car les icônes ICON_Z2_* des objets pirates n'existent pas encore.
# Fond plat, halo bleu Rare (#2F9BFF), grand numéro et nom en capitales (Luckiest Guy) ; aucun autre texte.
# Lancer : py -I tools/clement/reseaux/sondage_tresors_z2.py [dossier_sortie]
import glob
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ART = r"C:\Users\Charment\Documents\StealAShop-Art"
SRC = os.path.join(ART, "Items", "Z2_Pirates", "Final")
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ART, "Reseaux", "2026-12-10_sondage_tresors_z2")
ITEMS = [("CoffreAuTresor", "TREASURE CHEST"), ("BateauPirate", "PIRATE GALLEON"),
         ("CoeurMaudit", "CURSED HEART"), ("Kraken", "KRAKEN")]
SIZE, CELL, GAP = 1080, 540, 10
BG = (16, 18, 38)          # fond plat bleu nuit
CARD = (28, 32, 64)        # case, un ton plus clair
RARE = (47, 155, 255)      # Rare #2F9BFF (Config/Rarities)
INK = (27, 27, 36)         # contour des textes (#1B1B24, comme les miniatures)


def font(name, size):
    hits = glob.glob(os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "Versions", "*", "content", "fonts", name))
    return ImageFont.truetype(hits[0], size)


def cutout(path):
    """Détoure le fond gris uni de l'aperçu (couleur du coin) et recadre sur l'objet."""
    im = Image.open(path).convert("RGB")
    bg = Image.new("RGB", im.size, im.getpixel((2, 2)))
    diff = ImageChops.difference(im, bg).convert("L")
    alpha = diff.point(lambda v: 0 if v < 10 else (255 if v > 34 else int((v - 10) * 255 / 24)))
    alpha = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    rgba = im.convert("RGBA")
    rgba.putalpha(alpha)
    return rgba.crop(alpha.point(lambda v: 255 if v > 40 else 0).getbbox())


def outlined(d, xy, text, f, fill, stroke, anchor):
    d.text(xy, text, font=f, fill=fill, stroke_width=stroke, stroke_fill=INK, anchor=anchor)


def main():
    os.makedirs(OUT, exist_ok=True)
    img = Image.new("RGB", (SIZE, SIZE), BG)
    num_f, name_f = font("LuckiestGuy-Regular.ttf", 120), font("LuckiestGuy-Regular.ttf", 58)
    for i, (key, name) in enumerate(ITEMS):
        cx, cy = (i % 2) * CELL, (i // 2) * CELL
        # case et halo Rare
        card = Image.new("RGB", (CELL - 2 * GAP, CELL - 2 * GAP), CARD)
        glow = Image.new("L", card.size, 0)
        gd = ImageDraw.Draw(glow)
        r = 175
        mx, my = card.size[0] // 2, card.size[1] // 2 - 20
        gd.ellipse((mx - r, my - r, mx + r, my + r), fill=200)
        glow = glow.filter(ImageFilter.GaussianBlur(60))
        card = Image.composite(Image.new("RGB", card.size, RARE), card, glow)
        img.paste(card, (cx + GAP, cy + GAP))
        # objet : tient dans 380 × 330, centré un peu au-dessus du nom
        obj = cutout(os.path.join(SRC, key, f"apercu_{key}.png"))
        k = min(380 / obj.width, 330 / obj.height)
        obj = obj.resize((int(obj.width * k), int(obj.height * k)), Image.LANCZOS)
        ox, oy = cx + (CELL - obj.width) // 2, cy + 60 + (330 - obj.height) // 2
        img.paste(obj, (ox, oy), obj)
        d = ImageDraw.Draw(img)
        outlined(d, (cx + 34, cy + 22), str(i + 1), num_f, (255, 255, 255), 10, "la")
        outlined(d, (cx + CELL // 2, cy + CELL - 40), name, name_f, (255, 255, 255), 7, "ms")
    d = ImageDraw.Draw(img)
    path = os.path.join(OUT, "sondage_tresors_z2_1080.png")
    img.save(path)
    img.resize((320, 320), Image.LANCZOS).save(os.path.join(OUT, "sondage_tresors_z2_controle_320.png"))
    print("ok", path)


if __name__ == "__main__":
    main()
