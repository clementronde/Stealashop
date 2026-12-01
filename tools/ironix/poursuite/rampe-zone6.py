# Zone 6 (carte actuelle, DEV) : calibrage de la rampe pour que le panneau soit le minimum d'une fuite propre
# (Cantin, 01/12). Rapprochement total visé c(r) = AuPanneau + Pente × (1 − r), borné à 0 (r = Speed affichée ÷ panneau ;
# au-dessus du panneau, il diminue jusqu'à 0). Rien dans le jeu : rapport. Lancer : py -I -X utf8 tools/ironix/poursuite/rampe-zone6.py
import math, sys
HOLD, HOLDS, GAIN_R, SURPLUS = 24, 0.5, 1.5, 2.5
LAG, START_DELAY, REACH, RAMP_S, LAW_SLACK = 0.34, 1.0, 3.0, 1.0, 1.5
EFF = 0.8  # rapprochement réel ≈ 0,8 × visé (zone 3 : 6,0 pour 7,5 ; zone 6 : 5,95 pour 7,5 ; zone 3 à 0,75 × : 2,8 pour 3,75)
PANEL, BASE = 30e12, 88.967574
def walk(r):  # table 2, zone 6, objet ×0,9 (Formulas.WalkSpeed, plafond 140)
    return min(140, 2 * (16 + 2.95 * math.log10(1 + r * PANEL / 140))) * 0.9
ROUTE = 612.5 + 229.5  # trajet du vol de référence (studs parcourus + restants)

def run(r, g0, c_at_panel, slope, porter_start=1.1, route=ROUTE, dt=0.005):
    w = walk(r)
    c = max(0.0, c_at_panel + slope * (1 - r))
    t, gpos, ppos, ramp_at, ramp_rest = 0.0, -g0, 0.0, None, None
    while True:
        t += dt
        pv = w if t >= porter_start else 0.0
        ppos += pv * dt
        est = (ppos + pv * LAG) - gpos
        if ppos >= route:
            return ('safe', est, t, ramp_at, ramp_rest)
        if t >= START_DELAY:
            D = max(HOLD, HOLDS * w)
            back = w + GAIN_R * (est - D)
            floor = max(BASE, w)
            v = min(max(floor, back, 0), max(BASE, w * (1 + SURPLUS)))
            if c > 0 and pv > 0:
                if ramp_at is None and v <= max(BASE, w) + LAW_SLACK:
                    ramp_at, ramp_rest = t, route - ppos
                if ramp_at is not None:
                    k = min((t - ramp_at) / RAMP_S, 1)
                    v = max(v, w + EFF * c * k)
            if pv > 0:
                v = min(v, pv + max(est, 0) / LAG)
            gpos += v * dt
            if est <= REACH:
                return ('capture', route - ppos, t, ramp_at, ramp_rest)

def show(label, res, w):
    kind, x, t, ra, rr = res
    if kind == 'safe':
        return f"{label} : SAFE, avance {x:.1f} studs ({x - REACH:+.1f} au-delà de la portée)"
    return f"{label} : ATTRAPÉ à {x:.0f} studs de la safe ({t:.1f} s)"

if __name__ == '__main__':
    # Tapis : niveau 25 (6 × 2^24 = 100,7 M de Speed par seconde, Config/Training, table 2), trail Hyperspace × 12 (kit de zone 6).
    per_s = 6 * 2 ** 24 * 12
    for secs in (30, 60):
        r = 1 + per_s * secs / PANEL
        print(f"tapis {secs} s : Speed affichée +{per_s * secs:.3g} → r = {r:.5f}, marche {walk(r) - walk(1):+.4f} stud/s")
    print()
    print("Contrôle : réglage de l'essai (AuPanneau 0, Pente 15) sur le vol de référence (0,5 ×, vigile à 15,5) :",
          show("0,5 ×", run(0.5, 15.5, 0, 15), walk(0.5)), "(mesuré : attrapé à 229,5)")
    print()
    for cp in (4.5, 5.0, 5.5, 6.0):
        cells = [show(f"vigile à {g0}", run(1.0, g0, cp, 0), walk(1)) for g0 in (5, 15.5, 30, 60)]
        print(f"1 ×, AuPanneau {cp} : " + " ; ".join(cells))

# ---- Variante « marge visée » : après le déclenchement, le vigile règle son rapprochement pour que l'écart vu arrive à
# M(r) studs au bord de la safe : c = (écart estimé − M(r)) ÷ (distance restante ÷ marche), recalculé à chaque pas
# (il se rattrape s'il a pris du retard). M(1) = portée de capture + marge ; M(r) = M(1) − K × (1 − r) : sous le
# panneau, M négatif = capture avant la safe ; au-dessus, la marge grandit. Distance restante en jeu : à vol d'oiseau
# jusqu'au volume SafeZone le plus proche (dans la trace de référence : 789 à vol d'oiseau pour ~808 de trajet).
def run_margin(r, g0, margin_panel, K, porter_start=1.1, route=ROUTE, dt=0.005, straight=0.977):
    w = walk(r)
    M = margin_panel - K * (1 - r)
    t, gpos, ppos, ramp_at = 0.0, -g0, 0.0, None
    while True:
        t += dt
        pv = w if t >= porter_start else 0.0
        ppos += pv * dt
        est = (ppos + pv * LAG) - gpos
        if ppos >= route:
            return ('safe', est, t, ramp_at, None)
        if t >= START_DELAY:
            D = max(HOLD, HOLDS * w)
            back = w + GAIN_R * (est - D)
            floor = max(BASE, w)
            v = min(max(floor, back, 0), max(BASE, w * (1 + SURPLUS)))
            if pv > 0:
                if ramp_at is None and v <= max(BASE, w) + LAW_SLACK:
                    ramp_at = t
                if ramp_at is not None:
                    rest_time = max((route - ppos) * straight / w, 0.5)
                    c = max(0.0, (est - M) / rest_time)
                    k = min((t - ramp_at) / RAMP_S, 1)
                    v = max(v, w + EFF * c * k)
                v = min(v, pv + max(est, 0) / LAG, max(BASE, w * (1 + SURPLUS)))
            gpos += v * dt
            if est <= REACH:
                return ('capture', route - ppos, t, ramp_at, None)

if __name__ == '__main__':
    MP = REACH + 2.5
    print(f"\n== Variante marge visée : M(1) = {MP} (portée 3 + 2,5) ==")
    for K in (60, 90):
        print(f"K = {K} : M(0,75) = {MP - K * 0.25:.1f}, M(0,5) = {MP - K * 0.5:.1f}")
        for r in (1.0, 0.75, 0.5):
            for ps in (1.1, 0.8):
                cells = [show(f"vigile à {g0}", run_margin(r, g0, MP, K, porter_start=ps), walk(r)) for g0 in (15.5, 30, 60)]
                print(f"  {r} ×, porteur parti à {ps} s : " + " ; ".join(cells))
        per_s = 6 * 2 ** 24 * 12
        for secs in (30, 60):
            rr = 1 + per_s * secs / PANEL
            cells = [show(f"vigile à {g0}", run_margin(rr, g0, MP, K), walk(rr)) for g0 in (15.5, 30, 60)]
            print(f"  1 × + {secs} s de tapis (r = {rr:.5f}) : " + " ; ".join(cells))
