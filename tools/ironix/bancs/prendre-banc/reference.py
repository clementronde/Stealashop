# Banc prendre (L-989) : d'où viennent les tableaux REF_PRISE et REF_POSE de tests.mains.luau. Ne lit jamais src.
#   python reference.py      affiche les tableaux (à recopier) et l'écart avec le film de Clément
# Sources : sa réponse du 22/12 (ligne L-989 de la liaison) ; TRAJET, SAISIE, DEPART et X.ecarts de
# tools/clement/gestes_scene_lab_2026-12-22.luau ; présentoir du film relu dans la place DEV (dessus à 1,16 stud du sol, joueur à
# 3 / 2 + 1 = 2,5 studs de son centre) ; poses de Grab et Place (mêmes relevés que tests.mains.luau). Avatar : pieds 3 studs sous
# HumanoidRootPart. Tout est donné en { devant le joueur, au-dessus des pieds }, studs.
import bisect
import math
import sys

sys.stdout.reconfigure(encoding="utf-8")
U = [0, .25, .5, .625, .75, .875, 1]
HAUT = [0, .17, .33, .51, .78, .94, 1]
FOND = [0, -.08, -.39, -.62, -.48, .2, 1]
# t, mains y, mains z, tête y, tête z, regard y
GRAB = [(0, -.25, -1, 1.66, -.24, -.10), (.033, -.28, -1.22, 1.58, -.47, -.16), (.067, -.33, -1.64, 1.38, -.87, -.25),
        (.1, -.36, -1.86, 1.27, -1.04, -.29), (.133, .39, -1.79, 1.43, -.85, -.25), (.167, 1.50, -1.52, 1.63, -.52, -.17),
        (.2, 2.25, -.59, 1.81, -.02, -.05), (.233, 2.64, .19, 1.80, .26, .03), (.3, 1.75, -.96, .93, -.76, -.12),
        (.4, 2.38, -.29, 1.55, -.17, -.02), (.6, 2.40, .09, 1.55, .16, .03)]
PLACE = [(0, 2.40, .09, 1.55, .16, .03), (.067, 2.59, .30, 1.75, .34, .07), (.1, 2.04, -.59, 1.75, 0, -.04),
         (.133, 1.10, -1.60, 1.63, -.45, -.17), (.167, .16, -1.79, 1.43, -.83, -.25), (.2, -.48, -1.86, 1.20, -1.13, -.31),
         (.3, -.65, -1.84, .93, -1.33, -.39)]
LIFT = 7  # image où le marqueur Lift part au banc (six fois 1/60 : 0,0999…)
OBJET_HAUT, POSE_A = 2.2, (2.5, 1.16)
PROFONDEURS = [.2, 1.4, 3, 5, 7, 10, 14, 20, 25]


def lire(xs, ys, x):
    if x <= xs[0]:
        return ys[0]
    if x >= xs[-1]:
        return ys[-1]
    i = bisect.bisect_left(xs, x)
    return ys[i - 1] + (ys[i] - ys[i - 1]) * (x - xs[i - 1]) / (xs[i] - xs[i - 1])


def poses(anim, t):
    y, z, ty, tz, r = (lire([p[0] for p in anim], [p[c] for p in anim], t) for c in range(1, 6))
    mains = (-z, y + 3)
    tete = (-tz - .841 * r, ty + 3 + .841 * math.cos(math.asin(r)))  # demi-tête 0,591 + 0,25
    return mains, tete


def entre(a, b, k):
    return (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)


def ecart(mains_y):  # hauteur de l'objet par rapport aux mains au contact
    return max(-OBJET_HAUT, min(0, POSE_A[1] - mains_y))


def prise(prof):
    avance = prof / 2 + .18
    recul = min(.25, max(.03, avance / 60))
    contact, debut, out = ecart(2.64), None, []
    for k in range(1, 40):
        t = k / 60
        mains, tete = poses(GRAB, t)
        if prof > 20:
            out.append(entre(POSE_A, tete, min(1, max(0, (k - LIFT + 1) / 60 / .25))))
            continue
        haut = lire(U, HAUT, (t - .1) / .133)
        p = (mains[0] + avance, mains[1] + contact * (1 - haut))
        p = entre(POSE_A, p, min(1, max(0, (t - .05) / .05)))
        if debut is None and t >= .0999 and (p[1] > 5.45 or t >= .233):
            debut = k
        if debut is not None:
            p = entre(p, tete, min(1, (k - debut) / 60 / recul))
        out.append(p)
    return out


def pose(prof):  # l'objet posé arrive à la 1re image
    avance = prof / 2 + .18
    sortie = min(.25, max(.03, avance / 60))
    contact, depart, out = ecart(2.52), poses(PLACE, 0)[1], []
    for k in range(1, 16):
        t = k / 60
        mains, tete = poses(PLACE, t)
        if prof > 20:
            out.append(entre(depart, POSE_A, min(1, t / .25)))
            continue
        haut = lire(U, HAUT, 1 - (t - .067) / .133)
        p = [mains[0] + avance, mains[1] + contact * (1 - haut)]
        if sortie > .067 and t > .067:  # objet profond : il ne descend pas avant la fin de l'avancée
            p[1] += max(0, 5.45 - p[1]) * (1 - min(1, max(0, (t - sortie) / .05)))
        p = entre(tete, p, min(1, t / sortie))
        debut = max(.15, sortie)
        reste = 1 - min(1, max(0, (t - debut) / (.2 - debut)))
        if POSE_A[0] - prof / 2 < 1.62:  # sous la tête : il descend d'abord, revient ensuite (V0 du code, pas de Clément)
            out.append((entre(POSE_A, p, 1 - (1 - reste) ** 4)[0], entre(POSE_A, p, reste ** 4)[1]))
        else:
            out.append(entre(POSE_A, p, reste))
    return out


def tableau(nom, f, images):
    print(f"local {nom} = {{ -- images {images}")
    for prof in PROFONDEURS:
        l = f(prof)
        print(f"\t{{ {prof:g}, " + ", ".join("{ %.2f, %.2f }" % l[k - 1] for k in images) + " },")
    print("}")


tableau("REF_PRISE", prise, [3, 5, 6, 8, 10, 12, 13, 14, 15, 17, 20, 24, 30])
tableau("REF_POSE", pose, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11])

# Le film (fonction `objet`, écart de profondeur par TRAJET.Fond) face à sa réponse chiffrée, objet de 1,4 stud.
print("\nprise, film -> réponse (objet de 1,4 stud) : t, film, réponse")
c, fin = (2.5 - 1.86, 1.16 - 2.64), None
m, h = poses(GRAB, .233)
fin = (h[0] - m[0], h[1] - m[1])
for k in range(6, 15):
    t = k / 60
    u, (m, _) = min(1, (t - .1) / .133), poses(GRAB, t)
    a, b = lire(U, HAUT, u), lire(U, FOND, u)
    film = (m[0] + c[0] + (fin[0] - c[0]) * b, m[1] + c[1] + (fin[1] - c[1]) * a)
    print("%.3f  (%.2f, %.2f)  (%.2f, %.2f)" % (t, *film, *prise(1.4)[k - 1]))
