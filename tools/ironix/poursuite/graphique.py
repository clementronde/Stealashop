# Essai de la poursuite (29/11) : graphiques SVG du modèle hors Studio (modele.sh l'appelle ; Python seul, sans matplotlib).
#   py -I graphique.py <modele-courses.csv> <dossier de sortie>
# Un SVG par zone : écart (studs) au fil des secondes, une courbe par course, fin de l'approche marquée (rond), capture
# (croix), arrivée en zone safe de la course au panneau (trait vertical), distance de croisière D (pointillés).
import csv
import sys
from collections import OrderedDict

SRC, OUT = sys.argv[1], sys.argv[2]

rows = []
with open(SRC, encoding="utf-8") as f:
    lines = [l for l in f if not l.startswith("#")]
for r in csv.DictReader(lines):
    rows.append(r)

zones = OrderedDict()
for r in rows:
    zones.setdefault(r["zone"], OrderedDict()).setdefault(r["course"], []).append(r)

LABELS = {"0.5x": "0,5 × panneau", "1x": "1 × panneau", "0.9x": "0,9 × panneau", "1.1x": "1,1 × panneau", "2x": "2 × panneau", "arret6": "Arrêt net à 6 s", "demitour6": "Demi-tour à 6 s", "Zone1SpeedRequired": "Speed 60 (Zone1SpeedRequired)"}
DASHED = {"arret6", "demitour6"}  # manœuvres au panneau : trait tireté
W, H = 860, 520
L, R, T, B = 64, 200, 96, 58
PW, PH = W - L - R, H - T - B


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def num(x, n=1):
    return f"{x:.{n}f}".replace(".", ",")


for zone, courses in zones.items():
    series = list(courses.items())
    note = ""
    if zone == "1":
        # Panneau à 0 : 0,5 × 0 = 1 × 0 = 2 × 0, les trois courses sont la même : une seule courbe.
        series = [(k, v) for k, v in series if k in ("1x", "arret6", "demitour6", "Zone1SpeedRequired")]
        note = "Panneau à 0 : les courses à 0,5 ×, 1 × et 2 × sont identiques (Speed 0), une seule courbe."
    tmax = max(float(r["t_s"]) for _, v in series for r in v)
    gmax = max(float(r["ecart_studs"]) for _, v in series for r in v)
    tmax = max(5, round(tmax + 0.5))
    step_y = 10 if gmax <= 120 else 20
    ymax = (int(gmax / step_y) + 1) * step_y

    def X(t):
        return L + PW * t / tmax

    def Y(g):
        return T + PH * (1 - g / ymax)

    out = []
    out.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="system-ui, -apple-system, Segoe UI, sans-serif">')
    out.append("""<style>
svg { --surface:#fcfcfb; --ink:#0b0b0b; --ink2:#52514e; --muted:#8a8984; --grid:#e6e5e1; --s1:#2a78d6; --s2:#eb6834; --s3:#1baf7a; --s4:#8b5cf6; --s5:#d1365f; --s6:#b8860b; --s7:#0e7490; }
@media (prefers-color-scheme: dark) { svg { --surface:#1a1a19; --ink:#f0efec; --ink2:#c3c2b7; --muted:#8f8e86; --grid:#33322f; --s1:#3987e5; --s2:#d95926; --s3:#199e70; --s4:#9f7aea; --s5:#e0567a; --s6:#d4a72c; --s7:#22a3c4; } }
.bg { fill: var(--surface); } .t1 { fill: var(--ink); font-size: 17px; font-weight: 600; } .t2 { fill: var(--ink2); font-size: 12.5px; }
.ax { fill: var(--ink2); font-size: 12px; } .grid { stroke: var(--grid); stroke-width: 1; } .base { stroke: var(--muted); stroke-width: 1; }
.lab { font-size: 12.5px; fill: var(--ink); } .lab2 { font-size: 11.5px; fill: var(--ink2); }
</style>""")
    out.append(f'<rect class="bg" x="0" y="0" width="{W}" height="{H}"/>')
    out.append(f'<text class="t1" x="{L}" y="28">Zone {zone} : écart vigile → porteur en ligne droite (loi V3, économie table 2)</text>')
    out.append(f'<text class="t2" x="{L}" y="48">Modèle hors Studio, Humanoid parfait, ping 0 ; écart au départ 30 studs, départ du vigile après 1 s. Rond : fin de l\'approche ; croix : capture.</text>')
    out.append(f'<text class="t2" x="{L}" y="65">Après la zone safe (trait vertical), la course continue tout droit dans le modèle, pour montrer la tendance.</text>')
    if note:
        out.append(f'<text class="t2" x="{L}" y="82">{esc(note)}</text>')
    # Grille et axes
    for g in range(0, ymax + 1, step_y):
        out.append(f'<line class="grid" x1="{L}" x2="{L + PW}" y1="{Y(g):.1f}" y2="{Y(g):.1f}"/>')
        out.append(f'<text class="ax" x="{L - 8}" y="{Y(g) + 4:.1f}" text-anchor="end">{g}</text>')
    for t in range(0, tmax + 1, 2 if tmax <= 24 else 4):
        out.append(f'<text class="ax" x="{X(t):.1f}" y="{T + PH + 18}" text-anchor="middle">{t}</text>')
    out.append(f'<line class="base" x1="{L}" x2="{L + PW}" y1="{Y(0):.1f}" y2="{Y(0):.1f}"/>')
    out.append(f'<text class="ax" x="{L + PW / 2:.1f}" y="{H - 14}" text-anchor="middle">secondes depuis la prise de l\'objet</text>')
    out.append(f'<text class="ax" x="16" y="{T + PH / 2:.1f}" text-anchor="middle" transform="rotate(-90 16 {T + PH / 2:.1f})">écart (studs)</text>')
    # Zone safe atteinte par la course au panneau
    ref = dict(series).get("1x")
    if ref:
        safe = next((float(r["t_s"]) for r in ref if r["zone_safe_atteinte"] == "1"), None)
        if safe is not None and safe <= tmax:
            out.append(f'<line x1="{X(safe):.1f}" x2="{X(safe):.1f}" y1="{T}" y2="{T + PH}" stroke="var(--muted)" stroke-width="1.5" stroke-dasharray="2 4"/>')
            out.append(f'<text class="lab2" x="{X(safe) + 5:.1f}" y="{T + 12}">zone safe atteinte au panneau ({num(safe)} s)</text>')
        D = float(ref[0]["D_studs"])
        out.append(f'<line x1="{L}" x2="{L + PW}" y1="{Y(D):.1f}" y2="{Y(D):.1f}" stroke="var(--muted)" stroke-width="1" stroke-dasharray="6 4"/>')
        out.append(f'<text class="lab2" x="{L + PW - 4}" y="{Y(D) - 5:.1f}" text-anchor="end">D au panneau ≈ {num(D)} studs</text>')
    # Courbes
    colors = ["var(--s1)", "var(--s2)", "var(--s3)", "var(--s4)", "var(--s5)", "var(--s6)", "var(--s7)", "var(--muted)"]
    ends = []
    for i, (name, pts) in enumerate(series):
        c = colors[i % len(colors)]
        dash = ' stroke-dasharray="7 4"' if name in DASHED else ""
        d = " ".join(("M" if j == 0 else "L") + f"{X(float(p['t_s'])):.1f},{Y(float(p['ecart_studs'])):.1f}" for j, p in enumerate(pts))
        out.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="2"{dash} stroke-linejoin="round" stroke-linecap="round"/>')
        a = next((p for p in pts if p["phase"] not in ("attente", "approche")), None)
        if a:
            ax, ay = X(float(a["t_s"])), Y(float(a["ecart_studs"]))
            out.append(f'<circle cx="{ax:.1f}" cy="{ay:.1f}" r="5" fill="{c}" stroke="var(--surface)" stroke-width="2"/>')
        last = pts[-1]
        lx, ly = X(float(last["t_s"])), Y(float(last["ecart_studs"]))
        if last["phase"] == "capture":
            out.append(f'<path d="M{lx - 5:.1f},{ly - 5:.1f} L{lx + 5:.1f},{ly + 5:.1f} M{lx - 5:.1f},{ly + 5:.1f} L{lx + 5:.1f},{ly - 5:.1f}" stroke="{c}" stroke-width="2.5"/>')
        walk = float(last["v_porteur"])
        txt = f'{LABELS.get(name, name)} : {num(walk)} studs/s' + (f', pris à {num(float(last["t_s"]))} s' if last["phase"] == "capture" else "")
        ends.append([ly, txt, c, lx])
    # Étiquettes directes, à droite, sans chevauchement
    ends.sort()
    for k in range(1, len(ends)):
        if ends[k][0] - ends[k - 1][0] < 36:
            ends[k][0] = ends[k - 1][0] + 36
    for ly, txt, c, lx in ends:
        parts = txt.split(" : ")
        out.append(f'<rect x="{L + PW + 12}" y="{ly - 9:.1f}" width="10" height="10" rx="2" fill="{c}"/>')
        out.append(f'<text class="lab" x="{L + PW + 28}" y="{ly:.1f}">{esc(parts[0])}</text>')
        if len(parts) > 1:
            out.append(f'<text class="lab2" x="{L + PW + 28}" y="{ly + 14:.1f}">{esc(parts[1])}</text>')
    out.append("</svg>")
    path = f"{OUT}/modele-zone{zone}.svg"
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("écrit :", path)
