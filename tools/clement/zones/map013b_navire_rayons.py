"""MAP-013 (10/12) : controle en LECTURE SEULE de l'ouverture de la coque des navires (zone 2), sur les vrais triangles.
Ne modifie ni ne publie rien : aucun GLB, aucun asset, le .blend n'est pas enregistre.

Usage (ligne de commande, Blender ferme) :
  "C:\\Program Files\\Blender Foundation\\Blender 5.2\\blender.exe" -b "<StealAShop-Art>\\References\\Map\\Zones\\Zone2_pirate\\portage_v6\\zone2_navire_v6_portage_salle.blend" --python tools\\clement\\zones\\map013b_navire_rayons.py

Repere des pieces ENV_Z2_Navire_* dans le .blend : centre de la vitre Blender = origine ; x le long de la rue, y vers la mer (la rue est a y negatif,
le plan du flanc est a y = -1,3), z = hauteur - 18 (le bas de la vitre est a z = -17, le haut a z = +17).
Ce que le script mesure :
  1. la hauteur libre du tunnel de la vitre (rayons verticaux a x = 0, de y = -0,55 en avant) ;
  2. 315 rayons (21 x 15) perpendiculaires, partis de 60 studs en avant, vers l'ouverture libre (x +-37,5 ; hauteur 2,0 a 33,8 au-dessus de la rue), pour la vitre
     de 77 x 22,85 puis de 77 x 34 : nombre arrete, et la piece qui arrete.
Resultat attendu (10/12) : tunnel libre de z -17 a +17 (34 studs) ; 0 rayon arrete pour 22,85 et pour 34 : la coque ne cache pas la vitre."""
import bpy, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree

objs = [o for o in bpy.data.objects if o.name.startswith("ENV_Z2_Navire_") and o.type == 'MESH']
trees = []
for o in objs:
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.transform(o.matrix_world)
    trees.append((o.name, BVHTree.FromBMesh(bm)))
    bm.free()
print("MAP013B pieces lues :", len(trees))


def first_hit(origin, direction, dist):
    best = None
    for name, tr in trees:
        h = tr.ray_cast(origin, direction, dist)
        if h[0] is not None and (best is None or h[3] < best[1]):
            best = (name, h[3], h[0])
    return best


# 1. hauteur libre du tunnel : rayons de face a x = 0 pour chaque hauteur (pas 0,25)
libres = []
z = -22.0
while z <= 22.0:
    h = first_hit(Vector((0.0, -40.0, z)), Vector((0, 1, 0)), 39.45)
    libres.append((round(z, 2), h is None))
    z += 0.25
# plage libre continue autour de z = 0 (le centre de la vitre)
d = dict(libres)
hi = 0.0
while d.get(round(hi + 0.25, 2), False):
    hi += 0.25
lo = 0.0
while d.get(round(lo - 0.25, 2), False):
    lo -= 0.25
print("MAP013B tunnel libre (plage continue autour du centre) : z de %.2f a %.2f, hauteur %.2f (bas de vitre -17, haut +17 ; les filets du cadre prennent 0,7)" % (lo, hi, hi - lo))


# 2. 315 rayons perpendiculaires
def grille(h_bas, h_haut):
    n = b = 0
    noms = {}
    for i in range(21):
        for j in range(15):
            x = -37.5 + 75.0 * i / 20
            hh = h_bas + (h_haut - h_bas) * j / 14
            z = hh - 18.0
            h = first_hit(Vector((x, -60.0, z)), Vector((0, 1, 0)), 59.45)
            n += 1
            if h:
                b += 1
                noms[h[0]] = noms.get(h[0], 0) + 1
    return n, b, noms


for lab, (hb, ht) in (("vitre 77 x 22,85 (2,0 a 23,0)", (2.0, 23.0)), ("vitre 77 x 34 (2,0 a 33,8)", (2.0, 33.8))):
    n, b, noms = grille(hb, ht)
    print("MAP013B %s : %d rayons, %d arretes %s" % (lab, n, b, noms))


# 3. herse levee (script 01) : d = 0,52 (plan de la herse, 0,775 devant le verre Studio), x +-37,5. Un rayon de face vers chaque point doit etre arrete par la coque
#    avant d'arriver. Deux bandes : (a) y 35,5 a 52 au-dessus de la rue = la partie VISIBLE de la herse levee (herse a barreaux de 17) ;
#    (b) y 53 a 69 = le haut d'un rideau plein de 34 : la coque s'arrete a ~53 (le flanc rentre), cette bande depasserait du bordage.
def bande(h_bas, h_haut, etiquette):
    vus = tot = 0
    for i in range(13):
        for j in range(12):
            x = -37.5 + 75.0 * i / 12
            z = (h_bas + (h_haut - h_bas) * j / 11) - 18.0
            h = first_hit(Vector((x, -60.0, z)), Vector((0, 1, 0)), 60.27)
            tot += 1
            if h is None:
                vus += 1
    print("MAP013B herse levee %s (y %.1f a %.1f) : %d rayons de face, %d arrivent au plan avant" % (etiquette, h_bas, h_haut, tot, vus))


bande(35.5, 52.0, "partie a barreaux")
bande(53.0, 69.0, "haut d'un rideau plein de 34")
