"""VFX-005 : recopie les ID des textures publiées (fx_ids.csv de publier_fx.ps1) dans la table DECALS de
tools/clement/fx_unbox_vfx005_assets.luau. Rejouable ; n'écrit rien s'il manque le CSV.

    python tools/clement/fx_unbox_vfx005_ids.py
"""
import csv
import re
import sys
from pathlib import Path

CSV = Path(r"C:\Users\Charment\Documents\StealAShop-Art\FX\Ouverture_VFX005\Textures\fx_ids.csv")
LUAU = Path(__file__).with_name("fx_unbox_vfx005_assets.luau")

if not CSV.exists():
    sys.exit(f"{CSV} absent : lancer d'abord publier_fx.ps1 (voir l'en-tête du .luau)")

ids = {}
with CSV.open(encoding="utf-8-sig", newline="") as f:
    for ligne in csv.DictReader(f):
        nom, asset = ligne.get("ItemId", ""), (ligne.get("AssetId") or "").strip()
        if nom.startswith("FX_UnboxTex_") and asset.isdigit():
            ids[nom[len("FX_UnboxTex_"):]] = asset

texte = LUAU.read_text(encoding="utf-8")
vus, manquants = set(), []


def remplacer(m):
    cle = m.group(2)
    vus.add(cle)
    if cle in ids:
        return f"{m.group(1)}{ids[cle]}{m.group(3)}"
    manquants.append(cle)
    return m.group(0)


nouveau = re.sub(r"^(\t(\w+) = )\d+(, -- FX_UnboxTex_\w+)$", remplacer, texte, flags=re.M)
if len(vus) != 17:
    sys.exit(f"table DECALS inattendue ({len(vus)} lignes au lieu de 17) : rien n'est écrit")
LUAU.write_text(nouveau, encoding="utf-8", newline="\n")
print(f"{len(vus) - len(manquants)} ID recopiés sur 17" + (f" ; manquent : {', '.join(sorted(manquants))}" if manquants else ""))
