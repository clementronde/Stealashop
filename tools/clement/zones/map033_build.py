# MAP-033 : fabrique map033_z1/z2/z3/z4/z5/z6.luau a partir de map033_engine.luau (en-tete de configuration par zone).
# Usage : python map033_build.py   (relancer apres toute modification du moteur ; ne pas editer les scripts generes a la main)
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
ZONES = {
    1: dict(TARGET=150, GAPMIN=3.5, LANES=3, FIXED_ENTRY=["Entree_Londres"], FIXED_EXIT=["Amorce_Port"], SOFT=[], SPLIT=["Immeuble_", "Maison_"], CONT_TALL=14,
            nom="Marche"),
    2: dict(TARGET=300, GAPMIN=10, LANES=3, FIXED_ENTRY=[], FIXED_EXIT=[], SOFT=[], SPLIT=[], nom="Pirate (A LANCER APRES LE NOUVEAU NAVIRE COQUE 290)"),
    3: dict(TARGET=300, GAPMIN=10, LANES=3, FIXED_ENTRY=["Transition"], FIXED_EXIT=[], SOFT=[], SPLIT=[], nom="Noel"),
    4: dict(TARGET=330, GAPMIN=10, LANES=1, FIXED_ENTRY=[], FIXED_EXIT=[], SOFT=["Falaises", "Horizon_Fond", "Volcan"], SPLIT=[], nom="Prehistoire"),
    5: dict(TARGET=360, GAPMIN=10, LANES=1, FIXED_ENTRY=["Transition"], FIXED_EXIT=[], SOFT=["Skyline", "Ciel"], SPLIT=[], nom="Espace"),
    6: dict(TARGET=390, GAPMIN=10, LANES=1, FIXED_ENTRY=["Transition"], FIXED_EXIT=["Fond"], SOFT=["Skyline"], SPLIT=[], nom="Grece"),
}
def lua_list(l): return "{ " + ", ".join('"%s"' % x for x in l) + " }"
eng = open(os.path.join(HERE, "map033_engine.luau"), encoding="utf-8").read()
for n, c in ZONES.items():
    cfg = ("-- ZONE %d (%s) : cible %d studs. Genere par map033_build.py : ne pas modifier ici.\n" % (n, c["nom"], c["TARGET"]) +
           "local CFG = { ZONE = %d, TARGET = %d, GAPMIN = %s, LANES = %d, CONT_TALL = %s, FIXED_ENTRY = %s, FIXED_EXIT = %s, SOFT = %s, SPLIT = %s }" %
           (n, c["TARGET"], c["GAPMIN"], c["LANES"], c.get("CONT_TALL", 40), lua_list(c["FIXED_ENTRY"]), lua_list(c["FIXED_EXIT"]), lua_list(c["SOFT"]), lua_list(c["SPLIT"])))
    s = eng.replace("--@@CONFIG@@", cfg)
    out = os.path.join(HERE, "map033_z%d.luau" % n)
    open(out, "w", encoding="utf-8", newline="\n").write(s)
    print(out, len(s))
