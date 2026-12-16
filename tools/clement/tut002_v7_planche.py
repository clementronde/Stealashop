# Planche du déroulé TUT-002 v7 (une légende par image). Usage : python tut002_v7_planche.py
from PIL import Image, ImageDraw, ImageFont
import os
ART = r"C:\Users\Charment\Documents\StealAShop-Art"
OUT = ART + r"\Captures\2026-12-16_TUT002_v7"
FB = ART + r"\Video\Trailer\_outils\Montserrat-Black.ttf"
FR = r"C:\Users\Charment\AppData\Local\Microsoft\Windows\Fonts\Montserrat-Black.ttf"
CAP = [
 ("01_step01_MiniMart", "1 · GO TO THE MINI MART", "voit : la vitrine éclairée, ligne jaune + flèche rouge · fait : marcher · valide : à portée de la vitre"),
 ("02_step02_BreakWindow", "2 · BREAK THE WINDOW", "voit : main dans le rectangle · fait : taper la vitre · valide : vitre cassée (coups jusqu'à la casse)"),
 ("V_validation_check", "validation (toutes les étapes)", "coche blanche 0,6 s + tic court, puis la consigne suivante, jamais les deux ensemble"),
 ("03a_step03_OpenBox_walk", "3 · OPEN THE BOX (je marche)", "voit : le colis, flèche · fait : aller au colis · valide : invite « Open » montrée"),
 ("03b_step03_OpenBox_hold", "3 · OPEN THE BOX (je tiens)", "voit : anneau + main · fait : maintenir · valide : colis ouvert (rien d'écrit pendant l'ouverture)"),
 ("04_step04_TakeItem", "4 · TAKE THE ITEM", "voit : l'objet sorti, anneau · fait : le prendre · valide : objet sur la tête"),
 ("05a_step05_RunToShop_chase", "5 · RUN TO YOUR SHOP!", "pas de voile (poursuite) · ligne au sol vers sa boutique · valide : objet rangé à la ligne SAFE"),
 ("05b_step05_RunToShop_near", "5 · RUN TO YOUR SHOP! (suite)", "même texte, voile + boutique éclairée · valide : dans sa boutique (plus de « ITEM SECURED »)"),
 ("06_step06_PlaceFloor", "6 · PLACE IT ON THE FLOOR", "objet déjà en main (plus de sac) · fait : taper le sol · valide : objet posé"),
 ("07_step07_Wait", "7 · WAIT 3 SECONDS", "le chiffre est dans la consigne, plus de barre ni de « 3s » · valide : antivol fini"),
 ("08_step08_TakeItem", "8 · TAKE YOUR ITEM", "voit : l'objet déverrouillé + main · fait : « Take » · valide : objet en main"),
 ("09_step09_Display", "9 · DISPLAY YOUR ITEM", "voit : le présentoir libre, flèche · fait : « Display » · récompense : particules de pose (validées)"),
 ("10_step10_Pad", "10 · STEP ON THE GREEN PAD", "voit : la plaque · fait : marcher dessus · valide : premier encaissement"),
 ("10b_step10_reward_cash", "10 · récompense", "petit « +$X » sur la plaque (X = le vrai gain), 1 s, tic de caisse ; ne vole pas vers le compteur"),
 ("11a_step11_Treadmill_go", "11 · RUN ON THE TREADMILL", "voit : le tapis · fait : monter dessus · valide : sur le tapis"),
 ("11b_step11_Treadmill_run", "11 · RUN ON THE TREADMILL (suite)", "même texte, barre des secondes (barre validée) · valide : 5 s cumulées"),
 ("12_step12_Get110", "12 · GET $110", "« $X / $110 » + barre · fait : marcher sur la plaque quand elle brille · valide : argent ≥ prix"),
 ("13_step13_ToolShop", "13 · GO TO THE TOOL SHOP", "cible hors écran : flèche de bord seule · près : main sur l'invite « Shop » · valide : boutique ouverte"),
 ("14_step14_Buy", "14 · BUY THE PLUNGER", "carte éclairée + flèche rouge vers $110 · valide : ventouse achetée"),
 ("15_step15_StealAnother", "15 · STEAL ANOTHER ITEM", "ensuite mêmes textes que 2, 3, 4, 5 (second vol boosté), puis la fin"),
 ("16_step16_Complete", "16 · TUTORIAL COMPLETE!", "message de Clément + cadeau (Config : Capybara orange, 20 min), puis tout se rend"),
]
cols, tw = 4, 560
th = int(tw*390/844)
cw, ch = tw + 14, th + 66
rows = -(-len(CAP)//cols)
W, H = cols*cw + 14, rows*ch + 118
im = Image.new("RGB", (W, H), (9, 12, 30))
d = ImageDraw.Draw(im)
d.text((14, 10), "TUT-002 v7 · tuto pour un enfant de 8 ans : 16 étapes, une action, 2 à 5 mots, rien d'autre à l'écran", font=ImageFont.truetype(FB, 24), fill=(255,255,255))
d.text((14, 46), "Socle validé gardé : voile #05091A à 78 %, un rectangle blanc éclairé, ligne de chevrons jaunes au sol, flèche rouge PNG. HUD entièrement caché, plus de sous-lignes.", font=ImageFont.truetype(FR, 14), fill=(190,200,225))
d.text((14, 68), "Fonds : captures DEV de la v5.1 (voile, rectangle, flèches, main = images validées). Titres 34 px (27 px en v5.1) pour la lecture. 844 × 390.", font=ImageFont.truetype(FR, 14), fill=(190,200,225))
fb, fs = ImageFont.truetype(FB, 15), ImageFont.truetype(FR, 11)
for i, (k, t, c) in enumerate(CAP):
    x, y = 14 + (i % cols)*cw, 100 + (i//cols)*ch
    im.paste(Image.open(f"{OUT}\\{k}.png").convert("RGB").resize((tw, th), Image.LANCZOS), (x, y))
    d.text((x, y+th+5), t, font=fb, fill=(255, 220, 28))
    # légende sur deux lignes
    words, line, lines = c.split(" "), "", []
    for w in words:
        if d.textlength(line + " " + w, font=fs) > tw: lines.append(line); line = w
        else: line = (line + " " + w).strip()
    lines.append(line)
    for j, l in enumerate(lines[:2]): d.text((x, y+th+26+j*15), l, font=fs, fill=(215, 222, 240))
im.convert("RGB").save(OUT + r"\planche_tuto_v7.jpg", quality=90)
print(im.size)
