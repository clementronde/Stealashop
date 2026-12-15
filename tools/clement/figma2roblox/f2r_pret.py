"""Fabrique f2r_<écran>_pret.luau pour chaque écran de SCRIPTS : le script avec tous les IDs de Decal publiés.

Lit, dans l'ordre : data/f2r_images_ids.csv (publier_f2r_images.ps1) puis, s'il existe,
StealAShop-Art/Icons/Manquantes_2026-12-14/ids.csv (publier_images_manquantes_2026-12-14.ps1, un autre agent).
Colonnes lues : ItemId, AssetId. Une ligne s'applique à la clé d'image K (table DECALS du script) si :
  - ItemId vaut le nom publié par publier_f2r_images.ps1 pour K (UI_F2R_...), ou
  - ItemId vaut K, ou contient K (hash de 8 caractères du calque Figma), ou
  - ItemId figure dans le champ "csv_names" de K dans images_daily.json (à accorder avec LISTE.md de l'autre agent).
Usage : python -I -X utf8 f2r_pret.py        (depuis ce dossier)
"""
import csv, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
CLEMENT = os.path.dirname(HERE)
CSVS = [os.path.join(HERE, "data", "f2r_images_ids.csv"),
        os.path.join(HERE, "data", "f2r_ids_existants.csv"),   # images déjà dans le DEV : le script de publication réécrit f2r_images_ids.csv, pas celui-ci
        r"C:\Users\Charment\Documents\StealAShop-Art\Icons\Manquantes_2026-12-14\ids.csv"]

SCRIPTS = ["f2r_ui015_rewards", "f2r_ui_boutique", "f2r_ui_boutique_v9", "f2r_ui_boutique_v9_code", "f2r_ui_events", "f2r_ui_odds_667", "f2r_ui_ameliorations", "f2r_ui_unlocked", "f2r_ui_odds", "f2r_ui_alerte", "f2r_ui_feedback", "f2r_ui_admin", "f2r_ui_index"]

LEFT = {}   # clé d'image sans ID -> écrans qui l'utilisent (rempli par one())

def main():
    for name in SCRIPTS:
        one(name)
    # liste des images sans ID de tous les écrans : lue par publier_f2r_images.ps1 (une commande publie tout)
    keys = sorted(k for k in LEFT if os.path.exists(os.path.join(HERE, "data", "images", k + ".png")))
    absent = sorted(k for k in LEFT if k not in keys)
    with open(os.path.join(HERE, "data", "images_sans_id.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(keys) + ("\n" if keys else ""))
    print("images sans ID (data/images_sans_id.txt) : %d ; PNG absent de data/images : %s" % (len(keys), absent or "aucun"))
    for k in keys:
        print("  %s : %s" % (k, ", ".join(sorted(LEFT[k]))))

def one(name):
    ps = open(os.path.join(CLEMENT, "publier_f2r_images.ps1"), encoding="utf-8-sig").read()
    names = dict(re.findall(r'"(UI_F2R_\w+)"\s*=\s*"(\w+)"', ps.split("$CLES")[1]))  # nom publié -> clé
    imgs = json.load(open(os.path.join(HERE, "images_daily.json"), encoding="utf-8"))
    ids = {}
    for path in CSVS:
        if not os.path.exists(path):
            print("absent (ignoré) :", path)
            continue
        for r in csv.DictReader(open(path, encoding="utf-8-sig")):
            if r.get("AssetId"):
                ids[r["ItemId"]] = r["AssetId"]
    text = open(os.path.join(CLEMENT, name + ".luau"), encoding="utf-8").read()
    posed, left = [], []
    for m in re.finditer(r'\["(\w+)"\] = "",', text.split("local DECALS")[1].split("}")[0]):
        key = m.group(1)
        found = None
        for item, asset in ids.items():
            if names.get(item) == key or item == key or key in item or item in (imgs.get(key, {}).get("csv_names") or []):
                found = asset
                break
        if found:
            text = text.replace('["%s"] = "",' % key, '["%s"] = "%s",' % (key, found), 1)
            posed.append(key)
        else:
            left.append(key)
    # garde (14/12) : un ID de Decal publié posé tel quel dans IMG ne charge pas dans un ImageLabel (icône billet d'Améliorations) : seule la Texture
    # (lue par LoadAsset depuis DECALS) sert d'Image. Les ID de ids.csv / f2r_images_ids.csv sont des Decals.
    decal_ids = set()
    for path in CSVS[:1] + CSVS[2:]:
        if os.path.exists(path):
            decal_ids |= {r["AssetId"] for r in csv.DictReader(open(path, encoding="utf-8-sig")) if r.get("AssetId")}
    decal_ids |= {v["decal"] for v in imgs.values() if v.get("decal")} | {"122984746669099"}  # + Decal UI_Icon_Reward_Cash (Texture : 105184095154255)
    bad = [m.group(1) for m in re.finditer(r'\["(\w+)"\] = "rbxassetid://(\d+)"', text.split("local IMG")[1].split("local DECALS")[0]) if m.group(2) in decal_ids]
    if bad:
        print("ERREUR : ID de Decal posé dans IMG (devrait être dans DECALS) :", bad, "dans", name)
        sys.exit(1)
    for k in left:
        LEFT.setdefault(k, set()).add(name.replace("f2r_ui_", "").replace("f2r_ui015_", ""))
    out = os.path.join(CLEMENT, name + "_pret.luau")
    open(out, "w", encoding="utf-8", newline="\n").write(text)
    print("écrit", out, "| IDs posés :", posed, "| sans ID (à publier) :", left)

main()
