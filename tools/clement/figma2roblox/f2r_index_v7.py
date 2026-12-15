"""Index v7 (15/12) : cartes à 3 colonnes (icônes plus grandes, raretés lisibles), icônes des objets et de la zone = les Decals déjà publiés du DEV
(Assets/Icons : ICON_Z2_*, UI_Index_Zone2), plus aucun PNG à publier pour l'Index.
Usage : python -I -X utf8 f2r_index_v7.py   (relit data/idx_ready_avant_v7.json, écrit data/idx_ready.json et ajoute les ID dans images_daily.json)"""
import json, os, copy
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "data", "idx_ready_avant_v7.json")
DST = os.path.join(HERE, "data", "idx_ready.json")
DAILY = os.path.join(HERE, "images_daily.json")

# Texture (image qui charge) de chaque Decal du DEV, lue dans Studio le 15/12 (ReplicatedStorage/Assets/Icons)
ICONS = {
    "ChapeauDePirate": "131025286987194", "Boussole": "123921045350587", "CarteAuTresor": "87813166969130", "TonneauDeRhum": "98681061457555",
    "LongueVue": "129587475854154", "SabreDeCorsaire": "130192420926425", "BateauEnBouteille": "85099185807942", "PerroquetPirate": "82928871236913",
    "CoeurMaudit": "124536870558881", "Kraken": "109439224981393", "BateauPirate": "126825560930900"}
ZONE_ICON = ("65a29eb3", "126825560930900", "ICON_Z2_BateauPirate")   # le bateau (UI_Index_Zone2 est Big Ben : mauvais Decal pour PIRATE PORT)
# carte -> objet (les 8 premiers = l'exemple de IDX-001 ; 9 à 12 : verrouillés, silhouette)
ORDER = {"Template": "ChapeauDePirate", 1: "ChapeauDePirate", 2: "Boussole", 3: "CarteAuTresor", 4: "TonneauDeRhum", 5: "LongueVue", 6: "SabreDeCorsaire",
         7: "BateauEnBouteille", 8: "PerroquetPirate", 9: "CoeurMaudit", 10: "Kraken", 11: "BateauPirate", 12: "ChapeauDePirate"}
CW, CH, GAP, COLS = 94.0, 80.0, 5.0, 3   # 3 x 94 + 2 x 5 = 292 sur 304 : la place de la barre de défilement (5 px) + 2 px d'écart
d = json.load(open(SRC, encoding="utf-8"))

def find(n, name):
    if n["name"] == name:
        return n
    for c in n.get("children", []) or []:
        r = find(c, name)
        if r:
            return r

def hashkey(item):
    return ("icz2" + item.lower()[:2] + item.lower()[-2:] + "0" * 40)[:40]   # 8 premiers caractères = clé d'image

cards = find(d["tree"], "Cards")
images = d["images"]
daily = json.load(open(DAILY, encoding="utf-8"))
row = col = 0
for c in cards["children"]:
    nm = c["name"]
    n = 0 if nm == "Template" else int(nm.split("_")[1])
    item = ORDER[nm if nm == "Template" else n]
    if nm != "Template":
        col = (n - 1) % COLS; row = (n - 1) // COLS
        c["x"], c["y"] = col * (CW + GAP), row * (CH + GAP)
    else:
        c["x"], c["y"] = 0, 0
    c["w"], c["h"] = CW, CH
    for k in c["children"]:
        nmk = k["name"]
        if nmk in ("Shine", "InnerTop", "InnerSides"):
            k["x"], k["y"], k["w"], k["h"] = 0, 0, CW, CH
        elif nmk in ("Icon", "Silhouette"):
            k["w"], k["h"] = 46.0, 46.0; k["x"], k["y"] = (CW - 46.0) / 2, 22.0
            for f in k.get("fills") or []:
                if f.get("t") == "image":
                    f["hash"] = hashkey(item)
        elif nmk == "ItemName":
            for sg in (k.get("text") or {}).get("segs", []): sg["size"] = 12.0     # noms d'objets plus grands (seules les raretés rétrécissent)
            k["x"], k["y"], k["w"], k["h"] = 5.0, 1.0, CW - 10.0, 36.0     # TextScaled sur 2 lignes possibles, corps 12 à 18 (grandit avec la fenêtre)
            k["ts_range"] = [12, 18, 31]
        elif nmk == "Rarity":
            k["x"], k["y"], k["w"], k["h"] = 1.0, 64.5, CW - 2.0, 15.0
            k["ts_range"] = [11, 15, 15]     # un peu plus petite que les noms
        elif nmk == "Alert":
            k["x"], k["y"] = CW - 18.0, 2.0
# images : les nouvelles clés (ID du DEV, rien à publier)
for item, iid in ICONS.items():
    h = hashkey(item)
    images[h] = {"first": "Icon", "count": 1, "id": "icz2" + item, "name": "ICON_Z2_" + item, "w": 48, "h": 48}
    daily[h[:8]] = {"id": iid, "name": "ICON_Z2_" + item, "source": "Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_" + item + " (DEV, lu le 15/12)"}
daily[ZONE_ICON[0]] = {"id": ZONE_ICON[1], "name": ZONE_ICON[2], "source": "Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_BateauPirate (DEV, lu le 15/12)"}
# grille que le code remplit : Roblox compte ses Scale sur le CANVAS (mesuré dans Studio, 15/12), donc hauteur de cellule et marge = part du canvas de 4 rangées
rows_n = (len(cards["children"]) - 1 + COLS - 1) // COLS
canvas_h = rows_n * CH + (rows_n - 1) * GAP + 2.0
cards["grid"] = {"cw": round(CW / 304.0, 5), "ch": round(CH / canvas_h, 5), "px": round(GAP / 304.0, 5), "py": round(GAP / canvas_h, 5), "cols": COLS}
# panneau du prix de zone : « $4.7K » et LOCKED ne se touchent plus (>= 3 px réels)
zp = find(d["tree"], "ZonePanel")
for k in zp["children"]:
    if k["name"] == "ZonePrizeLabel": k["y"] = 3.5
    elif k["name"] == "ZonePrizeName": k["y"] = 19.5
    elif k["name"] == "ClaimButton": k["y"] = 44.5
# 15/12 (v2536) : petits défauts de la fenêtre
# onglets WORLD / LIMITED : 70 de large, texte à 6 de maquette (>= 6 px réels) des bords
def _rw(n, old, new):
    if abs(n["w"] - old) < 0.2: n["w"] = new
    for c in n.get("children", []) or []: _rw(c, old, new)
tabs_ = find(d["tree"], "Tabs")
_rw(tabs_, 64.0, 70.0)
for t_ in tabs_["children"]:
    for k_ in t_["children"]:
        if k_["name"] == "Label": k_["x"], k_["w"] = 6.0, 58.0
        if k_["name"] == "Alert": k_["x"] = 58.0
# barre « UNLOCKED » : décalée vers l'intérieur de 4 (gauche) et 3 (bas), le livre et le vert ne touchent plus le bord de la fenêtre
for nm_ in ("UnlockedBar", "ClaimAllButton"):
    b_ = find(d["tree"], nm_)
    _rw(b_, 411.0, 403.0)
    b_["x"] = 14.0; b_["y"] = 211.0
# panneau de détail : interlignes plus aérés, « EARNS » et « $11/s » écartés
ip = find(d["tree"], "ItemPanel")
for k_ in ip["children"]:
    if k_["name"] == "ItemName": k_["y"] = 70.0
    elif k_["name"] == "RarityChance": k_["y"] = 89.5
    elif k_["name"] == "EarnsLabel": k_["x"] = 28.0
    elif k_["name"] == "EarnsValue": k_["x"] = 88.0
    elif k_["name"] in ("EarnsLabel", "EarnsValue"): pass
    if k_["name"] in ("EarnsLabel", "EarnsValue"): k_["y"] = 108.0
    if k_["name"] == "ClaimedLabel": k_["y"] = 126.0
# hauteur du fil de défilement : fraction visible
st = find(d["tree"], "ScrollThumb")
if st:
    rows = (len(cards["children"]) - 1 + COLS - 1) // COLS
    total = rows * CH + (rows - 1) * GAP
    st["h"] = round(194.0 * min(1.0, 168.0 / total), 1)
json.dump(d, open(DST, "w", encoding="utf-8"), ensure_ascii=False)
json.dump(daily, open(DAILY, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("Index v7 :", len(cards["children"]) - 1, "cartes à", COLS, "colonnes,", len(ICONS), "icônes du DEV, zone", ZONE_ICON[2])
