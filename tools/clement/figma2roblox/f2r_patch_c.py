# f2r_patch_c.py : motif C de Clément (14/12) appliqué aux JSON d'extraction d'AVANT la retouche de Figma.
# Dans Figma, les rectangles à croisillons (image 214bdeef, fusion OVERLAY) ont eu leur opacité et leur échelle de tuile divisées par 2
# (donnée partagée f2r_tool/patC = 1). Une extraction faite après est déjà au bon format ; une extraction plus ancienne passe ici une seule fois
# (meta.patC = true empêche de recommencer).
import json, sys, glob
H = "214bdeef"
def patch(path):
    o = json.load(open(path, encoding="utf-8"))
    if not isinstance(o, dict) or "tree" not in o or o.get("meta", {}).get("patC"):
        return 0
    n = 0
    def w(x):
        nonlocal n
        for f in x.get("fills") or []:
            if f.get("t") == "image" and f.get("hash", "").startswith(H):
                f["a"] = round(f.get("a", 1) * 0.5, 4)
                if f.get("sf"):
                    f["sf"] = round(f["sf"] * 0.5, 5)
                n += 1
        for c in x.get("children", []) or []:
            w(c)
    w(o["tree"])
    o["meta"]["patC"] = True
    json.dump(o, open(path, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    return n
if __name__ == "__main__":
    for p in (sys.argv[1:] or glob.glob("data/*.json")):
        k = patch(p)
        if k:
            print(p, k)
