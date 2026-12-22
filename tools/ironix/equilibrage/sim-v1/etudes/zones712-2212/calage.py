"""Étude du 22/12 : cale zone par zone la Speed demandée et les prix (tapis, trail, arme) des zones 7 à 12.
Pour chaque zone : prix = part des gains médians de l'étape (PARTS), puis dichotomie sur la Speed pour que le 1er braquage
médian tombe à la cible (CIBLES, en heures de jeu). Écrit un fichier de valeurs, à recopier arrondi dans valeurs.luau.
  python calage.py <fichier de sortie> [graines]
PARTS, REPRISE : voir plus bas."""
import math, os, subprocess, sys

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.abspath(sys.argv[1])
GRAINES = sys.argv[2] if len(sys.argv) > 2 else "41"
CIBLES = {7: 23.2, 8: 27.2, 9: 31.5, 10: 36.2, 11: 41.5, 12: 47.0}
PARTS = tuple(float(x) for x in os.environ.get("PARTS", "0.10,0.15,0.25").split(","))
TRAIL = {7: 40, 8: 64, 9: 100, 10: 160, 11: 250, 12: 400}
ARME = {7: ("MagmaHammer", 200e3), 8: ("Z8Weapon", 800e3), 9: ("Z9Weapon", 3.2e6), 10: ("Z10Weapon", 12.8e6), 11: ("Z11Weapon", 51.2e6), 12: ("Z12Weapon", 204.8e6)}
PLANCHER = {7: (4.0e15, 6.6e15, 90e15)}  # au moins 1,6 × le niveau 25, 1,5 × Void ; Magma Hammer : prix de Cantin (01/12)


def arrondi(x):
    e = math.floor(math.log10(x)) - 1
    return round(x / 10**e) * 10**e


def ecrit(v):
    def t(d, f):
        return "{ " + ", ".join(f"[{z}] = {f(z, d[z])}" for z in sorted(d)) + " }"
    with open(SORTIE, "w", encoding="utf-8", newline="\n") as f:
        f.write("local V = {}\nV.cale = {\n\tSpeed = " + t(v["S"], lambda z, x: f"{x:.3g}") + ",\n\tTapis = " + t(v["T"], lambda z, x: f"{x:.3g}")
                + ",\n\tTrail = " + t(v["R"], lambda z, x: f"{{ {TRAIL[z]}, {x:.3g} }}") + ",\n\tArme = "
                + t(v["A"], lambda z, x: f'{{ "{ARME[z][0]}", {ARME[z][1]:.4g}, {x:.3g} }}') + ",\n}\nreturn V\n")


TEXTE = SORTIE + ".luau"
subprocess.run([os.environ.get("BASH_EXE", r"C:\Program Files\Git\bin\bash.exe"), "lance.sh"], cwd=ICI, env=dict(os.environ, ASSEMBLE=TEXTE.replace("\\", "/"), MODE="calage", DERNIERE="99", GRAINES=GRAINES), check=True)
BASE = open(TEXTE, encoding="utf-8").read()
DEBUT = BASE.index('SOURCES["Outil/valeurs"] = [==========[')
FIN = BASE.index("]==========]", DEBUT)
LUAU = os.environ.get("LUAU", os.path.expanduser("~/.rokit/bin/luau.exe"))


def joue(v, z):
    ecrit(v)
    texte = BASE[:DEBUT] + 'SOURCES["Outil/valeurs"] = [==========[\n' + open(SORTIE, encoding="utf-8").read() + BASE[FIN:]
    open(TEXTE, "w", encoding="utf-8", newline="\n").write(texte.replace("Derniere = 99", f"Derniere = {z}"))
    r = subprocess.run([LUAU, TEXTE], capture_output=True, text=True, encoding="utf-8")
    for l in r.stdout.splitlines():
        if l.startswith("CALAGE"):
            return [float(x) for x in l.split()[2:]]
    raise SystemExit(r.stdout[-2000:] + r.stderr[-2000:])


v = {"S": {}, "T": {}, "R": {}, "A": {}}
s, prix = 150e12, (10e15, 15e15, 90e15)
# REPRISE="Speed,tapis,trail,arme;…" : zones déjà calées, depuis la 7.
fixes = [tuple(float(x) for x in l.split(",")) for l in os.environ.get("REPRISE", "").split(";") if l]
for i, f in enumerate(fixes):
    v["S"][7 + i], v["T"][7 + i], v["R"][7 + i], v["A"][7 + i] = f
    s, prix = f[0] * 10, tuple(x * 25 for x in f[1:])
for z in range(7 + len(fixes), 13):
    v["S"][z] = arrondi(s)
    v["T"][z], v["R"][z], v["A"][z] = (arrondi(x) for x in prix)
    for tour in range(3):
        lo, hi = s / 30, s * 30
        for _ in range(8):
            v["S"][z] = arrondi(math.sqrt(lo * hi))
            m = joue(v, z)
            if m[0] < 0 or m[0] / 3600 > CIBLES[z]:
                hi = v["S"][z]
            else:
                lo = v["S"][z]
            if abs(m[0] / 3600 - CIBLES[z]) < 0.08:
                break
        s = v["S"][z]
        if tour < 2:
            neuf = [arrondi(p * m[1]) for p in PARTS]
            if z in PLANCHER:
                neuf = [max(a, b) for a, b in zip(neuf, PLANCHER[z])]
                neuf[2] = PLANCHER[z][2]
            v["T"][z], v["R"][z], v["A"][z] = neuf
    print(z, f"Speed {v['S'][z]:.3g} tapis {v['T'][z]:.3g} trail {v['R'][z]:.3g} arme {v['A'][z]:.3g} | braquage {m[0]/3600:.2f} h, gains {m[1]:.3g}, etape {m[2]/3600:.2f} h, creux {m[3]/3600:.2f} h, revenu {m[4]:.3g}", flush=True)
    s = v["S"][z] * 10
    prix = (v["T"][z] * 25, v["R"][z] * 25, v["A"][z] * 25)
