"""Pastilles d'events (15/12) : la bulle de la pastille (nom, effet, temps) est agrandie x2 dans la maquette, car la pastille est réduite
(--corner-k 0,5) et les trois textes, à 12 px réels au moins, débordaient de la bulle. Le coin bas-droit de la bulle reste collé à la pastille.
Lit data/events844.json (inchangé), écrit data/events844_v2.json. Aucun nom changé."""
import json, os
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
d = json.load(open(os.path.join(H, "events844.json"), encoding="utf-8"))
F = 1.9
def find(n, name):
    if n["name"] == name: return n
    for c in n.get("children", []) or []:
        r = find(c, name)
        if r: return r
b = find(d["tree"], "Bubble")
right, bottom = b["x"] + b["w"], b["y"] + b["h"]
def sc(n, top=False):
    for k in ("x", "y", "w", "h"):
        n[k] = n[k] * F
    if n.get("radius"): n["radius"] *= F
    if n.get("stroke"): n["stroke"]["w"] *= F
    for sg in (n.get("text") or {}).get("segs", []):
        sg["size"] *= F
    for c in n.get("children", []) or []: sc(c)
for c in b["children"]: sc(c)
for k in ("w", "h"): b[k] *= F
if b.get("radius"): b["radius"] *= F
if b.get("stroke"): b["stroke"]["w"] *= F
b["x"] = right - b["w"]; b["y"] = bottom - b["h"]
json.dump(d, open(os.path.join(H, "events844_v2.json"), "w", encoding="utf-8"), ensure_ascii=False)
print("events844_v2.json écrit")
