# f2r_rep.py : planche « Figma | rendu convertisseur | écarts » d'un écran de la repasse (14/12).
# Usage : PYTHONPATH=. python -X utf8 f2r_rep.py --out planche.png --row TITRE FIGMA.png JSON W H X0 Y0 X1 Y1 ZOOM LEGENDE [--row ...]
import argparse, subprocess, sys, os, tempfile
from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
IMG_DIR = os.path.join(HERE, "data", "images")

def render(json_path, W, H, box, zoom, out):
    cmd = [sys.executable, "-I", "-X", "utf8", os.path.join(HERE, "f2r_render.py"), json_path, "--image-dir", IMG_DIR, "--out", out,
           "--calib", os.path.join(HERE, "calib.json"), "--classes", os.path.join(HERE, "classes.json"),
           "--screen", str(W), str(H), "--crop", *map(str, box), "--zoom", str(zoom)]
    subprocess.run(cmd, check=True, capture_output=True)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--row", nargs=11, action="append", required=True)
    a = ap.parse_args()
    F = ImageFont.truetype(r"C:\Windows\Fonts\arialbd.ttf", 18)
    f = ImageFont.truetype(r"C:\Windows\Fonts\arial.ttf", 15)
    G = 14
    rows = []
    tmp = tempfile.mkdtemp()
    for n, (title, figma, js, W, H, x0, y0, x1, y1, zoom, cap) in enumerate(a.row):
        W, H, x0, y0, x1, y1, zoom = map(int, (W, H, x0, y0, x1, y1, zoom))
        r_png = os.path.join(tmp, "r%d.png" % n)
        render(js, W, H, (x0, y0, x1, y1), zoom, r_png)
        fig = Image.open(figma).convert("RGB").crop((x0, y0, x1, y1))
        fig = fig.resize((fig.width * zoom, fig.height * zoom), Image.LANCZOS)
        ren = Image.open(r_png).convert("RGB")
        if ren.size != fig.size:
            ren = ren.resize(fig.size)
        diff = ImageChops.difference(fig, ren).convert("L").point(lambda v: 255 if v > 48 else 0)
        pct = 100.0 * sum(1 for v in diff.getdata() if v) / (diff.width * diff.height)
        dimg = Image.merge("RGB", (diff, Image.new("L", diff.size, 0), Image.new("L", diff.size, 0)))
        rows.append((title, [fig, ren, dimg], "%s\nPixels différents (seuil 48/255) : %.1f %%" % (cap, pct)))
    W = max(sum(i.width for i in ims) + G * 4 for _, ims, _ in rows)
    H = G + sum(max(i.height for i in ims) + 34 + 22 * (c.count("\n") + 1) + G for _, ims, c in rows)
    img = Image.new("RGB", (W, H), (24, 24, 28))
    d = ImageDraw.Draw(img)
    y = G
    for t, ims, cap in rows:
        x = G
        for lab, im in zip(("Figma", "Rendu convertisseur", "Écarts"), ims):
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

main()
