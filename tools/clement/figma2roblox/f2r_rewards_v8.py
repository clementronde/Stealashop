"""Rewards (15/12) : sur Day1, Day3 et Day6, « x min cash » et « +x min speed » ne se chevauchent plus.
Lit data/rewards844_v25.json (inchangé), écrit data/rewards844_v26.json : les deux lignes ont 15 px de maquette chacune (13 px réels au 844 x 390),
l'une sous l'autre (la 2e grandit sur 2 lignes par la règle Studio, centrée vers y 79), sous l'icône (ramenée à 32 px). Aucun nom changé."""
import json, os
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
d = json.load(open(os.path.join(H, "rewards844_v25.json"), encoding="utf-8"))
def find(n, name):
    if n["name"] == name: return n
    for c in n.get("children", []) or []:
        r = find(c, name)
        if r: return r
for nm in ("Day1", "Day3", "Day6"):
    p = find(d["tree"], nm)
    for k in p["children"]:
        if k["name"] == "Icon":
            cx = k["x"] + k["w"] / 2
            k["w"] = k["h"] = 32.0; k["x"] = cx - 16.0; k["y"] = 17.5
        elif k["name"] in ("RewardName", "RewardSpeed"):
            k["y"], k["h"] = (50.0, 15.0) if k["name"] == "RewardName" else (72.0, 15.0)   # « +x min speed » peut passer sur 2 lignes
            k["max_ts"] = 15.0      # PC : le texte ne dépasse pas ce corps (il touchait les bords de la carte)
            k["x"], k["w"] = 4.0, 77.0      # marge de 4 de chaque côté : en PC le texte se cale sur la largeur de la boîte et touchait les bords
            for c in k.get("children", []) or []:
                c["x"], c["w"] = 0.0, 77.0
                c["y"] = 0.0; c["h"] = k["h"]
        elif k["name"] == "SpeedIcon":
            k["y"] = 26.0
# Day2, Day4, Day5 : « Zone 3 box » ne touche plus son icône (icône 40, nom 4 px plus bas) ; tous les « Day n » à 3 px du bord haut de leur carte
for nm in ("Day2", "Day4", "Day5"):
    p = find(d["tree"], nm)
    for k in p["children"]:
        if k["name"] == "Icon":
            cx = k["x"] + k["w"] / 2
            k["w"] = k["h"] = 40.0; k["x"] = cx - 20.0; k["y"] = 20.0
        elif k["name"] == "RewardName":
            k["y"] += 4.0
for nm in ("Day1", "Day2", "Day3", "Day4", "Day5", "Day6"):
    p = find(d["tree"], nm)
    for k in p["children"]:
        if k["name"] == "DayLabel":
            k["y"] = 3.0
json.dump(d, open(os.path.join(H, "rewards844_v26.json"), "w", encoding="utf-8"), ensure_ascii=False)
print("rewards844_v26.json écrit")
