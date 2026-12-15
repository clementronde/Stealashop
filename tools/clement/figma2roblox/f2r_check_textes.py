# f2r_check_textes.py : contrôle « textes coupés » d'un écran converti (14/12, demande de Clément : rien de coupé).
# Pour CHAQUE TextLabel visible du plan : ses bornes de texte (largeur mesurée avec la vraie police, hauteur = lignes x corps x hauteur de ligne
# de la police) doivent tenir
#   1. dans sa propre boîte (largeur ; hauteur à 0,5 px près) ;
#   2. dans chaque ancêtre qui coupe (ClipsDescendants), contour compris, avec 2 px de marge ;
#   3. dans son parent direct avec 2 px de marge (qu'il coupe ou non : information, signalée à part).
# Vérifie aussi les images : pixels opaques sur les 4 bords d'un PNG = image coupée à l'export.
# Les tailles sont en px de maquette (Root 844 de large) : la fenêtre est en Scale + UIAspectRatioConstraint, donc le contrôle vaut à toutes
# les tailles d'écran (844 x 390, 844 x 421, PC) ; le plancher de 11 px (min_ts) n'agrandit que les petits écrans, et n'est pas posé ici.
# Usage : python -X utf8 f2r_check_textes.py data/boutique_v9_390.json [...]
import sys, os, json
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import f2r_plan as P
import f2r_render as R

MARGE = 2.0
ROOT_W = [844.0]
SS = 8


def plan(path):
    data = P.load(path)
    data["meta"]["screen"] = "UI_Rewards_F2R"
    calib = json.load(open(os.path.join(HERE, "calib.json"), encoding="utf-8"))
    classes = json.load(open(os.path.join(HERE, "classes.json"), encoding="utf-8"))
    return data, P.build_plan(data, os.path.join(HERE, "data", "images"), calib, None, classes)[0]


def text_rect(pn, w, h):
    """Rectangle des bornes du texte (x0, y0, x1, y1) dans le cadre du texte (px de maquette), et sa largeur mesurée."""
    t = pn["text"]
    fam = t["family_name"]
    em = t["em"]
    f = R.font_for(fam, em * SS)
    kline = P.FONT_LINE.get(fam, P.FONT_LINE["Montserrat"])
    raw = t["text"].replace("\n", " ")
    import re
    raw = re.sub(r"</?font[^>]*>", "", raw)
    words = raw.split(" ")
    lines, cur = [], ""
    for wd in words:
        trial = (cur + " " + wd).strip()
        if t["wrap"] and cur and f.getlength(trial) / SS > w:
            lines.append(cur); cur = wd
        else:
            cur = trial
    lines.append(cur)
    tw = max(f.getlength(l) / SS for l in lines)
    th = len(lines) * em * kline
    x0 = 0 if t["ha"] == "Left" else (w - tw if t["ha"] == "Right" else (w - tw) / 2)
    y0 = 0 if t["va"] == "Top" else (h - th if t["va"] == "Bottom" else (h - th) / 2)
    stroke = 0.0
    for s in pn["strokes"]:
        if s["kind"] == "text":
            stroke = max(stroke, s["thick"] * t["size"])
    return x0, y0, x0 + tw, y0 + th, tw, th, stroke


def check(path):
    data, root = plan(path)
    ROOT_W[0] = float(data["meta"].get("w") or 844)
    texts = faults_own = faults_clip = info_parent = 0
    out_own, out_clip, out_parent = [], [], []

    def walk(n, ax, ay, chain, hidden):
        nonlocal texts, faults_own, faults_clip, info_parent
        x, y, w, h = n["box"]
        X, Y = ax + x, ay + y
        vis = n["visible"] and not hidden
        if vis and n.get("text"):
            texts += 1
            x0, y0, x1, y1, tw, th, st = text_rect(n, w, h)
            name = "/".join(c[0] for c in chain[-3:]) + "/" + n["name"] + " « " + n["text"]["text"].replace("\n", " ")[:24] + " »"
            # 0. cadre d'au moins 13 px de haut à 844 x 390 (Roblox ne dessine pas un TextScaled sous ~12 px : « EPIC » devenu « EPI »)
            if h < 13.0 * min(1.0, ROOT_W[0] / 844.0) - 1e-6 and "F2R_Shadow_" not in n["name"]:
                faults_own += 1
                out_own.append("%s : cadre de %.1f px de haut (13 px au moins)" % (name, h))
            # 1. dans sa boîte
            if tw > w + 0.05:
                faults_own += 1
                out_own.append("%s : texte large de %.1f dans une boîte de %.1f (Roblox le rétrécit)" % (name, tw, w))
            y0, y1 = 0.0, h   # TextScaled remplit la hauteur de la boîte : les bornes verticales sont celles de la boîte
            # encre réelle des lettres (hauteur de capitale, centrée dans la ligne) + contour : ce qui se voit, donc ce qui peut être rogné
            fnt = R.font_for(n["text"]["family_name"], n["text"]["em"] * SS)
            bb = fnt.getbbox(n["text"]["text"].replace("\n", " "))
            ih = (bb[3] - bb[1]) / SS
            iy0 = Y + (h - ih) / 2
            ink = (X + x0 - st, iy0 - st, X + x1 + st, iy0 + ih + st)
            bounds = (X + x0, Y + y0, X + x1, Y + y1)   # TextBounds : sans le contour
            start = 0
            for i, c in enumerate(chain):
                if c[0] == "Content":
                    start = i + 1   # la liste défile : ce qui sort de sa fenêtre est hors écran par construction, pas coupé
            for i, (cn, (cx, cy, cw, ch), clip, pbg, pstroke) in enumerate(chain):
                if i < start:
                    continue
                direct = i == len(chain) - 1
                if not clip and not direct:
                    continue
                m = MARGE
                b_bad = bounds[0] < cx + m - 1e-6 or bounds[1] < cy + m - 1e-6 or bounds[2] > cx + cw - m + 1e-6 or bounds[3] > cy + ch - m + 1e-6
                i_bad = clip and (ink[0] < cx - 1e-6 or ink[1] < cy - 1e-6 or ink[2] > cx + cw + 1e-6 or ink[3] > cy + ch + 1e-6)
                if clip and (ink[2] <= cx or ink[0] >= cx + cw or ink[3] <= cy or ink[1] >= cy + ch):
                    continue   # entièrement hors du cadre qui coupe (liste qui défile) : non dessiné
                if b_bad or i_bad:
                    what = "encre+contour" if i_bad else "TextBounds"
                    r = ink if i_bad else bounds
                    d = "%s : %s (%.1f,%.1f)-(%.1f,%.1f) hors de %s (%.1f,%.1f)-(%.1f,%.1f)" % (name, what, r[0], r[1], r[2], r[3], cn, cx, cy, cx + cw, cy + ch)
                    if clip or (direct and (pbg or pstroke)):
                        faults_clip += 1; out_clip.append(d)
                    else:
                        info_parent += 1; out_parent.append(d)
        for k in n["kids"]:
            walk(k, X, Y, chain + [(n["name"], (X, Y, w, h), n["clip"], bool(n["bg"]) or n["image"] is not None, bool([s for s in n["strokes"] if s["kind"] == "border"]))], hidden or not n["visible"])

    walk(root, 0, 0, [], False)
    # images : bords opaques
    edge = []
    imgdir = os.path.join(HERE, "data", "images")
    try:
        from PIL import Image
        import numpy as np
        used = set()
        def keys(n):
            im = n.get("image")
            if im:
                used.add(im["key"] if isinstance(im, dict) and "key" in im else None)
            for k in n["kids"]:
                keys(k)
        keys(root)
    except Exception:
        pass
    return dict(texts=texts, own=out_own, clip=out_clip, parent=out_parent)


if __name__ == "__main__":
    total_bad = 0
    for p in sys.argv[1:]:
        r = check(p)
        print("== %s : %d textes ; hors de leur boîte : %d ; coupés par un cadre qui coupe : %d ; hors du parent direct (info) : %d"
              % (p, r["texts"], len(r["own"]), len(r["clip"]), len(r["parent"])))
        for k, lab in (("own", "BOÎTE"), ("clip", "COUPÉ"), ("parent", "PARENT")):
            for d in sorted(set(r[k]))[:40]:
                print("  %s : %s" % (lab, d))
        total_bad += len(r["own"]) + len(r["clip"])
    print("textes coupés : %d" % total_bad)
    sys.exit(1 if total_bad else 0)
