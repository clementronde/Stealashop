"""Aperçu schématique de la Fortune Vault (intacte, puis cassée avec les caisses visibles).
Mesures lues dans le DEV (ENV_Event_FortuneVault) ; repère Roblox converti : B = (x, -z, y), 1 stud = 1 unité.
Usage : blender -b --factory-startup --python fv_apercu.py -- <dossier_sortie>
"""
import bpy, math, random, sys
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1]
random.seed(13)

def rb(x, y, z):
    return Vector((x, -z, y))

def lin(c):
    return tuple((v / 255.0) ** 2.2 for v in c)

MATS = {}
def mat(name, rgb, metal=0.0, rough=0.6, emit=0.0):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*lin(rgb), 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*lin(rgb), 1)
        b.inputs["Emission Strength"].default_value = emit
    MATS[name] = m
    return m

STONE = lambda: mat("stone", (118, 126, 136), 0, 0.8)
DARK = lambda: mat("dark", (66, 72, 82), 0.3, 0.6)
STEEL = lambda: mat("steel", (176, 183, 192), 0.55, 0.45)
GOLD = lambda: mat("gold", (212, 172, 60), 0.9, 0.3)
FLOOR = lambda: mat("floor", (56, 60, 68), 0.1, 0.4)
STREET = lambda: mat("street", (92, 96, 104), 0, 0.9)

def box(name, c, s, m, rot=None):
    """c = centre Roblox, s = taille Roblox (x, y, z)."""
    bpy.ops.mesh.primitive_cube_add(size=1, location=rb(*c))
    o = bpy.context.object
    o.name = name
    o.scale = (s[0], s[2], s[1])
    if rot:
        o.rotation_euler = rot
    o.data.materials.append(m)
    return o

def clear():
    MATS.clear()
    bpy.ops.wm.read_factory_settings(use_empty=True)

# nom, x0, x1, y0, y1, zc, épaisseur, matière, côté (-1 gauche, 1 droite), temps (1 porte et roue, 2 pans) : voir fortune_vault_casse.luau
SHARDS = [
    ("Shard_01", -8.0, -1.5, 0.45, 6.2, -10.9, 1.4, "steel", -1, 1),
    ("Shard_02", -1.5, 8.0, 0.45, 6.2, -10.9, 1.4, "steel", 1, 1),
    ("Shard_03", -8.0, 2.5, 6.2, 13.45, -10.9, 1.4, "steel", -1, 1),
    ("Shard_04", 2.5, 8.0, 6.2, 13.45, -10.9, 1.4, "steel", 1, 1),
    ("Shard_05", None, None, None, None, None, None, "hub", 1, 1),
    ("Shard_06", None, None, None, None, None, None, "spoke", -1, 1),
    ("Shard_07", None, None, None, None, None, None, "spoke", 1, 1),
    ("Shard_08", None, None, None, None, None, None, "spoke", -1, 1),
    ("Shard_09", -16.8, -12.0, 0.45, 6.6, -10.4, 1.2, "stone", -1, 2),
    ("Shard_10", -12.0, -8.0, 0.45, 6.6, -10.4, 1.2, "stone", -1, 2),
    ("Shard_11", -16.8, -13.3, 6.6, 19.0, -10.4, 1.2, "stone", -1, 2),
    ("Shard_12", -13.3, -8.0, 6.6, 19.0, -10.4, 1.2, "stone", -1, 2),
    ("Shard_13", 8.0, 11.6, 0.45, 7.4, -10.4, 1.2, "stone", 1, 2),
    ("Shard_14", 11.6, 16.8, 0.45, 7.4, -10.4, 1.2, "stone", 1, 2),
    ("Shard_15", 8.0, 13.0, 7.4, 19.0, -10.4, 1.2, "stone", 1, 2),
    ("Shard_16", 13.0, 16.8, 7.4, 19.0, -10.4, 1.2, "stone", 1, 2),
]
CLEAR = 8.0  # largeur libre devant l'ouverture

def body(broken, roof=True):
    box("Street", (0, -0.5, -30), (140, 1, 120), STREET())
    box("Floor", (0, 0.225, 0), (36, 0.45, 22), FLOOR())
    box("Wall_L", (-17.4, 9.725, 0), (1.2, 18.55, 22), STONE())
    box("Wall_R", (17.4, 9.725, 0), (1.2, 18.55, 22), STONE())
    box("Wall_Back", (0, 9.725, 10.4), (33.6, 18.55, 1.2), STONE())
    if roof:
        box("Roof", (0, 19.6, 0), (36.8, 1.2, 22.8), DARK())
        box("GoldBand", (0, 18.85, 0), (37, 0.5, 23.2), GOLD())
    box("Front_Top", (0, 16.225, -10.4), (16, 5.55, 1.2), STONE())
    box("Jamb_L", (-8.8, 7.525, -10.8), (1.6, 14.15, 2), DARK())
    box("Jamb_R", (8.8, 7.525, -10.8), (1.6, 14.15, 2), DARK())
    box("Lintel", (0, 14.02, -10.79), (19.2, 1.14, 1.96), DARK())  # 0,01 plus bas : faces du dessus pas dans le même plan que les montants (noir dans Cycles)
    box("VaultSign", (0, 16.8, -11.175), (22, 3.2, 0.35), mat("sign", (30, 32, 38), 0.2, 0.5))
    box("SignGold", (0, 16.8, -11.4), (17, 1.3, 0.12), GOLD())
    for side, sx in (("L", -1), ("R", 1)):
        box("RackBoard_%s_1" % side, (sx * 15.2, 0.65, 0), (3.2, 0.4, 15), DARK())
        box("RackBoard_%s_2" % side, (sx * 15.2, 4.8, 0), (3.2, 0.4, 15), DARK())
        for z in (-7.2, 0, 7.2):
            box("RackPost_%s" % side, (sx * 16.4, 4.8, z), (0.5, 9.6, 0.5), DARK())
    for i in range(8):
        for j in range(5):
            box("Deposit", (-11.2 + 3.2 * i, 1.6 + 3.0 * j, 9.65), (2.8, 2.4, 0.3), GOLD())
    for i in range(6):
        box("GoldBar", (-3.0 + 1.2 * (i % 3) + 0.2, 0.85 + 0.8 * (i // 3), 3.7), (1.6, 0.8, 1.4),
            mat("bar", (236, 186, 40), 0.8, 0.3, 1.5))
    # caisses du butin : 2 niveaux x 2 z x 2 côtés (LootSpawn_01 à _08)
    cols = [(255, 77, 90), (255, 77, 90), (255, 77, 90), (255, 77, 90), (255, 77, 90), (255, 77, 90), (168, 85, 247), (255, 194, 26)]
    k = 0
    for sx in (-1, 1):
        for y in (0.85, 5.0):
            for z in (-3.6, 3.6):
                c = cols[k % len(cols)]
                k += 1
                box("Crate_%d" % k, (sx * 15.2, y + 1.15, z), (3.0, 2.3, 2.6), mat("crate%d" % k, c, 0.1, 0.5))
                box("CrateBand_%d" % k, (sx * 15.2, y + 1.15, z), (3.06, 0.5, 2.66), GOLD())
    if not broken:
        box("Front_L", (-12.4, 9.725, -10.4), (8.8, 18.55, 1.2), STONE())
        box("Front_R", (12.4, 9.725, -10.4), (8.8, 18.55, 1.2), STONE())
        box("Window", (0, 6.95, -10.9), (16, 13, 1.4), STEEL())
        box("LockBar_1", (0, 2.5, -11.8), (13, 0.8, 0.4), DARK())
        box("LockBar_2", (0, 11.4, -11.8), (13, 0.8, 0.4), DARK())
        bpy.ops.mesh.primitive_torus_add(major_radius=3.5, minor_radius=0.25, location=rb(0, 7, -12.05),
                                         rotation=(math.radians(90), 0, 0))
        bpy.context.object.data.materials.append(GOLD())
        bpy.ops.mesh.primitive_cylinder_add(radius=0.9, depth=1.0, location=rb(0, 7, -12.1), rotation=(math.radians(90), 0, 0))
        bpy.context.object.data.materials.append(GOLD())
        for a in (0, 60, 120):
            box("Spoke", (0, 7, -12.05), (7.2, 0.5, 0.5), GOLD(),
                rot=(0, 0, 0))
            o = bpy.context.object
            o.rotation_euler = (0, math.radians(a), 0)
    else:
        # morceaux : couloir central de CLEAR studs libre, porte et roue tombent à gauche / à droite, tout est posé sans recouvrement
        rng = random.Random(11)
        placed = []  # (x, z, rayon)
        for idx, (name, x0, x1, y0, y1, zc, t, kind, side, wave) in enumerate(SHARDS):
            if kind == "hub":
                w, h, t = 1.8, 1.8, 1.0
            elif kind == "spoke":
                w, h, t = 7.2, 0.5, 0.5
            else:
                w, h = x1 - x0, y1 - y0
            r = 0.5 * math.hypot(w, h) * (0.85 if kind in ("steel", "stone") else 1.0) + 0.3
            air = name in ("Shard_03", "Shard_07", "Shard_11")
            for _ in range(2000):
                nx = side * rng.uniform(CLEAR / 2 + r, 27)
                nz = -rng.uniform(13 + r * 0.4, 34)
                if all(math.hypot(nx - px, nz - pz) > r + pr for px, pz, pr in placed):
                    break
            placed.append((nx, nz, r))
            yaw = math.radians(rng.uniform(-70, 70))
            if kind == "hub":
                bpy.ops.mesh.primitive_cylinder_add(radius=0.9, depth=1.0, vertices=24, location=rb(nx, 0.5 + 0.02 * idx, nz))
                o = bpy.context.object
                o.data.materials.append(GOLD())
            else:
                m = {"steel": STEEL, "stone": STONE, "spoke": GOLD}[kind]()
                if air:
                    o = box(name, (nx, 5.0 + 0.4 * idx % 4, nz + 4), (w, h, t), m)
                    o.rotation_euler = (math.radians(rng.uniform(25, 50)), math.radians(rng.uniform(-30, 30)), yaw)
                else:
                    # à plat : l'épaisseur devient la hauteur ; chaque morceau à une hauteur à lui (jamais deux faces dans le même plan)
                    o = box(name, (nx, t / 2 + 0.03 + 0.012 * idx, nz), (w, t, h), m)
                    o.rotation_euler = (0, 0, yaw)
        # lueur d'or qui sort du coffre
        bpy.ops.object.light_add(type='POINT', location=rb(0, 6, -4))
        L = bpy.context.object
        L.data.energy = 12000
        L.data.color = (1.0, 0.75, 0.3)
        L.data.shadow_soft_size = 3

def r15(x, z, rot=0):
    s = mat("r15", (240, 190, 70), 0, 0.7)
    t = mat("r15t", (40, 70, 160), 0, 0.7)
    box("R15_legs", (x, 1.0, z), (2, 2, 1), mat("r15l", (90, 160, 80), 0, 0.7))
    box("R15_torso", (x, 3.0, z), (2, 2, 1), t)
    box("R15_armL", (x - 1.5, 3.0, z), (1, 2, 1), s)
    box("R15_armR", (x + 1.5, 3.0, z), (1, 2, 1), s)
    box("R15_head", (x, 4.6, z), (1.2, 1.2, 1.2), s)   # ≈ 5,2 studs avec la tête

def camera(loc, target, lens=30):
    bpy.ops.object.camera_add(location=rb(*loc))
    cam = bpy.context.object
    cam.data.lens = lens
    bpy.ops.object.empty_add(location=rb(*target))
    tgt = bpy.context.object
    tc = cam.constraints.new('TRACK_TO')
    tc.target = tgt
    tc.track_axis = 'TRACK_NEGATIVE_Z'
    tc.up_axis = 'UP_Y'
    bpy.context.scene.camera = cam

def world():
    w = bpy.data.worlds.new("w")
    bpy.context.scene.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.55, 0.68, 0.85, 1)
    bg.inputs[1].default_value = 1.0
    bpy.ops.object.light_add(type='SUN', rotation=(math.radians(50), math.radians(10), math.radians(-30)))
    bpy.context.object.data.energy = 3.0

def render(path, w=1280, h=720):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = 48
    sc.cycles.use_denoising = True
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.filepath = path
    sc.render.image_settings.file_format = 'PNG'
    bpy.ops.render.render(write_still=True)

def fix_normals():
    import bmesh
    for o in bpy.data.objects:
        if o.type == 'MESH':
            bm = bmesh.new()
            bm.from_mesh(o.data)
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            bm.to_mesh(o.data)
            bm.free()
            for p in o.data.polygons:
                p.use_smooth = False


def tri_count():
    n = 0
    for o in bpy.data.objects:
        if o.type == 'MESH':
            n += len(o.data.polygons)  # cubes: 6 quads = 12 triangles
    return n

def scene(broken, view, path):
    clear()
    world()
    body(broken, view != "haut")
    fix_normals()
    r15(-7.5, -14)
    if view == "3q":
        camera((-40, 15, -50), (0, 8, -6))
    elif view == "face":
        camera((0, 9, -48), (0, 8, -6), lens=28)
    else:
        camera((30, 22, -26), (0, 5, 0), lens=30)  # haut, vue sur l'intérieur
    render(path)

for broken, view, name in (
    (False, "3q", "01_intact_3quarts.png"),
    (True, "3q", "02_casse_3quarts.png"),
    (True, "face", "03_casse_face.png"),
    (True, "haut", "04_casse_dessus_interieur.png"),
):
    scene(broken, view, OUT.rstrip("/\\") + "/" + name)
print("OK")
