"""Garde (14/12) : une régénération ne doit pas poser des cadres en Position (0,0) à la place de leur vraie place (régression Rewards, delta d'une
extraction appliqué sur la racine de l'extraction). Compare, pour chaque script f2r_ui*.luau, le nombre de « Position=UDim2.new(0,0,0,0) »
avec celui de la version du dernier commit ; alerte si +15 % et +5 au moins. Usage : python -I -X utf8 f2r_garde_positions.py"""
import glob, os, re, subprocess
CL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAT = "Position=UDim2.new(0,0,0,0)"
bad = 0
for p in sorted(glob.glob(os.path.join(CL, "f2r_ui*.luau"))):
    if p.endswith("_pret.luau"):
        continue
    name = os.path.basename(p)
    new = open(p, encoding="utf-8").read().count(PAT)
    r = subprocess.run(["git", "show", "HEAD:tools/clement/" + name], capture_output=True, text=True, encoding="utf-8", cwd=CL)
    if r.returncode:
        continue
    old = r.stdout.count(PAT)
    if new >= old + 5 and new > old * 1.15:
        bad += 1; print("ALERTE positions (0,0) : %s : %d -> %d" % (name, old, new))
print("garde positions : %d alerte(s)" % bad)
