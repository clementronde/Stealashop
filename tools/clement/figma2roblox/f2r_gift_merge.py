"""Insère la page Free Gift v19 (data/gift_page_v19.json, Figma 1014:5352, 483 x 252) dans data/rewards844_v24.json,
mise à l'échelle K (uniforme) pour la fenêtre Récompenses de 540 x 278. Aucun dessin changé : seulement taille et position."""
import json, copy
K = 1.1
a = json.load(open("data/rewards844_v24.json", encoding="utf-8"))
g = json.load(open("data/gift_page_v19.json", encoding="utf-8"))

def sc(n, root=False):
    for k in ("x", "y", "w", "h"):
        n[k] = round(n[k] * K, 3)
    if isinstance(n.get("radius"), (int, float)):
        n["radius"] = round(n["radius"] * K, 3)
    st = n.get("stroke")
    if st and "w" in st:
        st["w"] = round(st["w"] * K, 3)
    for fx in n.get("fx", []) or []:
        for k in ("ox", "oy", "blur", "spread"):
            if k in fx:
                fx[k] = round(fx[k] * K, 3)
    t = n.get("text")
    if t:
        for s in t.get("segs", []):
            s["size"] = round(s["size"] * K, 3)
            if "ls" in s:
                s["ls"] = round(s["ls"] * K, 3)
    for f in n.get("fills", []) or []:
        if f.get("t") == "image" and "sf" in f:
            f["sf"] = round(f["sf"] * K, 4)
    for c in n.get("children", []):
        sc(c)

def find(n, nm):
    if n["name"] == nm:
        return n
    for c in n.get("children", []):
        r = find(c, nm)
        if r:
            return r

tree = copy.deepcopy(g["tree"])
# « Montrer au joueur exactement quoi faire » : le dessin du bouton Roblox (vecteurs) est exporté de Figma en PNG (jamais redessiné)
HOWTO = {"1014:5365": "howtolik", "1014:5441": "howtofav"}
def img_howto(n):
    if n["id"] in HOWTO:
        key = HOWTO[n["id"]]
        n["children"] = []
        n["fills"] = [{"a": 1, "t": "image", "hash": key + "0" * 32, "scale": "FIT"}]
        g["images"][key + "0" * 32] = {"first": n["name"], "count": 1, "id": n["id"], "name": n["name"], "w": n["w"], "h": n["h"]}
    for c in n.get("children", []):
        img_howto(c)
img_howto(tree)
sc(tree)
win = find(a["tree"], "Window")
i = [k for k, c in enumerate(win["children"]) if c["name"] == "GiftPage"][0]
old = win["children"][i]
dx = (old["w"] - tree["w"]) / 2
for c in tree.get("children", []):
    c["x"] = round(c["x"] + dx, 3)
tree["x"], tree["y"], tree["w"], tree["h"] = old["x"], old["y"], old["w"], old["h"]
tree["hidden"] = True
win["children"][i] = tree
a["images"].update({h: v for h, v in g["images"].items() if h not in a["images"]})
a["meta"]["name"] = "v25 Rewards 844 (Daily v22 + Temps de jeu v23 + Free Gift v19 x1,1 + CLAIM recette boutique)"
a["meta"]["rootId"] = "1094:4549 + 1103:4732 + 1014:5352"
a["meta"]["bytes"] = len(json.dumps(a))
json.dump(a, open("data/rewards844_v25.json", "w", encoding="utf-8"), ensure_ascii=False)
print("ok", a["meta"]["bytes"], "GiftPage enfants:", [c["name"] for c in tree["children"]])
