#!/usr/bin/env python
"""f2r_board.py : planche « export Figma | rendu du JSON | écart » aux deux tailles.
  python -I f2r_board.py --out planche.png --row 844 fig844.png r844.png d844.png "légende" --row 667 ..."""
import argparse
from PIL import Image, ImageDraw, ImageFont

ap = argparse.ArgumentParser()
ap.add_argument("--out", required=True)
ap.add_argument("--row", nargs=5, action="append", metavar=("TITRE", "FIGMA", "RENDU", "ECART", "LEGENDE"))
a = ap.parse_args()
F = ImageFont.truetype(r"C:\Windows\Fonts\arialbd.ttf", 18)
f = ImageFont.truetype(r"C:\Windows\Fonts\arial.ttf", 15)
G = 16
rows = []
for t, p1, p2, p3, cap in a.row:
    rows.append((t, [Image.open(p).convert("RGB") for p in (p1, p2, p3)], cap))
W = max(sum(i.width for i in ims) + G * 4 for _, ims, _ in rows)
H = G + sum(max(i.height for i in ims) + 34 + 22 * (c.count("\n") + 1) + G for _, ims, c in rows)
img = Image.new("RGB", (W, H), (24, 24, 28))
d = ImageDraw.Draw(img)
y = G
for t, ims, cap in rows:
    x = G
    for lab, im in zip(("Export Figma", "Rendu du JSON (plan Roblox)", "Écart (rouge = pixels, vert = zone de texte)"), ims):
        d.text((x, y), "%s : %s" % (t, lab), font=F, fill=(255, 255, 255))
        img.paste(im, (x, y + 28))
        x += im.width + G
    y += 28 + max(i.height for i in ims) + 6
    for line in cap.split("\n"):
        d.text((G, y), line, font=f, fill=(210, 210, 210))
        y += 22
    y += G
img.save(a.out)
print(a.out, img.size)
