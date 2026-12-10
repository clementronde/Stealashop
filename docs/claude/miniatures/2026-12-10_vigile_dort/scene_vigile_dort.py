"""MKT-002 : miniature « je vole pendant que le vigile dort », scène Blender.

Recrée toute la scène depuis les fichiers d'origine, lus seulement (rien n'y est écrit) :
  - StealAShop-Art/Guards/Guard_Animations.blend  : le vigile Guard_Z1 (Mini Mart), rig R15 ;
  - StealAShop-Art/Guards/Player_Animations.blend : les bras et les mains R15 du joueur ;
  - StealAShop-Art/Items/V5_Meshy_Lots/<Zx>/ITM_<objet>.glb et cartes/v52_<objet>_{color,metallic,roughness}.png.
Le décor (rayons de la supérette de la zone 1, sol, murs, plafond, chaise, comptoir) est fait ici : lisse,
sans tenons, arêtes en facettes (chanfreins à 1 segment, cylindres à 8 pans).
Aucune image générée par une IA, aucun téléchargement. La lueur de rareté est composée à partir du masque
de l'objet (flou, rayons, étincelles), comme une retouche.

Lancer (PowerShell, depuis la racine du dépôt) :
  & "C:\\Program Files\\Blender Foundation\\Blender 5.2\\blender.exe" -b --factory-startup `
    --python docs/claude/miniatures/2026-12-10_vigile_dort/scene_vigile_dort.py -- --rendu tout

Options (après « -- ») :
  --objet Z1_SacDeMonnaie   objet volé (ItemId v5.2)
  --rarete Legendary        couleur de la lueur : Rare, Epic, Legendary, Mythic (prompt_miniatures.md)
  --res 1920                largeur du rendu (hauteur = 9/16)
  --samples 128             échantillons Cycles
  --rendu tout              tout = passes + brut + contrôle ; aucun = scène seule
  --cadrage A               A, B, C ou D (essais de cadrage)
  --sortie <dossier>        défaut : dossier du script
  --prefixe ""              préfixe des fichiers écrits (essais) ; avec un préfixe, pas de .blend
  --blend 1                 enregistre scene_vigile_dort.blend (images empaquetées) ; 0 = non
  --gilet 0                 0 = vigile Z1 en chemise et casquette bleues ; 1 = avec son gilet fluo (accessoire du jeu)
Sorties : brut_1920x1080.png (sans texte), controle_320x180.png, et les passes en PNG transparent, à empiler
de bas en haut : passe_decor.png, passe_lueur.png, passe_vigile.png, passe_mains_objet.png (décor à 86 %, + éclat et
vignettage dans le brut). passe_masque_objet.png = masque de l'objet seul (sélection pour la retouche).
"""
import bpy
import bmesh
import math
import os
import random
import sys

import numpy as np
from mathutils import Euler, Matrix, Vector

ART = r"C:\Users\Charment\Documents\StealAShop-Art"
GUARD_BLEND = os.path.join(ART, "Guards", "Guard_Animations.blend")
PLAYER_BLEND = os.path.join(ART, "Guards", "Player_Animations.blend")
ITEMS = os.path.join(ART, "Items", "V5_Meshy_Lots")
HERE = os.path.dirname(os.path.abspath(__file__))

# --- Options -----------------------------------------------------------------------------------
OPT = {"objet": "Z1_SacDeMonnaie", "rarete": "Legendary", "res": "1920", "samples": "128",
       "rendu": "tout", "cadrage": "A", "sortie": HERE, "prefixe": "", "blend": "1", "gilet": "0"}
if "--" in sys.argv:
    _a = sys.argv[sys.argv.index("--") + 1:]
    for _i in range(0, len(_a) - 1, 2):
        OPT[_a[_i].lstrip("-")] = _a[_i + 1]
RES_X = int(OPT["res"])
RES_Y = RES_X * 9 // 16
OUT = os.path.abspath(OPT["sortie"])
os.makedirs(OUT, exist_ok=True)
PFX = OPT["prefixe"]

RARITY = {"Rare": "2F9BFF", "Epic": "A855F7", "Legendary": "FFC21A", "Mythic": "FF3B5C"}
GLOW = RARITY.get(OPT["rarete"], "FFC21A")
CONTOUR = "040435"  # contour des icônes et des miniatures du jeu

# Cadrages : caméra derrière la tête du joueur (repère du joueur : X à sa droite, Y devant lui) ;
# places voulues du centre de l'objet et de la tête du vigile (fractions de l'image, 0,0 = haut gauche) ;
# focale de départ (capteur 36 mm), ajustée par la visée.
CADRAGES = {  # cam = position (monde) ; col = hauteur du col saisi (fraction de l'objet) ;
    # epaule_g / epaule_d = d'où partent les bras, par rapport au centre de l'objet (droite, haut, vers
    # la caméra ; studs, axes de la caméra) : le bras gauche arrive du bord gauche, le droit monte du bas
    "A": dict(cam=(-0.95, -0.35, 5.05), objet_xy=(0.36, 0.43), vigile_xy=(0.79, 0.42), lens=20, col=0.74,
              epaule_g=(-2.5, -1.3, 0.3), epaule_d=(1.1, -3.0, 0.8)),
    "B": dict(cam=(-0.5, -0.5, 4.2), objet_xy=(0.36, 0.43), vigile_xy=(0.78, 0.42), lens=20, col=0.74,
              epaule_g=(-2.5, -1.3, 0.3), epaule_d=(1.1, -3.0, 0.8)),
    "C": dict(cam=(-1.1, 0.0, 4.5), objet_xy=(0.38, 0.38), vigile_xy=(0.80, 0.42), lens=19, col=0.74,
              epaule_g=(-2.5, -1.3, 0.3), epaule_d=(1.1, -3.0, 0.8)),
    "D": dict(cam=(-0.2, -0.4, 4.85), objet_xy=(0.34, 0.44), vigile_xy=(0.74, 0.42), lens=21, col=0.74,
              epaule_g=(-2.5, -1.3, 0.3), epaule_d=(1.1, -3.0, 0.8)),
}
CAD = CADRAGES.get(OPT["cadrage"], CADRAGES["A"])

# Mise en place (studs ; Z en haut ; l'allée court vers +Y)
SHELF_FRONT_X = -3.0     # face avant du rayon de gauche
SHELF_TOP = 2.75         # dessus de la planche qui porte l'objet
ITEM_H = 1.8             # hauteur de l'objet dans la scène
ITEM_XY = Vector((-2.75, 3.0))
ITEM_TILT = 14.0         # l'objet bascule vers le joueur (il le tire du rayon)
GUARD_XY = Vector((0.4, 12.8))
GUARD_TURN = 12.0        # le vigile est tourné un peu vers l'allée


# --- Couleurs et matériaux ---------------------------------------------------------------------
def srgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def lin(h):
    return tuple((v / 12.92) if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in srgb(h)) + (1.0,)


_MATS = {}


def principled(name, col, rough=0.42, metal=0.0, emit=0.0, coat=0.0):
    key = (name, col if isinstance(col, str) else tuple(col), rough, metal, emit, coat)
    if key in _MATS:
        return _MATS[key]
    m = bpy.data.materials.new(name)
    b = m.node_tree.nodes.get("Principled BSDF")
    c = lin(col) if isinstance(col, str) else tuple(col)
    b.inputs["Base Color"].default_value = c
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit > 0:
        b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = emit
    if coat > 0:
        b.inputs["Coat Weight"].default_value = coat
        b.inputs["Coat Roughness"].default_value = 0.08
    m.diffuse_color = c
    _MATS[key] = m
    return m


def contour_material():
    """Coque retournée : sa face arrière dessine le trait ; invisible pour tout rayon autre que la caméra."""
    m = bpy.data.materials.new("M_Contour")
    nt = m.node_tree
    for n in list(nt.nodes):
        if n.type != "OUTPUT_MATERIAL":
            nt.nodes.remove(n)
    out = [n for n in nt.nodes if n.type == "OUTPUT_MATERIAL"][0]
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    lp = nt.nodes.new("ShaderNodeLightPath")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = lin(CONTOUR)
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    inv = nt.nodes.new("ShaderNodeMath")
    inv.operation = "SUBTRACT"
    inv.inputs[0].default_value = 1.0
    nt.links.new(lp.outputs["Is Camera Ray"], inv.inputs[1])
    fac = nt.nodes.new("ShaderNodeMath")
    fac.operation = "MAXIMUM"
    nt.links.new(geo.outputs["Backfacing"], fac.inputs[0])
    nt.links.new(inv.outputs[0], fac.inputs[1])
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(fac.outputs[0], mix.inputs[0])
    nt.links.new(em.outputs[0], mix.inputs[1])
    nt.links.new(tr.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    m.diffuse_color = lin(CONTOUR)
    return m


def add_rim(mat, hexcol, strength, power=3.0):
    """Liseré de lumière : émission sur les bords vus en rasant (Layer Weight > Facing)."""
    nt = mat.node_tree
    out = [n for n in nt.nodes if n.type == "OUTPUT_MATERIAL"][0]
    src = out.inputs["Surface"].links[0].from_socket
    lw = nt.nodes.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.5
    pw = nt.nodes.new("ShaderNodeMath")
    pw.operation = "POWER"
    pw.inputs[1].default_value = power
    nt.links.new(lw.outputs["Facing"], pw.inputs[0])
    st = nt.nodes.new("ShaderNodeMath")
    st.operation = "MULTIPLY"
    st.inputs[1].default_value = strength
    nt.links.new(pw.outputs[0], st.inputs[0])
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = lin(hexcol)
    nt.links.new(st.outputs[0], em.inputs["Strength"])
    add = nt.nodes.new("ShaderNodeAddShader")
    nt.links.new(src, add.inputs[0])
    nt.links.new(em.outputs[0], add.inputs[1])
    nt.links.new(add.outputs[0], out.inputs["Surface"])


def stripes_material():
    """Manches rayées noir et blanc du voleur (rayures le long du bras, repère de la pièce)."""
    m = bpy.data.materials.new("M_Voleur_Manche")
    nt = m.node_tree
    b = nt.nodes.get("Principled BSDF")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    mul = nt.nodes.new("ShaderNodeMath")
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = 2.9
    fr = nt.nodes.new("ShaderNodeMath")
    fr.operation = "FRACT"
    gt = nt.nodes.new("ShaderNodeMath")
    gt.operation = "GREATER_THAN"
    gt.inputs[1].default_value = 0.5
    mx = nt.nodes.new("ShaderNodeMix")
    mx.data_type = "RGBA"
    mx.inputs["A"].default_value = lin("9A9EB2")  # rayures adoucies : le bras ne vole pas la vedette
    mx.inputs["B"].default_value = lin("1E2030")
    nt.links.new(tc.outputs["Object"], sep.inputs[0])
    nt.links.new(sep.outputs["Z"], mul.inputs[0])
    nt.links.new(mul.outputs[0], fr.inputs[0])
    nt.links.new(fr.outputs[0], gt.inputs[0])
    nt.links.new(gt.outputs[0], mx.inputs["Factor"])
    nt.links.new(mx.outputs["Result"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.5
    b.inputs["Coat Weight"].default_value = 0.2
    m.diffuse_color = lin("888888")
    return m


# --- Géométrie simple (style zone 1 : lisse, facettes) -----------------------------------------
def new_obj(name, me, coll):
    o = bpy.data.objects.new(name, me)
    coll.objects.link(o)
    return o


def box(name, size, loc, mat, coll, bevel=0.06, rot=(0, 0, 0)):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    o = new_obj(name, me, coll)
    o.location = loc
    o.rotation_euler = [math.radians(v) for v in rot]
    if bevel > 0:
        md = o.modifiers.new("Facettes", "BEVEL")
        md.width = min(bevel, min(size) * 0.45)
        md.segments = 1
        md.limit_method = "ANGLE"
    return o


def cyl(name, r, h, loc, mat, coll, sides=8, rot=(0, 0, 0), bevel=0.0):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=r, radius2=r, depth=h)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    o = new_obj(name, me, coll)
    o.location = loc
    o.rotation_euler = [math.radians(v) for v in rot]
    if bevel > 0:
        md = o.modifiers.new("Facettes", "BEVEL")
        md.width = bevel
        md.segments = 1
        md.limit_method = "ANGLE"
    return o


def poly(name, verts2d, depth, mat, coll):
    """Prisme plat dans le plan XZ, épaisseur selon Y (arcs des yeux)."""
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    vs = [bm.verts.new((x, 0, z)) for x, z in verts2d]
    f = bm.faces.new(vs)
    ext = bmesh.ops.extrude_face_region(bm, geom=[f])
    moved = [e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=moved)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    return new_obj(name, me, coll)


# --- Contour par coque retournée ----------------------------------------------------------------
M_CONTOUR = None
CAM = None
F_PX = 1.0


def add_outline(o, px, min_size=0.0, even=True):
    if o.type != "MESH" or px <= 0:
        return
    if min_size and max(o.dimensions) < min_size:
        return
    mw = o.matrix_world
    center = mw @ (sum((Vector(c) for c in o.bound_box), Vector()) / 8)
    d = (center - CAM.matrix_world.translation).length
    s = max(mw.to_scale())
    o.data.materials.append(M_CONTOUR)
    md = o.modifiers.new("Contour", "SOLIDIFY")
    md.thickness = px * d / F_PX / s
    md.offset = 1.0
    md.use_flip_normals = True
    md.use_rim = False
    md.use_even_offset = even  # False sur les maillages à pointes (sinon des épines noires)
    md.material_offset = 100  # bornée au dernier emplacement : M_Contour


# --- Rigs R15 : chargement et poses ------------------------------------------------------------
def load_objects(blend, keep):
    with bpy.data.libraries.load(blend, link=False) as (src, dst):
        names = [n for n in src.objects if keep(n)]
        dst.objects = list(names)
    return dict(zip(names, dst.objects))


def eul(x=0.0, y=0.0, z=0.0):
    """Rotation X puis Y puis Z autour des axes du rig au repos (degrés)."""
    return Euler((math.radians(x), math.radians(y), math.radians(z)), "XYZ").to_matrix()


def piv(p, R3):
    return Matrix.Translation(p) @ R3.to_4x4() @ Matrix.Translation(-p)


def hierarchy(arm):
    out = []

    def walk(b):
        out.append(b)
        for c in b.children:
            walk(c)
    for b in arm.data.bones:
        if b.parent is None:
            walk(b)
    return out


def fk(arm, spec, root_t=Vector()):
    """spec[os] = (matrice 3x3, 'rel' ou 'abs') : rotation autour de l'articulation, axes du rig au repos
    (le perso regarde +Y, sa droite est +X) ; 'abs' = orientation finale dans le rig. Rend T[os] (4x4)."""
    T = {}
    for b in hierarchy(arm):
        R, mode = spec.get(b.name, (Matrix.Identity(3), "rel"))
        Tp = T[b.parent.name] if b.parent else Matrix.Translation(root_t)
        if mode == "abs":
            R = Tp.to_3x3().inverted() @ R
        T[b.name] = Tp @ piv(b.head_local, R)
    return T


def reset_pose(arm):
    arm.animation_data_clear()
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()


def apply_pose(arm, T):
    for b in hierarchy(arm):
        Tp = T[b.parent.name] if b.parent else Matrix.Identity(4)
        Drel = Tp.inverted() @ T[b.name]
        arm.pose.bones[b.name].matrix_basis = b.matrix_local.inverted() @ Drel @ b.matrix_local
    bpy.context.view_layer.update()


def convert_rig_materials(objs):
    """Les couleurs du rig, en plastique brillant (vernis léger)."""
    cache = {}
    for o in objs:
        if o.type != "MESH":
            continue
        for slot in o.material_slots:
            m = slot.material
            if m is None or m.name.startswith("R_") or m.name.startswith("M_Contour"):
                continue
            if m.name not in cache:
                col = tuple(m.diffuse_color)
                b = m.node_tree.nodes.get("Principled BSDF") if m.node_tree else None
                if b:
                    col = tuple(b.inputs["Base Color"].default_value)
                cache[m.name] = principled("R_" + m.name, col, rough=0.38, coat=0.25)
            slot.material = cache[m.name]


def bbox_local(o):
    pts = [Vector(c) for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


# --- Scène ---------------------------------------------------------------------------------------
def main():
    global M_CONTOUR, CAM, F_PX
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    colls = {}
    for n in ("DECOR", "VIGILE", "MAINS", "OBJET", "LUMIERES"):
        c = bpy.data.collections.new(n)
        sc.collection.children.link(c)
        colls[n] = c
    M_CONTOUR = contour_material()
    rng = random.Random(7)

    # --- 1. L'objet volé : GLB du jeu + cartes couleur, métal, rugosité (comme sa SurfaceAppearance) ---
    item_id = OPT["objet"]
    zone = item_id.split("_")[0]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ITEMS, zone, "ITM_%s.glb" % item_id))
    imported = [o for o in bpy.data.objects if o not in before]
    item = [o for o in imported if o.type == "MESH"][0]
    for o in imported:
        for c in list(o.users_collection):
            c.objects.unlink(o)
        colls["OBJET"].objects.link(o)
    item.name = "ITM_" + item_id
    cartes = os.path.join(ITEMS, zone, "cartes", "v52_%s_" % item_id)
    nt = item.data.materials[0].node_tree
    b = [n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"][0]
    tex = [n for n in nt.nodes if n.type == "TEX_IMAGE"][0]
    if os.path.exists(cartes + "color.png"):
        tex.image = bpy.data.images.load(cartes + "color.png")
    hs = nt.nodes.new("ShaderNodeHueSaturation")
    hs.inputs["Saturation"].default_value = 1.15
    hs.inputs["Value"].default_value = 1.1
    nt.links.new(tex.outputs["Color"], hs.inputs["Color"])
    nt.links.new(hs.outputs["Color"], b.inputs["Base Color"])
    nt.links.new(hs.outputs["Color"], b.inputs["Emission Color"])
    b.inputs["Emission Strength"].default_value = 0.35
    for carte, entree in (("metallic", "Metallic"), ("roughness", "Roughness")):
        if os.path.exists(cartes + carte + ".png"):
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(cartes + carte + ".png")
            t.image.colorspace_settings.name = "Non-Color"
            nt.links.new(t.outputs["Color"], b.inputs[entree])
    b.inputs["Coat Weight"].default_value = 0.3
    add_rim(item.data.materials[0], GLOW, 2.8, power=2.6)
    lo, hi = bbox_local(item)
    s = ITEM_H / (hi.z - lo.z)
    base_local = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
    center_local = (lo + hi) / 2

    # --- 2. Caméra (les yeux du voleur, dans l'allée) et objet posé au bord du rayon ---
    cam_d = bpy.data.cameras.new("CAM_Miniature")
    cam_d.lens = CAD["lens"]
    cam_d.sensor_width = 36
    cam_d.sensor_fit = "HORIZONTAL"
    CAM = new_obj("CAM_Miniature", cam_d, sc.collection)
    sc.camera = CAM
    cam_loc = Vector(CAD["cam"])
    CAM.location = cam_loc
    F_PX = cam_d.lens / cam_d.sensor_width * RES_X
    # face avant (-Y) vers la caméra ; le haut bascule vers elle (on le tire du rayon) ; bas sur la planche
    it3 = ITEM_XY.to_3d()
    face_yaw = math.atan2(-(cam_loc - it3).x, (cam_loc - it3).y) + math.pi
    Rm = Euler((0, 0, face_yaw), "XYZ").to_matrix() @ Euler((math.radians(ITEM_TILT), math.radians(-7), 0),
                                                              "XYZ").to_matrix()
    item.matrix_world = (Matrix.Translation(Vector((ITEM_XY.x, ITEM_XY.y, SHELF_TOP + 0.06))) @ Rm.to_4x4()
                         @ Matrix.Diagonal((s, s, s, 1)) @ Matrix.Translation(-base_local))
    bpy.context.view_layer.update()
    ic = item.matrix_world @ center_local  # centre de l'objet (monde)

    # --- 4. Le vigile (Guard_Z1) assis, endormi ---
    gd = load_objects(GUARD_BLEND, lambda n: n not in ("Cam", "Ground", "__RigMeta"))
    garm = gd["Rig_Guard"]
    for o in gd.values():
        colls["VIGILE"].objects.link(o)
    reset_pose(garm)
    if "HumanoidRootPart" in gd:
        bpy.data.objects.remove(gd.pop("HumanoidRootPart"))
    head = gd["Head"]
    # visage endormi : yeux fermés en arc, bouche entrouverte (pas de « zzZ », pas de texte)
    for n in [k for k in gd if k.startswith("Guard_Z1_Face")]:
        bpy.data.objects.remove(gd.pop(n))
    m_face = principled("M_Visage", "1A1414", rough=0.5)
    m_bouche = principled("M_Bouche", "5A1626", rough=0.5)
    hinv = head.matrix_world.inverted()
    yf = 0.582
    face_objs = []
    arc = [(-0.15, 0.03), (-0.09, -0.035), (0.0, -0.06), (0.09, -0.035), (0.15, 0.03),
           (0.15, 0.085), (0.09, 0.02), (0.0, -0.002), (-0.09, 0.02), (-0.15, 0.085)]
    for sx in (-1, 1):
        o = poly("Vigile_OeilFerme_%d" % (sx + 1), arc, -0.03, m_face, colls["VIGILE"])
        o.location = (0.19 * sx, yf + 0.03, 4.96)
        face_objs.append(o)
    mouth = cyl("Vigile_Bouche", 0.085, 0.03, (0.04, yf + 0.012, 4.64), m_bouche, colls["VIGILE"], sides=10,
                rot=(90, 0, 0))
    mouth.scale = (1.15, 1.3, 1.0)
    face_objs.append(mouth)
    for o in face_objs:
        o.parent = head
        o.matrix_parent_inverse = hinv
    if OPT["gilet"] == "0":
        for n in [k for k in gd if k.startswith("ACC_Z1_Gilet")]:
            bpy.data.objects.remove(gd.pop(n))
    convert_rig_materials(list(gd.values()) + face_objs)
    g3 = GUARD_XY.to_3d()
    gyaw = math.atan2(-(cam_loc - g3).x, (cam_loc - g3).y) + math.radians(GUARD_TURN)
    garm.location = g3
    garm.rotation_euler = (0, 0, gyaw)
    # pose assise et affalée : buste en arrière, tête tombée sur l'épaule, jambes lancées, café qui penche
    gspec = {
        "LowerTorso": (eul(14, 5, 0), "rel"),
        "UpperTorso": (eul(10, 12, -6), "rel"),
        "Head": (eul(20, 40, 10), "rel"),
        "RightUpperLeg": (eul(0, 0, -11) @ eul(78), "abs"),
        "LeftUpperLeg": (eul(0, 0, 9) @ eul(80), "abs"),
        "RightLowerLeg": (eul(0, 0, -14) @ eul(38), "abs"),
        "LeftLowerLeg": (eul(0, 0, 14) @ eul(30), "abs"),
        "RightFoot": (eul(0, 0, -16) @ eul(-12), "abs"),
        "LeftFoot": (eul(0, 0, 16) @ eul(-12), "abs"),
        # bras ballants le long de la chaise ; le café penche dans la main gauche
        "RightUpperArm": (eul(-8, -14, 0), "abs"),
        "RightLowerArm": (eul(-4, -8, 0), "abs"),
        "RightHand": (eul(6, -6, 0), "abs"),
        "LeftUpperArm": (eul(-6, 15, 0), "abs"),
        "LeftLowerArm": (eul(-2, 9, 0), "abs"),
        "LeftHand": (eul(-10, 48, 0), "abs"),
    }
    T = fk(garm, gspec)
    feet_z = min((T[n] @ garm.data.bones[n].head_local).z for n in ("RightFoot", "LeftFoot")) - 0.26
    T = fk(garm, gspec, root_t=Vector((0, 0.1, -feet_z)))
    apply_pose(garm, T)
    gM = garm.matrix_world.copy()
    hip = gM @ T["LowerTorso"] @ garm.data.bones["LowerTorso"].head_local
    gfwd = Euler((0, 0, gyaw), "XYZ").to_matrix() @ Vector((0, 1, 0))
    m_chair = principled("M_Chaise", "37456B", rough=0.45, coat=0.2)
    m_chair2 = principled("M_Chaise_Pied", "1F2638", rough=0.4)
    seat_top = hip.z - 0.46
    seat_xy = Vector((hip.x, hip.y, 0)) + gfwd * 0.35
    chair = [box("Chaise_Assise", (2.1, 2.0, 0.28), (seat_xy.x, seat_xy.y, seat_top - 0.14), m_chair,
                 colls["DECOR"], bevel=0.1, rot=(0, 0, math.degrees(gyaw)))]
    ut = gM @ T["UpperTorso"]
    back_dir = (ut.to_3x3() @ Vector((0, -1, 0))).normalized()
    up_dir = (ut.to_3x3() @ Vector((0, 0, 1))).normalized()
    ut_c = ut @ garm.data.bones["UpperTorso"].head_local
    bk = box("Chaise_Dossier", (2.1, 0.26, 2.3), ut_c + back_dir * 0.66 + up_dir * 0.55, m_chair, colls["DECOR"],
             bevel=0.1)
    e = ut.to_3x3().to_euler("ZXY")
    bk.rotation_mode = "ZXY"
    bk.rotation_euler = (e.x, 0, e.z)
    chair.append(bk)
    for i in range(5):
        a = gyaw + i * 2 * math.pi / 5
        d = Vector((math.cos(a), math.sin(a), 0))
        chair.append(box("Chaise_Branche_%d" % i, (1.05, 0.18, 0.14), seat_xy + d * 0.52 + Vector((0, 0, 0.14)),
                         m_chair2, colls["DECOR"], bevel=0.04, rot=(0, 0, math.degrees(a))))
    chair.append(cyl("Chaise_Pied", 0.13, max(seat_top - 0.5, 0.1), (seat_xy.x, seat_xy.y, (seat_top - 0.28) / 2 + 0.2),
                     m_chair2, colls["DECOR"], sides=8))

    # --- 5. Visée : l'objet et la tête du vigile aux places voulues de l'image (coin haut droit libre) ---
    bpy.context.view_layer.update()
    ghead = head.matrix_world.translation.copy()
    yaw_c, pitch_c, lens_c = aim_camera(cam_loc, [(ic, CAD["objet_xy"], 1.0), (ghead, CAD["vigile_xy"], 1.0)],
                                        CAD["lens"])
    fwd_c = Vector((-math.sin(yaw_c) * math.cos(pitch_c), math.cos(yaw_c) * math.cos(pitch_c), math.sin(pitch_c)))
    CAM.rotation_euler = fwd_c.to_track_quat("-Z", "Y").to_euler()
    cam_d.lens = lens_c
    F_PX = cam_d.lens / cam_d.sensor_width * RES_X
    print("CAMERA lacet %.1f, tangage %.1f, focale %.1f mm" % (math.degrees(yaw_c), math.degrees(pitch_c), lens_c))
    bpy.context.view_layer.update()

    # --- 5 bis. Bras et mains R15 du voleur (Player_Animations.blend), qui entrent par le bas de l'image ---
    P_ARMS = ["LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand"]
    pl = load_objects(PLAYER_BLEND, lambda n: n in P_ARMS)
    for o in pl.values():
        colls["MAINS"].objects.link(o)
        o.constraints.clear()
        o.parent = None
    cm = CAM.matrix_world.to_3x3()
    c_right, c_up, c_fwd = cm @ Vector((1, 0, 0)), cm @ Vector((0, 1, 0)), cm @ Vector((0, 0, -1))
    Mi = item.matrix_world

    def half_width(zf, band=0.05):
        """Demi-largeur de l'objet (vers la droite de l'image) à la hauteur zf, mesurée sur le maillage."""
        z0 = lo.z + zf * (hi.z - lo.z)
        dz = band * (hi.z - lo.z)
        xs = sorted(abs(v.co.x - center_local.x) for v in item.data.vertices if abs(v.co.z - z0) < dz)
        return (xs[int(len(xs) * 0.95)] if xs else (hi.x - lo.x) / 2) * s

    def at(zf):
        return Mi @ Vector((center_local.x, center_local.y, lo.z + zf * (hi.z - lo.z)))
    # main gauche : serrée sur le col, paume contre lui ; main droite : sur le bord droit du sac, de trois
    # quarts (on voit le dos de la main sans cacher le « $ »)
    hw3 = half_width(0.3)
    hands = {
        "Left": (at(CAD["col"]) - c_right * (half_width(CAD["col"]) + 0.12) - c_fwd * 0.05, c_right,
                 CAD["epaule_g"]),
        "Right": (at(0.24) + c_right * (hw3 * 1.02) - c_fwd * (hw3 * 0.3),
                  (c_fwd * 0.6 - c_right * 0.8).normalized(), CAD["epaule_d"]),
    }
    STRETCH = 3.0  # le haut du bras (hors champ) est allongé pour sortir du cadre
    elbows = {}
    for side, (H, palm, sh) in hands.items():
        S_v = ic + c_right * sh[0] + c_up * sh[1] - c_fwd * sh[2]
        a = (H - S_v).normalized()  # de l'épaule vers la main
        y = (palm - a * palm.dot(a)).normalized()
        z = -a
        R = Matrix((y.cross(z), y, z)).transposed().to_4x4()
        wrist = H - a * 0.132
        elbow = wrist - a * 0.806
        pl[side + "Hand"].matrix_world = Matrix.Translation(H) @ R
        pl[side + "LowerArm"].matrix_world = Matrix.Translation(elbow + a * 0.274) @ R
        pl[side + "UpperArm"].matrix_world = (Matrix.Translation(elbow + a * (0.265 - 0.621 * STRETCH)) @ R
                                               @ Matrix.Diagonal((1, 1, STRETCH, 1)))
        elbows[side] = elbow + a * (0.265 - 1.242 * STRETCH)  # bout du bras : doit rester hors champ
    m_skin = principled("M_Voleur_Peau", "F0C49C", rough=0.38, coat=0.25)
    add_rim(m_skin, "FFE7A8", 1.2)
    m_manche = stripes_material()
    for n, o in pl.items():
        o.data.materials.clear()
        o.data.materials.append(m_skin if n.endswith("Hand") else m_manche)
    bpy.context.view_layer.update()
    from bpy_extras.object_utils import world_to_camera_view
    for side, p in elbows.items():
        v = world_to_camera_view(sc, CAM, p)
        print("EPAULE %s : x %.2f, y %.2f (hors champ si y > 1 ou x hors de 0-1)" % (side, v.x, 1 - v.y))

    # --- 6. Décor : supérette de la zone 1 ---
    D = colls["DECOR"]
    M = {
        "cadre": principled("M_Rayon_Cadre", "E9EEF7", rough=0.35),
        "fond": principled("M_Rayon_Fond", "9FBFFF", rough=0.4),
        "planche": principled("M_Rayon_Planche", "DCE3EE", rough=0.3),
        "prix": principled("M_Rayon_Prix", "FFD23F", rough=0.35),
        "toit": principled("M_Rayon_Toit", "2CC56F", rough=0.35, coat=0.2),
        "mur": principled("M_Mur", "A9C4FA", rough=0.5),
        "mur_fond": principled("M_Mur_Fond", "E596C8", rough=0.5),
        "plinthe": principled("M_Plinthe", "8FA9E0", rough=0.4),
        "plafond": principled("M_Plafond", "F4F7FC", rough=0.6),
        "neon": principled("M_Neon", "FFFFFF", rough=0.5, emit=2.5),
        "comptoir": principled("M_Comptoir", "E8415A", rough=0.35, coat=0.3),
        "comptoir_top": principled("M_Comptoir_Dessus", "F5F7FB", rough=0.3),
        "caisse": principled("M_Caisse", "2A2F3D", rough=0.35),
        "ecran": principled("M_Ecran", "6FE3FF", rough=0.3, emit=1.5),
        "etiquette": principled("M_Etiquette", "E8EEF8", rough=0.4),
    }
    m_sol = bpy.data.materials.new("M_Sol")
    nt = m_sol.node_tree
    bb = nt.nodes.get("Principled BSDF")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    ck = nt.nodes.new("ShaderNodeTexChecker")
    ck.inputs["Scale"].default_value = 0.25
    ck.inputs["Color1"].default_value = lin("DDE5F3")
    ck.inputs["Color2"].default_value = lin("C2CEE6")
    nt.links.new(tc.outputs["Object"], ck.inputs["Vector"])
    nt.links.new(ck.outputs["Color"], bb.inputs["Base Color"])
    bb.inputs["Roughness"].default_value = 0.2
    box("Sol", (16, 40, 0.2), (0, 7, -0.1), m_sol, D, bevel=0)
    box("Plafond", (16, 40, 0.3), (0, 7, 10.15), M["plafond"], D, bevel=0)
    for x in (-1.6, 1.6):
        box("Neon_%+.0f" % x, (0.45, 30, 0.12), (x, 6, 9.95), M["neon"], D, bevel=0.03)
    box("Mur_Gauche", (0.3, 40, 10), (-7.6, 7, 5), M["mur"], D, bevel=0)
    box("Mur_Droit", (0.3, 40, 10), (7.6, 7, 5), M["mur"], D, bevel=0)
    box("Mur_Fond", (16, 0.3, 10), (0, 16.5, 5), M["mur_fond"], D, bevel=0)
    box("Mur_Fond_Plinthe", (16, 0.4, 0.8), (0, 16.3, 0.4), M["plinthe"], D, bevel=0.05)
    box("Mur_Arriere", (16, 0.3, 10), (0, -14, 5), M["mur"], D, bevel=0)
    for i, (x, col) in enumerate(((-4.6, "B9D3FF"), (0.0, "9FE3E0"), (4.6, "B9D3FF"))):
        box("Mur_Fond_Panneau_%d" % i, (3.6, 0.12, 2.2), (x, 16.3, 6.6), principled("M_Panneau_%d" % i, col, 0.5),
            D, bevel=0.08)

    pal = ["3D7BFF", "22B8D6", "8B5CF6", "FF6FB0", "3CC27A"]  # tons froids : rien ne rivalise avec l'or

    def gondola(name, x_front, side, y0, y1, boards, item_gap=None):
        """Rayon mural ; side = -1 : à gauche de l'allée (face vers +X), +1 : à droite."""
        depth = 2.2
        xc = x_front + side * depth / 2
        x_back = x_front + side * depth
        L = y1 - y0
        yc = (y0 + y1) / 2
        box(name + "_Fond", (0.25, L, 7.2), (x_back - side * 0.125, yc, 3.6), M["fond"], D, bevel=0.04)
        box(name + "_Socle", (depth, L, 0.45), (xc, yc, 0.225), M["cadre"], D, bevel=0.06)
        for yy in (y0, y1):
            box(name + "_Joue_%.0f" % yy, (depth + 0.1, 0.3, 7.4), (xc, yy, 3.7), M["cadre"], D, bevel=0.1)
        box(name + "_Toit", (depth + 0.3, L + 0.4, 0.55), (xc, yc, 7.55), M["toit"], D, bevel=0.12)
        box(name + "_Toit_Bande", (depth + 0.32, L + 0.42, 0.12), (xc, yc, 7.3), M["cadre"], D, bevel=0.03)
        for z in boards:
            box(name + "_Planche_%.1f" % z, (depth, L, 0.14), (xc, yc, z - 0.07), M["planche"], D, bevel=0.03)
            box(name + "_Prix_%.1f" % z, (0.08, L, 0.26), (x_front, yc, z - 0.1), M["prix"], D, bevel=0.02)
            y = y0 + 0.35
            nxt = min([bz for bz in boards if bz > z] + [7.2])
            hmax = min(1.35, nxt - z - 0.25)
            while y < y1 - 0.5:
                w = rng.uniform(0.55, 0.95)
                if item_gap and abs(z - item_gap[0]) < 0.01 and item_gap[1] - 1.55 < y + w and y < item_gap[1] + 1.45:
                    y += w + 0.12
                    continue
                h = rng.uniform(0.55, hmax)
                dpt = rng.uniform(0.7, 1.4)
                col = pal[rng.randrange(len(pal))]
                mcol = principled("M_Produit_" + col, col, rough=0.35, coat=0.3)
                if rng.random() < 0.3 and w < 0.8:
                    for k in range(max(1, int(dpt // (w * 0.95)))):
                        cyl(name + "_Canette", w * 0.42, h * 0.8,
                            (x_front + side * (0.2 + w * 0.45 + k * w * 0.95), y + w / 2, z + h * 0.4), mcol, D,
                            sides=8, bevel=0.03)
                else:
                    box(name + "_Boite", (dpt, w, h), (x_front + side * (0.2 + dpt / 2), y + w / 2, z + h / 2), mcol,
                        D, bevel=0.05)
                    box(name + "_Boite_Etiquette", (0.04, w * 0.7, h * 0.36),
                        (x_front + side * 0.18, y + w / 2, z + h * 0.55), M["etiquette"], D, bevel=0.0)
                y += w + 0.12

    boards = [0.45, 1.6, SHELF_TOP, 5.15, 6.35]
    gondola("RayonG", SHELF_FRONT_X, -1, -12, 9.5, boards, item_gap=(SHELF_TOP, ITEM_XY.y))
    gondola("RayonD", 3.4, 1, -12, 9.5, boards)
    box("Comptoir", (3.0, 3.6, 2.9), (4.4, 12.4, 1.45), M["comptoir"], D, bevel=0.14)
    box("Comptoir_Dessus", (3.3, 3.9, 0.22), (4.4, 12.4, 3.0), M["comptoir_top"], D, bevel=0.07)
    box("Caisse_Socle", (1.3, 1.2, 0.5), (4.4, 12.1, 3.36), M["caisse"], D, bevel=0.08)
    box("Caisse_Ecran", (1.1, 0.12, 0.8), (4.4, 11.8, 4.0), M["ecran"], D, bevel=0.03, rot=(-18, 0, -25))

    # --- 7. Pièces qui tombent du sac (le geste du vol) ---
    view = (ic - cam_loc).normalized()
    cam_right = CAM.matrix_world.to_3x3() @ Vector((1, 0, 0))
    m_or = principled("M_Piece", "FFC21A", rough=0.22, metal=1.0, emit=0.25)
    coins = []
    for k, (dx, dz, rx, ry) in enumerate(((0.45, -0.45, 70, 20), (-0.3, -1.05, 30, -40), (0.75, -1.5, 110, 15))):
        coins.append(cyl("Piece_%d" % k, 0.2, 0.06,
                         ic + cam_right * dx + Vector((0, 0, -ITEM_H * 0.5 + dz)) - view * 0.6,
                         m_or, colls["OBJET"], sides=14, rot=(rx, ry, 0), bevel=0.015))

    # --- 8. Lumières ---
    L = colls["LUMIERES"]

    def light(name, kind, loc, energy, col="FFFFFF", size=1.0, aim=None, size_y=None):
        ld = bpy.data.lights.new(name, kind)
        ld.energy = energy
        ld.color = lin(col)[:3]
        if kind == "AREA":
            ld.shape = "RECTANGLE"
            ld.size = size
            ld.size_y = size_y or size
        else:
            ld.shadow_soft_size = size
        o = new_obj(name, ld, L)
        o.location = loc
        if aim is not None:
            o.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        o.visible_camera = False
        return o

    light("L_Plafond", "AREA", (0, 4, 9.6), 700, "FFFFFF", size=9, size_y=30, aim=(0, 4, 0))
    light("L_Cle", "AREA", tuple(ic + Vector((2.6, -3.8, 3.6))), 260, "FFF1DC", size=3, aim=tuple(ic))
    light("L_Or_Contour", "AREA", tuple(ic + view * 1.3 + Vector((0, 0, 0.8))), 450, GLOW, size=1.6,
          aim=tuple(ic - view * 2))
    light("L_Or_Rayon", "POINT", tuple(ic + view * 1.0), 160, GLOW, size=0.5)
    light("L_Mains", "AREA", tuple(cam_loc + Vector((0, 0, 1.2))), 25, "FFF6EA", size=2, aim=tuple(ic))
    light("L_Vigile_Contour", "AREA", tuple(ghead + Vector((-1.2, 3.2, 2.6))), 380, "CDEBFF", size=3,
          aim=tuple(ghead))
    light("L_Vigile_Face", "AREA", tuple(ghead + (cam_loc - ghead).normalized() * 4 + Vector((1.5, 0, 1.5))), 160,
          "FFF4E8", size=3, aim=tuple(ghead))
    w = bpy.data.worlds.new("Monde")
    sc.world = w
    bg = w.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = lin("DCE6FF")
    bg.inputs["Strength"].default_value = 0.22

    # --- 9. Contours (épaisseur constante à l'écran, en pixels du rendu) ---
    bpy.context.view_layer.update()
    k = RES_X / 1920
    add_outline(item, 8 * k, even=False)
    for o in pl.values():
        add_outline(o, 9 * k)
    for o in coins:
        add_outline(o, 5 * k)
    for o in gd.values():
        add_outline(o, 7 * k, min_size=0.35)
    for o in chair:
        add_outline(o, 4 * k)
    print_framing(sc, item, gd, pl)

    # --- 10. Rendu ---
    setup_render(sc)
    setup_view_layers(sc)
    if OPT["blend"] == "1" and not PFX:
        bpy.ops.file.pack_all()
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "scene_vigile_dort.blend"), compress=True,
                                    relative_remap=False)
    if OPT["rendu"] == "tout":
        render_all(sc)


def project(cam_loc, yaw, pitch, lens, p):
    f = Vector((-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch)))
    r = f.cross(Vector((0, 0, 1))).normalized()
    u = r.cross(f)
    v = p - cam_loc
    z = v.dot(f)
    th = 18.0 / lens
    tv = th * RES_Y / RES_X
    return (1 + v.dot(r) / z / th) / 2, (1 - v.dot(u) / z / tv) / 2


def aim_camera(cam_loc, targets, lens0):
    """Lacet, tangage et focale qui placent chaque point (monde) à sa place (fractions de l'image)."""
    mid = sum((p for p, _, _ in targets), Vector()) / len(targets) - cam_loc
    x = [math.atan2(-mid.x, mid.y), math.atan2(mid.z, mid.xy.length), lens0]

    def cost(q):
        c = 0.0
        for p, (fx, fy), wgt in targets:
            px, py = project(cam_loc, q[0], q[1], q[2], p)
            c += wgt * ((px - fx) ** 2 + (py - fy) ** 2)
        return c + 0.00002 * (q[2] - lens0) ** 2
    best = cost(x)
    steps = [math.radians(4), math.radians(4), 3.0]
    while max(steps[0], steps[1]) > 1e-4:
        moved = False
        for i in range(3):
            for sgn in (1, -1):
                q = list(x)
                q[i] += sgn * steps[i]
                if not 14 <= q[2] <= 40:
                    continue
                c = cost(q)
                if c < best:
                    best, x, moved = c, q, True
        if not moved:
            steps = [s * 0.5 for s in steps]
    return x[0], x[1], x[2]


def print_framing(sc, item, gd, pl):
    from bpy_extras.object_utils import world_to_camera_view

    def bbox(objs):
        xs, ys = [], []
        for o in objs:
            if o.type != "MESH":
                continue
            for c in o.bound_box:
                v = world_to_camera_view(sc, CAM, o.matrix_world @ Vector(c))
                xs.append(int(v.x * RES_X))
                ys.append(int((1 - v.y) * RES_Y))
        return min(xs), min(ys), max(xs), max(ys)
    print("CADRAGE objet (x0, y0, x1, y1)", bbox([item]))
    print("CADRAGE vigile", bbox(list(gd.values())))
    print("CADRAGE tete vigile", bbox([gd["Head"]]))
    print("CADRAGE mains", bbox([pl["RightHand"], pl["LeftHand"]]))


def setup_render(sc):
    sc.render.engine = "CYCLES"
    try:
        prefs = bpy.context.preferences.addons["cycles"].preferences
        prefs.compute_device_type = "OPTIX"
        prefs.refresh_devices()
        for d in prefs.devices:
            d.use = True
        sc.cycles.device = "GPU"
    except Exception as e:  # pas de carte graphique : processeur
        print("GPU indisponible :", e)
    sc.cycles.samples = int(OPT["samples"])
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 6
    sc.cycles.caustics_reflective = False
    sc.cycles.caustics_refractive = False
    sc.cycles.sample_clamp_indirect = 8
    sc.render.resolution_x = RES_X
    sc.render.resolution_y = RES_Y
    sc.render.resolution_percentage = 100
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"


# passe : (visibles, indirect seulement : ombres et reflets gardés, découpe : trou dans la passe)
PASSES = {
    "decor": (["DECOR"], ["VIGILE", "MAINS", "OBJET"], []),
    "vigile": (["VIGILE"], [], ["DECOR", "MAINS", "OBJET"]),
    "mains_objet": (["MAINS", "OBJET"], ["DECOR", "VIGILE"], []),
    "masque_objet": (["OBJET"], [], ["MAINS"]),
}


def setup_view_layers(sc):
    sc.view_layers[0].name = "decor"
    for name in PASSES:
        if name not in sc.view_layers:
            sc.view_layers.new(name)
    for name, (vis, ind, hold) in PASSES.items():
        vl = sc.view_layers[name]
        for lc in vl.layer_collection.children:
            n = lc.name
            lc.exclude = n not in vis + ind + hold + ["LUMIERES"]
            lc.holdout = n in hold
            lc.indirect_only = n in ind
    sc.view_layers["masque_objet"].samples = 8


def render_all(sc):
    files = {}
    for name in PASSES:
        for vl in sc.view_layers:
            vl.use = vl.name == name
        path = os.path.join(OUT, PFX + "passe_%s.png" % name)
        sc.render.filepath = path
        bpy.ops.render.render(write_still=True, layer=name)
        files[name] = path
        print("RENDU", name, path)
    finish(files)


# --- Finition : lueur de rareté (2D), empilement, éclat, contrôle ------------------------------
def load_np(path):
    im = bpy.data.images.load(path, check_existing=False)
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1]  # rangée 0 = haut
    bpy.data.images.remove(im)
    return a


def save_np(arr, path):
    h, w = arr.shape[:2]
    im = bpy.data.images.new("tmp_out", w, h, alpha=True)
    im.pixels[:] = np.clip(arr[::-1], 0, 1).astype(np.float32).ravel()
    im.filepath_raw = path
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)


def blur(a, r):
    """Flou gaussien approché : 3 passes de boîte (sommes cumulées) sur les deux axes de l'image."""
    r = max(1, int(r))
    out = a
    for _ in range(3):
        for ax in (0, 1):
            pad = [(0, 0)] * out.ndim
            pad[ax] = (r + 1, r)
            c = np.cumsum(np.pad(out, pad, mode="edge"), axis=ax)
            n = out.shape[ax]
            out = (np.take(c, np.arange(2 * r + 1, 2 * r + 1 + n), axis=ax)
                   - np.take(c, np.arange(0, n), axis=ax)) / (2 * r + 1)
    return out


def over(bg, fg):
    a = fg[..., 3:4]
    rgb = fg[..., :3] * a + bg[..., :3] * (1 - a)
    alpha = a + bg[..., 3:4] * (1 - a)
    return np.concatenate([rgb, alpha], axis=2)


def glow_layer(mask):
    """Halo, rayons et étincelles de la rareté, autour de l'objet (couleur de prompt_miniatures.md)."""
    h, w = mask.shape
    ys, xs = np.nonzero(mask > 0.5)
    cy, cx = ys.mean(), xs.mean()
    rad = 0.5 * math.hypot(xs.max() - xs.min(), ys.max() - ys.min())
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx, dy = xx - cx, yy - cy
    r = np.sqrt(dx * dx + dy * dy) / rad
    halo = blur(mask[..., None], rad * 0.07)[..., 0] * 1.4 + blur(mask[..., None], rad * 0.28)[..., 0] * 1.0
    ang = np.arctan2(dy, dx)
    spikes = np.abs(np.sin(ang * 6 + 0.4)) ** 18 + 0.6 * np.abs(np.sin(ang * 6 + 0.4 + math.pi / 12)) ** 40
    rays = spikes * np.clip(1.8 - r, 0, 1) ** 1.2 * np.clip(r - 0.3, 0, 1) * 1.3
    soft = np.clip(1.25 - r, 0, 1) ** 2 * 0.22
    inten = np.clip(halo + rays + soft, 0, 1)
    stars = np.zeros_like(r)
    for (u, v, sz) in ((-0.95, -0.72, 0.30), (0.92, -0.95, 0.24), (1.08, 0.18, 0.18), (-1.1, 0.35, 0.16),
                       (0.2, -1.2, 0.2)):
        sx, sy, L = cx + u * rad * 0.82, cy + v * rad * 0.72, sz * rad
        ax, ay = np.abs(xx - sx), np.abs(yy - sy)
        st = np.exp(-ax / (L * 0.07)) * np.exp(-ay / (L * 0.55)) + np.exp(-ay / (L * 0.07)) * np.exp(-ax / (L * 0.55))
        st += np.exp(-np.sqrt(ax * ax + ay * ay) / (L * 0.12)) * 0.8
        stars = np.maximum(stars, st)
    col = np.array(srgb(GLOW), dtype=np.float32)
    white = np.array(srgb("FFF7D6"), dtype=np.float32)
    rgb = np.ones((h, w, 3), np.float32) * col
    rgb = rgb * (1 - np.clip(stars, 0, 1)[..., None]) + white * np.clip(stars, 0, 1)[..., None]
    core = np.clip(blur(mask[..., None], rad * 0.05)[..., 0] * 1.5, 0, 1)[..., None]
    rgb = rgb * (1 - core * 0.5) + white * core * 0.5
    a = np.clip(np.maximum(inten, stars), 0, 1)
    return np.concatenate([rgb, a[..., None]], axis=2)


DECOR_GAIN = 0.86


def finish(files):
    dec = load_np(files["decor"])
    dec[..., 3] = 1.0
    dec[..., :3] *= DECOR_GAIN  # décor un peu baissé : l'objet reste le point le plus clair
    vig = load_np(files["vigile"])
    mo = load_np(files["mains_objet"])
    mask = load_np(files["masque_objet"])[..., 3]
    glow = glow_layer(mask)
    save_np(glow, os.path.join(OUT, PFX + "passe_lueur.png"))
    img = over(over(over(dec, glow), vig), mo)
    # éclat (bloom) : seulement les points très clairs autour de l'objet
    zone = np.clip(blur(np.maximum(mask, glow[..., 3])[..., None], RES_X / 160)[..., 0] * 1.6, 0, 1)
    rgb = img[..., :3]
    src = np.clip(rgb.max(axis=2) - 0.8, 0, None)[..., None] * rgb * zone[..., None]
    bloom = blur(src, RES_X / 110) * 1.0 + blur(src, RES_X / 35) * 0.8
    rgb = 1 - (1 - rgb) * (1 - np.clip(bloom, 0, 1))  # superposition « écran »
    # vignettage doux : les bords foncent un peu, l'œil va au centre
    yy, xx = np.mgrid[0:RES_Y, 0:RES_X].astype(np.float32)
    d = np.sqrt(((xx - RES_X * 0.5) / (RES_X * 0.5)) ** 2 + ((yy - RES_Y * 0.5) / (RES_Y * 0.5)) ** 2)
    rgb = rgb * (1 - 0.22 * np.clip(d - 0.55, 0, 1) ** 1.5)[..., None]
    res = np.concatenate([rgb, np.ones_like(rgb[..., :1])], axis=2)
    brut = os.path.join(OUT, PFX + "brut_%dx%d.png" % (RES_X, RES_Y))
    save_np(res, brut)
    k = RES_X // 320
    small = res[:180 * k, :320 * k].reshape(180, k, 320, k, 4).mean(axis=(1, 3))
    save_np(small, os.path.join(OUT, PFX + "controle_320x180.png"))
    print("BRUT", brut)


main()
