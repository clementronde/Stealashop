# f2r_fit_boxes.py : élargit les boîtes de texte que le contrôle f2r_check_textes.py trouve trop étroites (texte plus large que sa boîte :
# Roblox le rétrécirait). La boîte grandit de 2 px de marge autour du texte mesuré, autour de son centre pour un texte centré.
# Usage : python -I -X utf8 f2r_fit_boxes.py cible.json vue1.json [vue2.json ...]   (les vues sont des copies de la cible avec d'autres sections visibles)
import sys, os, re, json
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import f2r_check_textes as C

PAT = re.compile(r"^(\S+) « (.*?) » : texte large de ([\d.]+) dans une boîte de ([\d.]+)")

def fixes(views):
    out = {}
    for v in views:
        for line in C.check(v)["own"]:
            m = PAT.match(line)
            if not m or "F2R_Shadow_" in m.group(1): continue
            out[(m.group(1), m.group(2))] = (float(m.group(3)), float(m.group(4)))
    return out

def apply(target, fx):
    d = json.load(open(target, encoding="utf-8"))
    n = [0]
    def walk(x, path):
        p = path + [x["name"]]
        t = x.get("text")
        if t:
            for (suf, chars), (tw, bw) in fx.items():
                segs = suf.split("/")[-2:]
                if p[-len(segs):] == segs and abs(x["w"] - bw) < 0.2:
                    new = round(tw + 2.0, 1); dw = new - x["w"]
                    ha = t.get("ha", "LEFT")
                    x["x"] = round(x["x"] - (dw / 2 if ha == "CENTER" else dw if ha == "RIGHT" else 0), 3)
                    x["w"] = new; n[0] += 1
        for c in x.get("children") or []: walk(c, p)
    walk(d["tree"], [])
    json.dump(d, open(target, "w", encoding="utf-8"), ensure_ascii=False)
    return n[0]

if __name__ == "__main__":
    fx = fixes(sys.argv[2:])
    print(len(fx), "boîtes trop étroites ;", apply(sys.argv[1], fx), "élargies")
