"""Tuto v6 (TUT-002) : génère les deux scripts Studio et la planche de rendu hors Studio.
Règle de Clément (14/12) : aucune image redessinée. Chevrons au sol = l'image validée FX_Tutorial_Arrow_B (Decal 71395170386812,
PNG StealAShop-Art/Publication/2026-12-10_Tuto_fleches/FX_Tutorial_Arrow_B.png, 256 x 512, pointe vers le haut) sur le dessus d'une Part
invisible, via SurfaceGui + ImageLabel. Flèche rouge = le PNG validé UI_Tuto_ArrowRed (Image 101161860039872, Decal 108657823130433)
dans un BillboardGui, tourné de 180 degrés. Aucune pièce dessinée : seules des Parts invisibles portent les images.
Usage : python -I -X utf8 tools/clement/tut002_v6_gen.py"""
import math, os
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
ART = r"C:\Users\Charment\Documents\StealAShop-Art\Captures\2026-12-14_Tuto_v6"

# ---- chevron au sol (studs) ----
CHEV_IMAGE = 140627678955200    # FX_Tutorial_Arrow_B : ID d'IMAGE qui charge (lu par l'exécutant, DEV v2477) ; le Decal 71395170386812 échoue dans un ImageLabel
CHEV_W, CHEV_L = 3.0, 6.0       # Part 3 x 6 studs : même rapport 1:2 que le PNG 256 x 512
CHEV_TIP = 1.36                 # la pointe du dessin est à 1,36 stud devant le centre de la Part (140 / 512 du PNG) : décalage à retirer pour poser la pointe sur le point voulu
CHEV_ROT = -90                  # Rotation de l'ImageLabel : -90, car la pointe du PNG regarde à droite ; avec -90 les chevrons visent la vitrine de la Supérette (capture de l'exécutant)

# ---- flèche rouge dans le monde (studs) ----
ARROW_IMAGE = 101161860039872   # UI_Tuto_ArrowRed (Image ; le Decal publié est 108657823130433), carré 256, pointe vers le haut
BB_SIZE = 5.4                   # côté du BillboardGui en studs : la flèche visible fait environ 4,5 x 5 studs
HOVER = 3.5                     # le centre de la Part est à HOVER au-dessus du haut de la cible (la pointe, 2,5 sous le centre, est à 1 stud au-dessus)
BOUNCE, PERIOD = 0.8, 0.9       # amplitude (studs) et période (s) du rebond

HEAD = '''--!nocheck
-- Tuto v6 (TUT-002, 14/12) : %s
-- À LANCER (exécutant Studio) : Edit, dans le LAB ou le DEV (jamais le TEST ni la PROD). Ne crée aucun Script.
--   DRY_RUN = true  : dit ce qui serait fait, ne change rien (par défaut) ;
--   ROLLBACK = true : retire ce que ce script a posé (le modèle ; la sauvegarde reste).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-14_UI_TUT002V6 (copie de l'ancien modèle s'il existe).
-- Rejouable : si le modèle existe déjà, il est remplacé (même nom, même dossier).
local DRY_RUN = true
local ROLLBACK = false
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }
local lieu = PLACES[game.PlaceId]
if not lieu then error("refus : ni le DEV ni le LAB (PlaceId " .. game.PlaceId .. ")") end
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local assets = RS:FindFirstChild("Assets")
local fx = assets and assets:FindFirstChild("FX")
if not fx then error("ReplicatedStorage/Assets/FX introuvable") end
local NAME = "%s"
'''
TAIL = '''
local function build()
	local model = Instance.new("Model")
	model.Name = NAME
%s
	return model
end

local old = fx:FindFirstChild(NAME)
print(("[tut002_v6] %%s : %%s ; ancien modèle %%s ; DRY_RUN=%%s ROLLBACK=%%s"):format(lieu, NAME, old and "présent" or "absent", tostring(DRY_RUN), tostring(ROLLBACK)))
if DRY_RUN then return end
local backups = SS:FindFirstChild("MapBackups")
if not backups then backups = Instance.new("Folder"); backups.Name = "MapBackups"; backups.Parent = SS end
local day = backups:FindFirstChild("2026-12-14_UI_TUT002V6")
if not day then day = Instance.new("Folder"); day.Name = "2026-12-14_UI_TUT002V6"; day.Parent = backups end
if old and not day:FindFirstChild(NAME) then old:Clone().Parent = day end
if old then old:Destroy() end
if ROLLBACK then
	if day:FindFirstChild(NAME) then day:FindFirstChild(NAME):Clone().Parent = fx end
	print("[tut002_v6] rollback fait")
	return
end
local model = build()
model.Parent = fx
print("[tut002_v6] posé : " .. model:GetFullName() .. " (" .. #model:GetDescendants() .. " éléments)")
'''
GROUND_BUILD = '''	-- Un chevron : une Part invisible (face = le dessus) qui porte l'image validée ; la pointe du dessin regarde -Z.
	-- Le code le pose avec CFrame.lookAt (-Z vers l'objectif), la pointe à CHEV_TIP studs devant le centre de la Part.
	local chevron = Instance.new("Model")
	chevron.Name = "Chevron"
	local face = Instance.new("Part")
	face.Name = "Face"; face.Size = Vector3.new(CHEV_W, 0.1, CHEV_L); face.Transparency = 1
	face.Anchored = true; face.CanCollide = false; face.CanQuery = false; face.CanTouch = false; face.CastShadow = false
	face.CFrame = CFrame.new(0, 0.05, 0)
	face.Parent = chevron
	chevron.PrimaryPart = face
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Surface"
	surface.Face = Enum.NormalId.Top
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 50
	surface.LightInfluence = 0 -- jamais assombri par la lumière du monde
	surface.AlwaysOnTop = false
	surface.ResetOnSpawn = false
	surface.Adornee = face
	surface.Parent = face
	local image = Instance.new("ImageLabel")
	image.Name = "Arrow"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.Image = "rbxassetid://" .. CHEV_IMAGE
	image.ScaleType = Enum.ScaleType.Fit
	image.Rotation = CHEV_ROT
	image.Parent = surface
	chevron.Parent = model'''

ARROW_BUILD = '''	-- Part invisible (ancrée, sans collision) + BillboardGui en studs + ImageLabel : rendu dans le monde, suit la caméra sans saccade.
	local anchor = Instance.new("Part")
	anchor.Name = "Anchor"; anchor.Size = Vector3.new(0.2, 0.2, 0.2); anchor.Transparency = 1
	anchor.Anchored = true; anchor.CanCollide = false; anchor.CanQuery = false; anchor.CanTouch = false; anchor.CastShadow = false
	anchor.Parent = model
	model.PrimaryPart = anchor
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Billboard"
	billboard.Size = UDim2.fromScale(BB_SIZE, BB_SIZE) -- Scale = studs (pas de SizeOffset, pas d'Offset)
	billboard.AlwaysOnTop = true -- visible à travers un mur
	billboard.LightInfluence = 0 -- jamais assombrie par la lumière du monde
	billboard.ResetOnSpawn = false
	billboard.Adornee = anchor
	billboard.Parent = anchor
	local image = Instance.new("ImageLabel")
	image.Name = "Arrow"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.Image = "rbxassetid://" .. ARROW_IMAGE
	image.ScaleType = Enum.ScaleType.Fit
	image.Rotation = 180 -- le PNG pointe vers le haut ; ici la pointe regarde la cible, en dessous
	image.Parent = billboard'''

def write(name, title, nm, decl, build):
    src = HEAD % (title, nm) + decl + "\n" + TAIL % build
    open(os.path.join(HERE, name), "w", encoding="utf-8", newline="\n").write(src)

write("tut002_v6_ground_arrows.luau", "chemin de chevrons jaunes au sol (modèle FX_Tuto_GroundArrows, un seul « Chevron » que le code clone ; image validée FX_Tutorial_Arrow_B)", "FX_Tuto_GroundArrows",
      "local CHEV_IMAGE = %d -- FX_Tutorial_Arrow_B (ID d'Image ; le Decal 71395170386812 échoue)\nlocal CHEV_W, CHEV_L = %s, %s\nlocal CHEV_ROT = %d -- -90 : la pointe du PNG regarde à droite" % (CHEV_IMAGE, CHEV_W, CHEV_L, CHEV_ROT), GROUND_BUILD)
write("tut002_v6_arrow3d.luau", "flèche rouge 3D au-dessus de la cible (modèle FX_Tuto_Arrow3D : Part invisible + BillboardGui + ImageLabel du PNG validé)", "FX_Tuto_Arrow3D", "local ARROW_IMAGE = %d -- UI_Tuto_ArrowRed (Image ; le Decal publié est 108657823130433)\nlocal BB_SIZE = %s -- studs" % (ARROW_IMAGE, BB_SIZE), ARROW_BUILD)

# ---- planche hors Studio ----
S = 60  # px par stud
def board():
    W, H = 1500, 720
    im = Image.new("RGB", (W, H), (28, 30, 38)); d = ImageDraw.Draw(im)
    d.text((20, 12), "FX_Tuto_GroundArrows : vue de dessus (image validee FX_Tutorial_Arrow_B). Le joueur est en bas, l'objectif en haut.", fill=(255, 255, 255))
    d.rectangle((20, 40, 700, 700), fill=(70, 78, 62))
    chev = Image.open(r"C:\Users\Charment\Documents\StealAShop-Art\Publication\2026-12-10_Tuto_fleches\FX_Tutorial_Arrow_B.png").convert("RGBA")
    S, N, SP = 22, 6, 5.0
    w, l = int(CHEV_W * S), int(CHEV_L * S)
    tile0 = chev.resize((w, l))
    for i in range(N):
        alpha = max(0.0, 1 - ((0 * 2 - i) % N) / 2)  # exemple : crete sur le chevron 0
        tile = tile0.copy()
        tile.putalpha(tile.split()[3].point(lambda v, a=int(255 * (1 - (0.5 - 0.5 * alpha))): v * a // 255))
        tip_y = 640 - (3 + i * SP) * S
        im.paste(tile, (360 - w // 2, int(tip_y - CHEV_TIP * S + (CHEV_L / 2 - CHEV_TIP) * 0 - 140 / 512 * l)), tile)
    d.polygon([(340, 60), (380, 60), (360, 44)], fill=(255, 80, 80)); d.text((400, 48), "objectif", fill=(255, 255, 255))
    d.ellipse((345, 660, 375, 690), fill=(60, 140, 255)); d.text((385, 665), "joueur", fill=(255, 255, 255))
    d.text((740, 12), "Image posee telle quelle sur une Part 3 x 6 studs (SurfaceGui Top)", fill=(255, 255, 255))
    big = chev.resize((100, 200)); im.paste(big, (1000, 40), big)
    # flèche rouge dans le monde, vue de côté : la cible, la Part, le rebond
    d.text((740, 290), "FX_Tuto_Arrow3D : vue de cote. PNG valide UI_Tuto_ArrowRed, tourne de 180 degres, BillboardGui de %.1f studs" % BB_SIZE, fill=(255, 255, 255))
    png = Image.open(r"C:\Users\Charment\Documents\StealAShop-Art\Icons\Tuto_2026-12-13\UI_Tuto_ArrowRed.png").convert("RGBA").rotate(180)
    k, ground = 36, 690
    d.rectangle((760, ground - 3 * k, 1060, ground), fill=(95, 90, 110)); d.text((780, ground - 1.5 * k), "cible (haut a 3 studs)", fill=(255, 255, 255))
    top = ground - 3 * k
    for lab, off, a in (("bas du rebond", HOVER, 110), ("haut du rebond", HOVER + BOUNCE, 255)):
        sz = int(BB_SIZE * k)
        tile = png.resize((sz, sz))
        if a < 255:
            tile.putalpha(tile.split()[3].point(lambda v: v * a // 255))
        im.paste(tile, (910 - sz // 2, int(top - off * k - sz / 2)), tile)
    d.line((910 + 130, top, 910 + 130, top - HOVER * k), fill=(255, 255, 255)); d.text((1060, top - 2.6 * k), "centre a 3,5 studs\nau-dessus du haut\nde la cible", fill=(255, 255, 255))
    d.text((810, 312), "rebond %.1f studs, periode %.1f s" % (BOUNCE, PERIOD), fill=(255, 255, 255))
    im.save(os.path.join(ART, "planche_tuto_v6_fx.png"))
board()
print("ok : chevron = 1 Part + SurfaceGui + ImageLabel ; flèche = 1 Part + BillboardGui + ImageLabel")
