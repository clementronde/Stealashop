# Analyse des 4 traces DEV (docs/claude/poursuite/mesure-2026-12-01-DEV-zone3.csv) et simulation du rapprochement
# sous le panneau (proposition, rien dans le jeu). Lancer : py -I -X utf8 tools/ironix/poursuite/traces-zone3.py
import csv, math, os
HERE = os.path.dirname(os.path.abspath(__file__))
CSV = os.path.join(HERE, '..', '..', '..', 'docs', 'claude', 'poursuite', 'mesure-2026-12-01-DEV-zone3.csv')
rows = {}
for r in csv.DictReader(open(CSV, encoding='utf-8')):
    rows.setdefault(r['course'], []).append({k: (r[k] if k in ('course', 'phase') else float(r[k])) for k in r})

REACH = 3.0  # Chase.ClientView.ContactReach (DEV, ChaseContactReachDev) ; 4 en PROD (CatchDistance)
print("== Traces ==")
for name, rs in rows.items():
    D = rs[0]['D']
    start = next(r for r in rs if r['v_vigile_reelle'] > 1)
    first = next((r for r in rs if r['t'] >= start['t'] and r['ecart_estime'] <= D + 1), None)
    body = [r for r in rs if r['reste_safe'] >= 15]
    # début de la croisière stable : premier relevé à partir duquel la marche demandée au vigile reste à ±1,5 stud/s
    # de la base (50,35) et la vitesse réelle à ±5 de la marche du porteur, jusqu'au freinage au bord de la safe.
    stable = None
    for i, r in enumerate(body):
        if r['t'] < start['t']:
            continue
        if all(abs(x['ws_vigile'] - 50.35) <= 1.5 and abs(x['v_vigile_reelle'] - x['ws_porteur']) <= 5 for x in body[i:]):
            stable = r
            break
    end = rs[-1]
    mn = min((r for r in body if stable and r['t'] >= stable['t']), key=lambda r: r['ecart_estime'], default=None)
    print(f"{name}: départ du vigile {start['t']:.2f} s (écart estimé {start['ecart_estime']:.1f}) ; "
          f"1re arrivée à D+1 : {first['t']:.2f} s (écart {first['ecart_estime']:.1f}, reçu {first['ecart_recu']:.1f}) ; "
          f"croisière stable : {stable['t']:.2f} s (écart {stable['ecart_estime']:.1f}, reste {stable['reste_safe']:.1f} studs) ; "
          f"écart estimé mini ensuite {mn['ecart_estime']:.1f} à {mn['t']:.2f} s ; "
          f"temps de croisière avant la safe {end['t'] - stable['t']:.2f} s")
    if stable and name.startswith('n1'):
        a = [r for r in body if r['t'] >= stable['t']]
        slope = (a[-1]['ecart_estime'] - a[0]['ecart_estime']) / (a[-1]['t'] - a[0]['t'])
        print(f"   n1 : pente de l'écart estimé en croisière {slope:+.2f} stud/s (base − marche = {50.348 - 48.75:+.2f})")
        T = a[0]['reste_safe'] / 48.75
        print(f"   n1 : pour être attrapé au bord de la safe, il fallait {(a[0]['ecart_estime'] - REACH) / T:.2f} stud/s "
              f"de rapprochement pendant {T:.2f} s (écart {a[0]['ecart_estime']:.1f} → {REACH})")

# Vol 2 à 1,45 s : écart vu par le joueur ≈ place du vigile 0,34 s plus tôt → copie reçue maintenant.
n2 = rows['n2_z3_x0.9']
r = next(x for x in n2 if abs(x['t'] - 1.45) < 0.02)
print(f"\nVol 2 à {r['t']:.2f} s : écart reçu {r['ecart_recu']:.2f}, écart estimé {r['ecart_estime']:.2f}, "
      f"vitesse reçue du porteur {r['v_porteur_recue']:.1f}, retard {r['lag_s']:.3f} s -> "
      f"porteur sur son écran ≈ {r['v_porteur_recue'] * r['lag_s']:.1f} studs devant sa copie")

# ---- Simulation ----
def walk(m):  # marche d'un porteur (table 2, zone 3, objet ×0,9, trail compris dans la Speed affichée)
    shown = m * 1.6e6
    return min(140, 2 * (16 + 2.95 * math.log10(1 + shown / 140))) * 0.9
BASE = walk(1.0)
SCEN = {
    'A, croisière tardive (vol 1, stable à 3,64 s)': (26.4, 182.1),
    'B, croisière tôt (vol 2, stable à 2,01 s)': (26.2, 247.4),
}
LAWS = {
    'actuel (base − marche)': lambda m: max(BASE - walk(m), 0),
    'V1 linéaire 15 × (1 − r)': lambda m: 15 * (1 - m) if m < 1 else 0,
    'V2 quadratique 30 × (1 − r)²': lambda m: 30 * (1 - m) ** 2 if m < 1 else 0,
}
RAMP = 1.0  # s : le rapprochement monte de 0 à sa valeur en 1 s après le début de la croisière (« progressif »)
print("\n== Simulation (capture à l'écart vu ≤ 3 studs ; rapprochement monté en 1 s) ==")
for sname, (g0, rest) in SCEN.items():
    print(f"\nScénario {sname} : écart {g0} studs, {rest} studs jusqu'à la safe")
    for lname, law in LAWS.items():
        print(f"  {lname}")
        for m in (1.0, 0.9, 0.75, 0.5, 0.25):
            w = walk(m)
            c = law(m)
            T = rest / w
            g, t, dt, caught = g0, 0.0, 0.001, None
            while t < T:
                g -= c * min(t / RAMP, 1) * dt
                t += dt
                if g <= REACH:
                    caught = t
                    break
            if caught is not None:
                out = f"ATTRAPÉ à {caught:.2f} s, {rest - w * caught:.0f} studs avant la safe"
            else:
                out = f"arrive en safe après {T:.2f} s, écart restant {g:.1f}"
            print(f"    {m:>4} × : marche {w:.2f} (−{BASE - w:.2f}), rapprochement {c:.2f} stud/s → {out}")

# ---- Vérification du déclenchement codé (Guard/ChaseRamp, Chase.V3.Ramp) sur les traces ----
# Déclenchement : porteur à pleine course (vitesse reçue ≥ 0,9 × sa marche : Flee = 1), marche demandée au vigile (loi)
# ≤ base + 1,5, vitesse au sol du vigile ≥ marche du porteur − 5, après le départ du vigile.
print("\n== Déclenchement de la rampe sur les traces ==")
for name, rs in rows.items():
    start = next(r for r in rs if r['v_vigile_reelle'] > 1)
    hit = next((r for r in rs if r['t'] >= start['t'] and r['v_porteur_recue'] >= 0.9 * r['ws_porteur']
                and 0 < r['ws_vigile'] <= 50.348 + 1.5 and r['v_vigile_reelle'] >= r['ws_porteur'] - 5), None)
    print(f"{name}: " + (f"déclenchée à {hit['t']:.2f} s (écart estimé {hit['ecart_estime']:.1f}, {hit['reste_safe']:.1f} studs avant la safe)" if hit else "jamais"))

# ---- Formule exacte du jeu : vitesse = max(loi, marche + Gain(1 − r) k) ; loi ≈ base sous le panneau ----
print("\n== Formule du jeu (rapprochement total = max(base − marche, 15 (1 − r) k), k sur 1 s) ==")
for sname, (g0, rest) in SCEN.items():
    print(f"Scénario {sname}")
    for m in (1.0, 0.9, 0.75, 0.5):
        w = walk(m)
        c = 15 * (1 - m) if m < 1 else 0
        T = rest / w
        g, t, dt, caught = g0, 0.0, 0.001, None
        while t < T:
            g -= max(BASE - w, c * min(t / RAMP, 1)) * dt
            t += dt
            if g <= REACH:
                caught = t
                break
        out = (f"ATTRAPÉ à {caught:.2f} s après la rampe, {rest - w * caught:.0f} studs avant la safe" if caught is not None
               else f"arrive en safe après {T:.2f} s, écart restant {g:.1f}")
        print(f"   {m:>4} × : rapprochement visé {c:.2f} → {out}")
