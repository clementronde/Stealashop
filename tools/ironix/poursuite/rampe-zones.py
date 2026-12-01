# Simulation de la poursuite V3 + rampe sous le panneau (Guard/ChaseLaw + Guard/ChaseRamp), calée sur les vols de zone 3
# du 01/12 (docs/claude/poursuite/mesure-2026-12-01-DEV-zone3-rampe.md), puis appliquée aux zones 2 à 6 sur les
# longueurs de trajet V1 (L-576, provisoires). Proposition, rien dans le jeu. Lancer : py -I -X utf8 tools/ironix/poursuite/rampe-zones.py
import math
HOLD, HOLDS, GAIN_R, SURPLUS, FLEE_LOW, FLEE_HIGH = 24, 0.5, 1.5, 2.5, 0.5, 0.9
LAG, START_DELAY, REACH = 0.34, 1.0, 3.0
RAMP_GAIN, RAMP_S, LAW_SLACK, SPEED_SLACK = 15, 1.0, 1.5, 5
# Config/Zones lu dans le DEV (table 2) : panneau, base du vigile (PanelCarrySpeed), marche avec l'objet à 0,75 et 0,5 ×
Z = {
    2: (15000, 39.600529, {0.75: 38.9442, 0.5: 38.0233}),
    3: (1600000, 50.348139, {0.75: 49.6848, 0.5: 48.7499}),
    4: (170000000, 61.107746, {0.75: 60.4443, 0.5: 59.5093}),
    5: (19000000000, 71.984242, {0.75: 71.3208, 0.5: 70.3858}),
    6: (30000000000000, 88.967574, {0.75: 88.3041, 0.5: 87.3691}),
}

def law(base, walk, gap):  # Guard/ChaseLaw.Speed, voleur qui fuit tout droit (away = walk)
    D = max(HOLD, HOLDS * walk)
    back = walk + GAIN_R * (gap - D)
    floor = base if walk <= base else walk + (base - walk) * 1.0  # Flee = 1 : plancher = base
    top = max(base, walk * (1 + SURPLUS))
    return min(max(floor, back, 0), top), D

def run(zone, m, route, g0, porter_start=1.1, ramp=True, dt=0.005):
    panel, base, walks = Z[zone]
    w = walks[m] if m in walks else base
    r = m
    t, gpos, ppos = 0.0, -g0, 0.0  # le porteur part de 0 vers +route ; le vigile g0 studs derrière
    ramp_at = None
    info = {}
    while True:
        t += dt
        pv = w if t >= porter_start else 0.0
        ppos += pv * dt
        if ppos >= route:
            est = (ppos + pv * LAG) - gpos
            return dict(info, fin='safe', t=t, avance=est - (w * LAG), avance_est=est, ramp_at=ramp_at)
        if t >= START_DELAY:
            est = (ppos + pv * LAG) - gpos
            v, D = law(base, w, est)
            if ramp and r < 1 and pv > 0:
                if ramp_at is None and v <= base + LAW_SLACK:
                    ramp_at = t
                    info['ramp_rest'] = route - ppos
                    info['ramp_gap'] = est
                if ramp_at is not None:
                    k = min((t - ramp_at) / RAMP_S, 1)
                    v = max(v, w + RAMP_GAIN * (1 - r) * k)
            v = min(v, (pv + max(est, 0) / LAG) if pv > 0 else v)  # ChaseLaw.Approach
            gpos += v * dt
            # capture : écart vu (vigile LAG s plus tôt → copie reçue) ≈ écart estimé en ligne droite
            if est <= REACH:
                return dict(info, fin='capture', t=t, reste=route - ppos, ramp_at=ramp_at)

# Détour mesuré : en zone 3, les courses réelles ont duré ~6 s de course à pleine marche (n1 du matin 6,3 s × 48,75 ;
# n4 6,0 s × 49,68 ; n3 6,1 s × 50,35), soit ~300 studs parcourus pour 263,6 à vol d'oiseau : +36 studs (sortie du
# magasin, retour sur l'axe, virages). Ajouté à toutes les longueurs.
EXTRA = 36
print("== Calage sur les vols de zone 3 (carte actuelle, 263,6 + 36 = ~300 studs parcourus) ==")
for lab, m, g0, mes in (("n2 0,5 ×, vigile à 47,8", 0.5, 47.8, "mesuré : rampe 2,88 s, capture 6,01 s à 101 studs"),
                        ("n4 0,75 ×, vigile à 65,0", 0.75, 65.0, "mesuré : rampe 3,72 s, safe à 7,00 s, écart estimé 17,2"),
                        ("n1 du matin 0,5 ×, sans rampe, vigile à 52,8", 0.5, 52.8, "mesuré : safe à 7,37 s, écart estimé 21,3")):
    res = run(3, m, 263.6 + EXTRA, g0, ramp=not lab.startswith("n1 du matin"))
    if res['fin'] == 'capture':
        print(f"  {lab} : rampe {res['ramp_at'] and round(res['ramp_at'], 2)} s, capture {res['t']:.2f} s à {res['reste']:.0f} studs de trajet de la safe ({mes} ; à 6,01 s, il restait ~63 studs de trajet)")
    else:
        print(f"  {lab} : rampe {res['ramp_at'] and round(res['ramp_at'], 2)} s, safe à {res['t']:.2f} s, écart estimé {res['avance_est']:.1f} ({mes})")

# Trajets V1 (L-576) : zones de 200, 255, 314, 368, 427, 500 studs, magasin au milieu de sa zone
L = [200, 255, 314, 368, 427, 500]
ROUTE_V1 = {k: sum(L[:k - 1]) + L[k - 1] / 2 for k in range(1, 7)}
ROUTE_NOW = {2: 145, 3: 263.6, 4: 419, 5: 595, 6: 795}  # carte actuelle (vitrine → bord de la safe, à plat)
print("\n== Zones 2 à 6, formule 15 × (1 − r) ; vigile parti à 30 ou 60 studs (vols du 01/12 : 28 à 65) ==")
for zone in (2, 3, 4, 5, 6):
    for name, routes in (("V1", ROUTE_V1), ("actuel", ROUTE_NOW)):
        route = routes[zone] + EXTRA
        for m in (0.75, 0.5):
            cells = []
            for g0 in (30, 60):
                res = run(zone, m, route, g0)
                w = Z[zone][2][m]
                if res['fin'] == 'capture':
                    cells.append(f"g0 {g0} : ATTRAPÉ à {res['reste']:.0f} studs de la safe ({res['t']:.1f} s)")
                else:
                    cells.append(f"g0 {g0} : safe, avance {res['avance_est']:.1f} studs ({res['avance_est'] / w:.2f} s)")
            print(f"  zone {zone} {name} {route:.0f} studs, {m} × : " + " ; ".join(cells))
