# TUT-002 v7 (16/12) : images du déroulé, 844 x 390. Part des 28 images v5.1 (Captures/2026-12-13_TUT002_v5), efface le HUD
# et les sous-lignes (inpainting), repose la consigne courte, et ajoute les récompenses. Aucune forme redessinée :
# voile, rectangle, flèches, main viennent des images v5.1 validées. Usage : python tut002_v7_frames.py
import cv2, numpy as np, os
from PIL import Image, ImageDraw, ImageFont
ART = r"C:\Users\Charment\Documents\StealAShop-Art"
SRC = ART + r"\Captures\2026-12-13_TUT002_v5"
OUT = ART + r"\Captures\2026-12-16_TUT002_v7"
FONT = ART + r"\Video\Trailer\_outils\Montserrat-Black.ttf"
S = 2  # travail en double résolution
W, H = 844, 390
TITLE_PX = 34  # 27 en v5.1 : plus gros pour un enfant
NAVY = (5, 9, 26)

def rects(img, boxes):
    m = np.zeros(img.shape[:2], np.uint8)
    for x0, y0, x1, y1 in boxes:
        m[int(y0*S):int(y1*S), int(x0*S):int(x1*S)] = 255
    return m

HUD = [(4, 56, 72, 240), (4, 266, 196, 384), (772, 162, 840, 232), (604, 340, 770, 386)]
TITLE = (120, 28, 724, 64)
SUB = (250, 68, 600, 94)

def erase(img, boxes):
    m = rects(img, boxes)
    m = cv2.dilate(m, np.ones((5, 5), np.uint8))
    out = cv2.inpaint(img, m, 6, cv2.INPAINT_TELEA)
    blur = cv2.GaussianBlur(out, (0, 0), 7)
    a = cv2.GaussianBlur(m, (0, 0), 3)[..., None] / 255.0
    return (out * (1 - a * 0.6) + blur * a * 0.6).astype(np.uint8)

def text(img_pil, s, cy, px, fill=(255, 255, 255), cx=W/2, stroke_ratio=0.09):
    f = ImageFont.truetype(FONT, int(px*S))
    d = ImageDraw.Draw(img_pil)
    sw = max(2, int(round(px*S*stroke_ratio*1.6)))
    d.text((cx*S, cy*S), s, font=f, fill=fill, anchor="mm", stroke_width=sw, stroke_fill=NAVY)
    return d.textlength(s, font=f) / S

# (fichier v5, consigne, sous-ligne à effacer, zones supplémentaires à effacer, clé)
FR = [
 ("01_GoToStore", "GO TO THE MINI MART", True, [], "01_step01_MiniMart"),
 ("04_Smash", "BREAK THE WINDOW", True, [], "02_step02_BreakWindow"),
 ("07_GoToBox", "OPEN THE BOX", False, [], "03a_step03_OpenBox_walk"),
 ("08_OpenBox", "OPEN THE BOX", True, [], "03b_step03_OpenBox_hold"),
 ("10_TakeItem", "TAKE THE ITEM", True, [], "04_step04_TakeItem"),
 ("11_RunToSafety", "RUN TO YOUR SHOP!", False, [], "05a_step05_RunToShop_chase"),
 ("13_GoToShop", "RUN TO YOUR SHOP!", False, [], "05b_step05_RunToShop_near"),
 ("17_PlaceFloor", "PLACE IT ON THE FLOOR", True, [], "06_step06_PlaceFloor"),
 ("18_Unlocking", "WAIT 3 SECONDS", False, [(300, 66, 560, 112)], "07_step07_Wait"),
 ("19_TakeUnlocked", "TAKE YOUR ITEM", True, [], "08_step08_TakeItem"),
 ("20_DisplayItem", "DISPLAY YOUR ITEM", False, [], "09_step09_Display"),
 ("21_StepOnPad", "STEP ON THE GREEN PAD", True, [], "10_step10_Pad"),
 ("22_StepOnTreadmill", "RUN ON THE TREADMILL", True, [], "11a_step11_Treadmill_go"),
 ("23_StayOnTreadmill", "RUN ON THE TREADMILL", False, [], "11b_step11_Treadmill_run"),
 ("24_CollectMore", "GET $110", False, [], "12_step12_Get110"),
 ("25_GoToToolShop_horschamp", "GO TO THE TOOL SHOP", False, [], "13_step13_ToolShop"),
 ("27_BuyTool", "BUY THE PLUNGER", False, [], "14_step14_Buy"),
 ("29_StealAnother", "STEAL ANOTHER ITEM", False, [], "15_step15_StealAnother"),
]

def base(name):
    img = cv2.imread(f"{SRC}\\x2\\{name}.png")
    assert img is not None, name
    return img

# le rectangle éclairé du tapis (x 101-240, y 83-300) chevauche le bloc des stats du HUD : on l'épargne
HUD_TREADMILL = [(4, 56, 72, 240), (4, 304, 98, 384), (98, 355, 196, 384), (4, 270, 76, 304), (772, 162, 840, 232), (604, 340, 770, 386)]

def build(name, title, sub, extra, key, post=None):
    img = base(name)
    boxes = (HUD_TREADMILL if 'Treadmill' in name else HUD) + [TITLE] + ([SUB] if sub else []) + extra
    img = erase(img, boxes)
    p = Image.fromarray(cv2.cvtColor(img, cv2.COLOR_BGR2RGB))
    text(p, title, 45, TITLE_PX)
    if post: post(p)
    p = p.resize((W, H), Image.LANCZOS)
    p.save(f"{OUT}\\{key}.png")
    return p

def post_buy(p):  # flèche rouge (PNG validé) vers le bouton d'achat, à droite de la carte, pointe vers la gauche
    ar = Image.open(f"{SRC}\\UI_Tuto_ArrowRed.png").convert("RGBA").rotate(90).resize((44*S, 44*S), Image.LANCZOS)
    p.paste(ar, (int(566*S), int(332*S - 22*S)), ar)

def check(d, cx, cy, size, color=(255, 255, 255)):  # coche blanche seule, sans rond (règle du 13/12)
    pts = [(cx - size*0.5, cy), (cx - size*0.12, cy + size*0.42), (cx + size*0.55, cy - size*0.42)]
    pts = [(x*S, y*S) for x, y in pts]
    d.line(pts, fill=NAVY, width=int(size*0.34*S), joint="curve")
    d.line(pts, fill=color, width=int(size*0.2*S), joint="curve")

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    done = {}
    for fr in FR:
        done[fr[4]] = build(*fr, post=post_buy if fr[0] == "27_BuyTool" else None)
    # V : validation d'une étape (toutes les étapes) = la consigne qui vient d'être faite + coche blanche, 0,6 s
    def post_v(p):
        w = text(p, "BREAK THE WINDOW", 45, TITLE_PX)
        d = ImageDraw.Draw(p)
        check(d, W/2 + w/2 + 34, 45, 22)
    build("04_Smash", "BREAK THE WINDOW", True, [], "V_validation_check", post=post_v)
    # 10b : récompense de la plaque, petit « +$X » posé sur la plaque (pas de nombre qui vole vers le compteur)
    def post_pop(p):
        text(p, "+$X", 112, 46, fill=(141, 255, 42), cx=W/2 + 8)
    build("21_StepOnPad", "STEP ON THE GREEN PAD", True, [], "10b_step10_reward_cash", post=post_pop)
    # 16 : fin. Fond = la rue (14), voile, message de Clément et cadeau
    img = erase(base("14_GoToShop_horschamp"), HUD + [TITLE, (775, 85, 844, 165)])
    img = (img * 0.45 + np.array(NAVY[::-1]) * 0.55).astype(np.uint8)
    p = Image.fromarray(cv2.cvtColor(img, cv2.COLOR_BGR2RGB))
    text(p, "TUTORIAL COMPLETE!", 168, 44)
    text(p, "GIFT: ORANGE CAPYBARA", 222, 20, stroke_ratio=0.1)
    text(p, "UNLOCKS IN 20 MIN", 250, 20, fill=(255, 220, 28), stroke_ratio=0.1)
    p = p.resize((W, H), Image.LANCZOS); p.save(f"{OUT}\\16_step16_Complete.png")
    print("ok", len(os.listdir(OUT)))
