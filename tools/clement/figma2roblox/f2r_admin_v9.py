"""Admin (15/12) : les 8 boutons de type (ITEM, BOX, TRAIL, POTION, PASS, CASH, SPEED, MEGA) prennent la largeur de leur texte (>= 3 px de marge de chaque côté
au corps de 12,7 px réels), les écarts se partagent le reste de la rangée. Lit data/rep_admin_all.json, ecrit data/rep_admin_all_v9.json."""
import json, os, sys
import f2r_render as R
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
d = json.load(open(os.path.join(H, "rep_admin_all.json"), encoding="utf-8"))
def find(n, name):
    if n["name"] == name: return n
    for c in n.get("children", []) or []:
        r = find(c, name)
        if r: return r
row = find(d["tree"], "KindRow")
fnt = R.font_for("Montserrat", 100)
S = 0.722                       # échelle réelle de la fenêtre admin à 844 x 390
need, kids = [], row["children"]
for c in kids:
    lab = [k for k in c["children"] if k["name"] == "Label"][0]
    t = lab["text"]["chars"]
    need.append(fnt.getlength(t) * 11.0 / 100.0 / S + 15.0)       # texte à 12,7 px (corps dessiné 11 px) + 3 px réels de chaque côté
gap = 4.0
ROW_W = 584.0                  # 6 de marge à droite : MEGA ne touche plus le bord du panneau
total = sum(need)
extra = ROW_W - total - gap * (len(kids) - 1)
if extra < 0:
    print("rangée trop courte :", extra); sys.exit(1)
x = 0.0
for c, nw in zip(kids, need):
    w = nw + extra / len(kids)
    c["x"], c["w"] = round(x, 2), round(w, 2)
    def rs(n):
        if abs(n["w"] - 66.8) < 0.2 and n["name"] != "Label":
            n["w"] = round(w, 2)
        for g in n.get("children", []) or []: rs(g)
    for k in c["children"]:
        rs(k)
        if k["name"] == "Label":
            k["x"], k["w"] = 7.0, round(w - 14.0, 2)
    x += w + gap
# onglets du rail (TELEPORT, ANNOUNCE...) : icône et texte reculés pour garder >= 3 px réels (5 de maquette) entre le texte et le bord droit
tabs = find(d["tree"], "Tabs")
for t in tabs["children"]:
    ic = [k for k in t.get("children", []) if k["name"] == "TabIcon"]
    lab = [k for k in t.get("children", []) if k["name"] == "Label"]
    if not ic or not lab:
        continue
    glyph = fnt.getlength(lab[0]["text"]["chars"]) * 11.0 / 100.0 / S
    need_w = glyph * 1.03 + 1.0 / S
    right_margin = 8.0
    over = lab[0]["x"] + need_w + right_margin - t["w"]
    if over > 0:
        sh = min(over, ic[0]["x"] - 3.0)
        ic[0]["x"] -= sh; lab[0]["x"] -= sh
        over -= sh
        if over > 0:      # encore trop juste : icône ramenée à 24, texte collé à 3 après elle
            cy = ic[0]["y"] + ic[0]["h"] / 2
            ic[0]["w"] = ic[0]["h"] = 24.0; ic[0]["x"] = 3.0; ic[0]["y"] = cy - 12.0
            lab[0]["x"] = max(27.0 + 3.0, t["w"] - right_margin - need_w)
        print("onglet", t["name"], "label x", round(lab[0]["x"], 1))
# onglet sélectionné (GiveTab, face « enfoncée » 5,1 plus bas) : l'écart avec l'onglet du dessus était 5,1 de trop ; la face prend toute la hauteur
for t in tabs["children"]:
    pr = [k for k in t.get("children", []) if k["name"] == "Pressed" and not k.get("hidden")]
    if not pr:
        continue
    for g in pr[0].get("children", []) or []:
        if abs(g["y"] - 5.1) < 0.3:
            g["y"] = 0.0; g["h"] = 46.0
    for k in t["children"]:
        if k["name"] == "Label": k["y"] = 12.2
        if k["name"] == "TabIcon": k["y"] = 5.4
    print("onglet sélectionné", t["name"], "aligné")
# croix : 12 de maquette vers la gauche, elle ne touche plus le bord de la fenêtre
cb = find(d["tree"], "CloseButton")
cb["x"] -= 12.0
json.dump(d, open(os.path.join(H, "rep_admin_all_v9.json"), "w", encoding="utf-8"), ensure_ascii=False)
print("rep_admin_all_v9.json écrit", [round(c["w"], 1) for c in kids])
