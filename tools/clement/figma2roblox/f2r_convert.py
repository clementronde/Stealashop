#!/usr/bin/env python
"""f2r_convert.py : JSON Figma (figma_extract.js) -> script Luau rejouable qui construit un ScreenGui.

Lancer avec `python -I` :
  python -I f2r_convert.py data/daily844.json --screen UI_Rewards_F2R --images images_daily.json \
      --image-dir data/images --out ../f2r_ui015_daily.luau [--calib calib.json] [--classes classes.json] [--ref-width 844]

Les noms des calques Figma deviennent les noms des instances (jamais inventés). Seuls les nœuds fabriqués
par l'outil (ombres, remplissages en plus, liserés d'ombre intérieure) portent le préfixe F2R_.
"""
import argparse
import datetime
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import re
import f2r_plan as P  # noqa: E402
import f2r_render as R  # noqa: E402


def num(v):
    s = ("%.6f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("", "-0") else s


def lstr(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "") + '"'


def udim2(sx, ox, sy, oy):
    return "UDim2.new(%s,%s,%s,%s)" % (num(sx), num(ox), num(sy), num(oy))


def color(h):
    return 'Color3.fromHex("%s")' % h


def gradient_props(g):
    keys = ",".join("ColorSequenceKeypoint.new(%s,%s)" % (num(p), color(c)) for p, c, _ in g["stops"])
    props = ["Color=ColorSequence.new({%s})" % keys, "Rotation=%s" % num(g["rot"])]
    if any(t > 0.0005 for _, _, t in g["stops"]):
        tk = ",".join("NumberSequenceKeypoint.new(%s,%s)" % (num(p), num(t)) for p, _, t in g["stops"])
        props.append("Transparency=NumberSequence.new({%s})" % tk)
    return props


def spec(pn, depth=0, top=False):
    """Un nœud du plan -> texte d'une entrée de SPEC (table Luau)."""
    x, y, w, h = pn["box"]
    pw, ph = pn["parent"]
    p = []
    cons = pn.get("cons")
    if cons:
        # contraintes Figma (enfants directs de l'écran) : MAX = collé au bord (AnchorPoint 1, Scale 1, Offset = distance au bord), CENTER = centré
        def axis(c, pos, size, tot):
            if c == "MAX": return 1, 1, -(tot - (pos + size))
            if c == "CENTER": return 0.5, (pos + size / 2) / tot, 0
            return 0, pos / tot, 0
        ax, sx, ox = axis(cons[0], x, w, pw)
        ay, sy, oy = axis(cons[1], y, h, ph)
        p.append("Position=" + udim2(sx, round(ox, 2), sy, round(oy, 2)))
        p.append("Size=" + udim2(w / pw, 0, h / ph, 0))
        p.append("AnchorPoint=Vector2.new(%s,%s)" % (num(ax), num(ay)))
    else:
        p.append("Position=" + udim2(x / pw, 0, y / ph, 0))
        p.append("Size=" + udim2(w / pw, 0, h / ph, 0))
        if pn.get("anchor2"):
            p.append("AnchorPoint=Vector2.new(%s,%s)" % (num(pn["anchor2"][0]), num(pn["anchor2"][1])))
        elif pn["anchor"]:
            p.append("AnchorPoint=Vector2.new(%s,%s)" % (num(pn["anchor"]), num(pn["anchor"])))
    if pn["rot"]:
        p.append("Rotation=" + num(pn["rot"]))
    if pn.get("layout_order") is not None:
        p.append("LayoutOrder=%d" % pn["layout_order"])
    if not pn["visible"]:
        p.append("Visible=false")
    if pn["clip"]:
        p.append("ClipsDescendants=true")
    p.append("ZIndex=%d" % pn["z"])
    if pn["cls"] == "ScrollingFrame":
        if pn.get("scrollY"):
            p.append("ScrollBarThickness=5")  # visible et attrapable au doigt
            p.append('ScrollBarImageColor3=Color3.fromHex("#8a90a8")')
            if pn.get("canvas_h"):
                # contenu plus haut que la fenêtre (rail d'onglets, liste ABUSE) : les enfants sont en Scale du CANVAS, qui doit donc avoir sa
                # hauteur réelle (CanvasSize 0 + AutomaticCanvasSize = canvas écrasé, enfants invisibles : captures DEV du 14/12)
                p.append("CanvasSize=UDim2.new(0,0,%s,0)" % num(pn["canvas_h"] / (ph if CANVAS_PARENT[0] else h)))
            else:
                p.append("CanvasSize=UDim2.new(0,0,0,0)")
                p.append("AutomaticCanvasSize=Enum.AutomaticSize.Y")
            p.append("ScrollingDirection=Enum.ScrollingDirection.Y")
        else:
            p.append("ScrollBarThickness=0")
            p.append("CanvasSize=UDim2.new(0,0,0,0)")
            p.append("ScrollingEnabled=false")
    if pn["bg"]:
        p.append("BackgroundColor3=" + color(pn["bg"][0]))
        p.append("BackgroundTransparency=" + num(pn["bg"][1]))
    cls = pn["cls"]
    if pn["text"] and cls in ("TextLabel", "TextButton", "TextBox"):
        t = pn["text"]
        if cls == "TextBox":
            # champ de saisie (MessageBox) : le texte de la maquette est l'invite grisée ; le joueur écrit dans un champ vide
            p.append('Text=""')
            p.append("PlaceholderText=" + lstr(t["text"]))
            p.append("PlaceholderColor3=" + color(pn.get("placeholder_c") or "#7d849b"))
            p.append("ClearTextOnFocus=false")
            p.append("MultiLine=" + ("false" if TEXTBOX_SCALED[0] else "true"))
        else:
            p.append("Text=" + lstr(t["text"]))
        if t.get("rich"):
            p.append("RichText=true")  # plusieurs couleurs dans le même texte (<font color>)
        p.append("FontFace=Font.new(%s,Enum.FontWeight.%s,Enum.FontStyle.Normal)" % (lstr(t["family"]), t["weight"]))
        if cls == "TextBox":
            p.append("TextSize=%d" % max(12, round(t["size"] * 0.863)))  # champ de saisie : taille fixe, le texte tapé défile
            if TEXTBOX_SCALED[0]:
                p.append("TextScaled=true")
        else:
            p.append("TextSize=%d" % (pn["fixed_px"] if pn.get("fixed_px") else t["size"]))
            if t.get("scaled") and not t.get("rich") and not pn.get("fixed_px"):
                # texte à plusieurs couleurs (RichText) : TextScaled calcule la taille sur la chaîne avec ses balises <font color>, et
                # donne des lignes de tailles différentes (Améliorations, 14/12). Taille fixe, la même pour toutes les lignes du rôle.
                p.append("TextScaled=true")
        p.append("TextColor3=" + color(t["color"]))
        if t["transp"]:
            p.append("TextTransparency=" + num(t["transp"]))
        p.append("TextXAlignment=Enum.TextXAlignment." + t["ha"])
        p.append("TextYAlignment=Enum.TextYAlignment." + t["va"])
        p.append("TextWrapped=" + ("true" if t["wrap"] and not (cls == "TextBox" and TEXTBOX_SCALED[0]) else "false"))
        if abs(t["line_h"] - 1.0) > 0.001:
            p.append("LineHeight=" + num(t["line_h"]))
    if pn["image"] and cls in ("ImageLabel", "ImageButton"):
        im = pn["image"]
        p.append("Image=" + (lstr(im["raw"]) if im.get("raw") else '(IMG["%s"] or "")' % im["key"]))
        if im["color"] != "#ffffff":
            p.append("ImageColor3=" + color(im["color"]))
        if im["transp"]:
            p.append("ImageTransparency=" + num(im["transp"]))
        p.append("ScaleType=Enum.ScaleType." + im["scale_type"])
        if im["tile"]:
            p.append("TileSize=" + udim2(im["tile"][0], 0, im["tile"][1], 0))
    attrs = ["F2R=" + lstr(pn["figma_id"] or "")]
    for k, v in sorted((pn.get("attrs") or {}).items()):
        attrs.append("%s=%s" % (k, ("true" if v else "false") if isinstance(v, bool) else lstr(v) if isinstance(v, str) else num(v)))
    parts = ["n=" + lstr(pn["name"]), 'c="%s"' % cls, "a={%s}" % ",".join(attrs), "p={%s}" % ",".join(p)]
    mods = []
    if pn["corner"]:
        mods.append('{c="UICorner",p={CornerRadius=UDim.new(%s,0)}}' % num(pn["corner"]))
    if pn["padding"]:
        l, r, t, b = pn["padding"]
        if cls == "TextBox" and TEXTBOX_SCALED[0]:
            r, t, b = l, 0.22, 0.22      # texte centré dans la hauteur du champ, invite sur une seule ligne
        mods.append('{c="UIPadding",p={PaddingLeft=UDim.new(%s,0),PaddingRight=UDim.new(%s,0),PaddingTop=UDim.new(%s,0),PaddingBottom=UDim.new(%s,0)}}' % (num(l), num(r), num(t), num(b)))
    if pn["text"] and pn.get("fixed_px"):
        pass   # taille fixe (TextSize), ni TextScaled ni contrainte
    elif pn["text"] and (pn["text"].get("min_ts") or pn.get("max_ts")) and cls in ("TextLabel", "TextButton", "TextBox"):
        cp = []
        if pn["text"].get("min_ts"): cp.append("MinTextSize=%s" % num(pn["text"]["min_ts"]))
        if pn.get("max_ts"): cp.append("MaxTextSize=%s" % num(max(pn["max_ts"], pn["text"].get("min_ts") or 0)))
        mods.append('{c="UITextSizeConstraint",p={%s}}' % ",".join(cp))
    if pn.get("grid"):
        g = pn["grid"]
        ha = ",HorizontalAlignment=Enum.HorizontalAlignment.%s" % g["halign"] if g.get("halign") else ""
        mods.append('{c="UIGridLayout",p={CellSize=%s,CellPadding=%s,SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=%d%s}}' % (udim2(g["cw"], 0, g["ch"], 0), udim2(g["px"], 0, g["py"], 0), g["cols"], ha))
    if pn.get("listlayout"):
        ll = pn["listlayout"]
        mods.append('{c="UIListLayout",p={FillDirection=Enum.FillDirection.Vertical,SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(%s,0)}}' % num(ll["pad"]))
    if pn["aspect"]:
        at = ",AspectType=Enum.AspectType.FitWithinMaxSize" if pn.get("fit") else ""
        mods.append('{c="UIAspectRatioConstraint",p={AspectRatio=%s,DominantAxis=Enum.DominantAxis.Width%s}}' % (num(pn["aspect"]), at))
    if pn.get("max_px"):
        mods.append('{c="UISizeConstraint",p={MaxSize=Vector2.new(%s,%s)}}' % (num(pn["max_px"][0]), num(pn["max_px"][1])))
    if pn["grad"]:
        mods.append('{c="UIGradient",p={%s}}' % ",".join(gradient_props(pn["grad"])))
    if pn["text"] and pn["text"]["grad"]:
        mods.append('{c="UIGradient",p={%s}}' % ",".join(gradient_props(pn["text"]["grad"])))
    for st in pn["strokes"]:
        sp = ["Color=" + color(st["color"]), "Thickness=" + num(st["thick"])]
        if st["transp"]:
            sp.append("Transparency=" + num(st["transp"]))
        sp.append("LineJoinMode=Enum.LineJoinMode." + st["join"])
        if st["kind"] == "border":
            sp += ["ApplyStrokeMode=Enum.ApplyStrokeMode.Border", "BorderStrokePosition=Enum.BorderStrokePosition." + st["pos"],
                   "StrokeSizingMode=Enum.StrokeSizingMode." + ("ScaledSize" if st.get("scaled") else "FixedSize")]
        else:
            sp += ["ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual", "StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize"]
        sub = ""
        if st["grad"]:
            sub = ',k={{c="UIGradient",p={%s}}}' % ",".join(gradient_props(st["grad"]))
        mods.append('{c="UIStroke",p={%s}%s}' % (",".join(sp), sub))
    kids = [spec(k, depth + 1) for k in pn["kids"]]
    body = mods + kids
    if body:
        ind = "\n" + "\t" * (depth + 2)
        parts.append("k={" + ind + ("," + ind).join(body) + "\n" + "\t" * (depth + 1) + "}")
    return "{" + ",".join(parts) + "}"


def apply_anims(root, rules):
    """Pose les attributs d'animation (anims.json) par nom de calque ; renvoie le nombre de calques animés par attribut."""
    import re
    count = {}

    def go(pn, ancestors):
        for r in rules:
            if re.search(r["name"], pn["name"]) and (not r.get("parent") or any(re.search(r["parent"], a) for a in ancestors)):
                pn.setdefault("attrs", {}).update(r["attrs"])
        for k in pn["kids"]:
            go(k, ancestors + [pn["name"]])

    go(root, [])
    for pn in P.walk(root):
        for k, v in (pn.get("attrs") or {}).items():
            if k in ("FigmaSpin", "Gleam", "Idle", "UIAnim"):
                count[k + ("=" + v if isinstance(v, str) else "")] = count.get(k + ("=" + v if isinstance(v, str) else ""), 0) + 1
    return count


TEMPLATE = r'''--!nonstrict
-- {file} : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier {figma_file}, nœud {root_id} « {root_name} » ({fw} x {fh}). Noms des instances = noms des calques Figma.
-- Construit {screen} (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien {screen} dans ServerStorage/MapBackups/{backup}, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
{images_doc}
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = {{ Tab = "AbuseTab", Sections = {{ "AdminAbuseSection" }} }} ; nil = état par défaut de la maquette.
local POSE: {{ Tab: string, Sections: {{ string }}? }}? = nil

local SCREEN = "{screen}"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "{backup}"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "{file} : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`{file} : place {{game.PlaceId}} refusée (seulement le DEV {{DEV_PLACE_ID}} ou le LAB {{LAB_PLACE_ID}}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {{
{img_table}
}}
local DECALS = {{
{decal_table}
}}

-- Decal -> Image (AVANT la construction de SPEC, qui lit IMG) : la Texture du Decal publié (lecture seule : le modèle chargé est détruit aussitôt).
for key, decalId in DECALS do
	if decalId ~= "" then
		local ok, model = pcall(function()
			return InsertService:LoadAsset(tonumber(decalId) :: number)
		end)
		local texture = nil
		if ok and model then
			local decal = model:FindFirstChildWhichIsA("Decal", true)
			texture = decal and decal.Texture
			model:Destroy()
		end
		if texture and texture ~= "" then
			IMG[key] = texture
			print(`[F2R] {{key}} : Decal {{decalId}} -> image {{texture}} (à noter dans images_daily.json, champ id)`)
		else
			warn(`[F2R] {{key}} : LoadAsset({{decalId}}) n'a pas rendu de Decal avec une Texture ; image laissée vide.`)
		end
	end
end

local SPEC = {{
	{spec}
}}

local function build(s, parent)
	local inst = Instance.new(s.c)
	if s.n then
		inst.Name = s.n
	end
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		inst.BackgroundTransparency = 1
		if inst:IsA("TextLabel") or inst:IsA("TextButton") then
			inst.Text = ""
			inst.TextScaled = false
			inst.RichText = false
		end
		if inst:IsA("GuiButton") then
			inst.AutoButtonColor = false
		end
	end
	for k, v in s.p do
		inst[k] = v
	end
	if s.a then
		for k, v in s.a do
			inst:SetAttribute(k, v)
		end
	end
	for _, child in s.k or {{}} do
		build(child, inst)
	end
	inst.Parent = parent
	return inst
end

local function count(list)
	local n = 0
	for _, s in list do
		n += 1 + count(s.k or {{}})
	end
	return n
end

local missing = {{}}
for key, id in IMG do
	if id == "" then
		table.insert(missing, key)
	end
end
for key, decalId in DECALS do
	if decalId == "" then
		table.insert(missing, key)
	end
end
table.sort(missing)
local total = count(SPEC)

if DRY_RUN then
	print(`[F2R] DRY_RUN : {{total}} instances seraient créées dans {{SCREEN}} (Enabled = false) ; ancien {{SCREEN}} {{if StarterGui:FindFirstChild(SCREEN) then "présent (sauvegardé puis remplacé)" else "absent"}}.`)
	print(`[F2R] images sans ID publié : {{if #missing == 0 then "aucune" else table.concat(missing, ", ")}}`)
else
	local old = StarterGui:FindFirstChild(SCREEN)
	if old then
		local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
		local folder = backups:FindFirstChild(BACKUP_FOLDER) or Instance.new("Folder")
		folder.Name = BACKUP_FOLDER
		folder.Parent = backups
		local copy = old:Clone()
		copy.Name = SCREEN .. "_" .. os.date("%H%M%S")
		copy.Parent = folder
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = SCREEN
	gui.Enabled = false
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.{insets} -- {insets_note}
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	for _, s in SPEC do
		build(s, gui)
	end
	if POSE then
		-- Pose d'une vue pour une capture : l'onglet choisi est enfoncé (Relief caché, Pressed montré), les autres en relief,
		-- et seules les sections citées sont visibles. Rien n'est changé quand POSE = nil (état par défaut de la maquette).
		for _, d in gui:GetDescendants() do
			if d:IsA("GuiButton") and d:FindFirstChild("Relief") and d:FindFirstChild("Pressed") then
				local on = d.Name == POSE.Tab
				local btn: any = d
				btn.Relief.Visible = not on
				btn.Pressed.Visible = on
			elseif POSE.Sections and d:IsA("GuiObject") and string.sub(d.Name, -7) == "Section" then
				d.Visible = table.find(POSE.Sections, d.Name) ~= nil
			end
		end
	end
	gui.Parent = StarterGui
	print(`[F2R] {{SCREEN}} construit : {{total}} instances, Enabled = false. Images sans ID : {{if #missing == 0 then "aucune" else table.concat(missing, ", ")}}`)
	if #missing > 0 then
		warn("[F2R] publier ces images (data/images/<clé>.png, publier_f2r_images.ps1) puis remplir DECALS ou IMG, sinon elles restent vides.")
	end
end
'''


# --- Fenêtre réduite et ratio verrouillé (14/12, demande validée par Clément : « Oui, réduis ») --------------------------------------------
CORNER_K = [1.0]
TEXTBOX_SCALED = [False]            # --textbox-scaled : champ de saisie qui suit la taille de la fenêtre (recherche de l'admin, PC)
WRAP2 = [True]                     # --no-wrap2 : un texte trop large reste sur 1 ligne (Rewards et Admin validés en v2518)
CANVAS_PARENT = [False]            # --canvas-parent : CanvasSize.Y en Scale de la hauteur du parent (constaté dans Studio, boutique et Index, 15/12)
ZONE_W, ZONE_H = 844.0, 332.0      # zone sûre d'un 844 x 390 (barre Roblox de 58 px dessous)
STUDIO_H = 390.0                   # le contrôle f2r_check_studio clone l'écran dans un cadre de 844 x 390 (sans barre) : même règle ici
MIN_REAL_BOX = 13.0                # un texte TextScaled dont le cadre fait moins de 13 px réels à 844 x 390 est coupé par Roblox (TextFits = false)
STUDIO_NO_MIN_H = 12.4             # texte sans MinTextSize : cadre de 12,4 px réels au moins (Roblox ne dessine pas un TextScaled plus bas : « EPIC » -> « EPI »)
EM_K = 1.053 / 1.219               # corps dessiné = TextSize x EM_K en Montserrat (calib.json roblox_em / hauteur de ligne de la police)
TEXT_SLACK = 0.10                  # boîte d'un texte sans retour à la ligne : 10 % de large en plus (Montserrat de Roblox est plus large que celle de Figma)
WIN_FW, WIN_FH = 0.75, 0.80        # une fenêtre tient dans 75 % de la largeur et 80 % de la hauteur de la zone sûre
MAX_PC_W = 1000.0                  # en PC 1920 x 1080 : 1000 px de large au plus (hauteur au même ratio)
PC_K = MAX_PC_W / (WIN_FW * ZONE_W)  # un bandeau grandit en PC comme la fenêtre : 1000 / (75 % de 844)


WIN_CY = [0.5]                     # --win-cy : centre vertical de la fenêtre (part de la hauteur de la zone sûre)
MAX_W = [MAX_PC_W]                 # --max-pc : largeur maximale en PC (px)


def fit_screen(root, mode, node_name, lock_names, win_w=WIN_FW, banner_k=1.0, banner_top=None, corner_y=None):
    """Renvoie [(nœud ajusté, échelle à 844 x 332)] pour le rapport. window : le nœud racine (Root / Window) prend 75 % x 80 % de la zone sûre,
    ratio de la maquette verrouillé (FitWithinMaxSize) et MaxSize 1000 px ; banner : chaque bandeau garde sa taille de téléphone (en zone sûre),
    ratio verrouillé, MaxSize = taille de téléphone x PC_K ; un conteneur plein écran de lock_names est verrouillé en entier."""
    out = []
    if mode == "window":
        k = next(c for c in root["kids"] if c["name"] == node_name)
        pw, ph = k["parent"]; x, y, w, h = k["box"]
        ratio = w / h
        k.pop("cons", None)
        k["box"] = (0.5 * pw, WIN_CY[0] * ph, win_w * pw, WIN_FH * ph)
        k["anchor"] = 0.5; k["aspect"] = round(ratio, 5); k["fit"] = True
        k["max_px"] = (MAX_W[0], round(MAX_W[0] / ratio, 2))
        width = min(win_w * ZONE_W, WIN_FH * ZONE_H * ratio)
        k["s390"] = min(win_w * ZONE_W, WIN_FH * STUDIO_H * ratio) / w
        out.append((k, width / w))
        return out
    def unit(u, cx_only, corner=False):
        pw, ph = u["parent"]; x, y, w, h = u["box"]
        ratio = w / h
        kk = CORNER_K[0] if corner else banner_k
        wk, hk = w * kk, h * kk
        hz = hk * ph / ZONE_H   # hauteur en Scale de la zone sûre : la taille de téléphone (x banner_k) ne change pas
        if corner:    # pastille : collée au bord droit, bas à corner_y de la zone ; les suivantes s'ajoutent vers la gauche (code)
            u["anchor2"] = (1.0, 1.0); u["box"] = (pw, corner_y * ph, wk, hz)
        elif cx_only:   # bandeau : centré en largeur, haut ancré (banner_top = fraction de la zone depuis le haut)
            u["anchor2"] = (0.5, 0.0); u["box"] = (x + w / 2, (banner_top * ph) if banner_top is not None else y, wk, hz)
        else:         # pastille : centrée sur son point
            u["anchor2"] = (0.5, 0.5); u["box"] = (x + w / 2, y + h / 2, wk, hz)
        u["aspect"] = round(ratio, 5); u["fit"] = True
        u["max_px"] = (round(wk * PC_K, 1), round(wk * PC_K / ratio, 1))
        u["s390"] = kk   # mesuré dans Studio (15/12) : la largeur du bandeau est fixée, la hauteur suit le ratio : échelle réelle = kk
        u.pop("cons", None)
        if corner:   # pastille : ce qui dépasse à droite de son cadre (trèfle, « x2 ») ne doit pas sortir de l'écran : marge intérieure à droite
            ov = right_overflow(u)
            if ov > 0.5:
                bx, by, bw, bh = u["box"]; u["box"] = (bx - (ov + 4.0) * kk, by, bw, bh)   # + 4 px : marge du « x2 » et de la bulle
        if kk < 1.0:
            u["k_shrink"] = kk
            floor_fonts(u, kk)
            out.append((u, kk))
    for k in root["kids"]:
        if k["name"].startswith("F2R_"):
            continue
        pw, ph = k["parent"]; x, y, w, h = k["box"]
        if w >= 0.99 * pw and h >= 0.99 * ph:
            if k["name"] in lock_names:
                ratio = w / h
                k["anchor2"] = (0.5, 0.5); k["box"] = (pw / 2, ph / 2, pw, ph)
                k["aspect"] = round(ratio, 5); k["fit"] = True
                k["max_px"] = (round(w * PC_K, 1), round(w * PC_K / ratio, 1))
                k["s390"] = min(1.0, STUDIO_H / h, ZONE_W / w)
                out.append((k, min(1.0, ZONE_H / h)))
            else:
                for c in k["kids"]:
                    if not c["name"].startswith("F2R_") and c["cls"] in ("Frame", "ImageLabel") and c["box"][2] < 0.5 * pw:
                        unit(c, False, corner=corner_y is not None)
        else:
            unit(k, True)
    return out


def fit_nodes_all(root):
    """Tous les nœuds ajustés par fit_screen (ceux qui portent s390)."""
    def walk(pn):
        if pn.get("s390"):
            yield pn
        for c in pn["kids"]:
            yield from walk(c)
    return walk(root)


def right_overflow(u):
    """Plus grand dépassement (px de maquette) d'un descendant à droite du cadre u."""
    best = 0.0
    def walk(pn, ox):
        nonlocal best
        x, y, w, h = pn["box"]
        if pn["visible"] and not pn["name"].startswith("F2R_"):
            best = max(best, ox + x + w - u["box"][2] if pn is not u else 0.0)
        for c in pn["kids"]:
            walk(c, ox + (x if pn is not u else 0.0))
    for c in u["kids"]:
        walk(c, 0.0)
    return best


def _text_need(pn, s):
    """Dimensions réelles (px à 844 x 390) que Studio exige à l'intérieur du cadre d'un texte TextScaled (mesures DEV v2518, 15/12) :
    - une ligne fait au moins S x LineHeight de haut (S = MinTextSize s'il y en a un, sinon 12,4 px) ; sans retour à la ligne, LineHeight ne compte pas ;
    - sa largeur doit contenir le texte entier au corps dessiné 0,864 x S ; s'il dépasse son parent (bouton), il passe sur 2 lignes (mot le plus long).
    Renvoie (hauteur intérieure, largeur intérieure) nécessaires."""
    t = pn["text"]
    lines = max(1, t.get("lines", 1))
    mn = pn.get("fixed_px") or t.get("min_ts") or 0.0
    s_req = mn if mn else 12.0
    em = s_req * EM_K
    raw = re.sub(r"</?font[^>]*>", "", (t["text"] or "").replace("\n", " "))
    f = R.font_for(t["family_name"], 100)
    full = f.getlength(raw) * em / 100.0 * 1.03 + 1.0
    words = [w_ for w_ in raw.split(" ") if w_]
    longest = max((f.getlength(w_) * em / 100.0 for w_ in words), default=0.0) * 1.03 + 1.0
    pl, pr, pt, pb = pn["padding"] or (0, 0, 0, 0)
    avail = pn["parent"][0] * s * (1 - pl - pr) if pn["parent"] else full
    if not WRAP2[0] or not t["wrap"] or lines > 1 or full <= avail + 0.5 or len(words) < 2:
        need_w = full if (lines == 1 or not t["wrap"]) else longest
    else:
        lines = 2
        need_w = max(longest, full / 2 + 4)
    lh = max(t.get("line_h") or 1.0, 1.0) if t["wrap"] else 1.0
    if mn:
        need_h = lines * mn * lh * 1.01
    else:
        need_h = lines * STUDIO_NO_MIN_H
    return need_h, need_w


def _grow(pn, s, pad):
    """Boîte du texte agrandie pour _text_need avec ce UIPadding. Renvoie (x, y, w, h, sort_du_parent, changé)."""
    t = pn["text"]
    x, y, w, h = pn["box"]; pw, ph = pn["parent"]
    pl, pr, pt, pb = pad or (0, 0, 0, 0)
    need_h, need_w = _text_need(pn, s)
    nh = need_h / (s * max(1 - pt - pb, 0.2))
    nw = need_w / (s * max(1 - pl - pr, 0.2))
    changed = False
    if h < nh - 0.01:
        va = t["va"]
        ny = y - (nh - h) / 2 if va == "Center" else (y - (nh - h) if va == "Bottom" else y)
        if ny < 0: ny = 0.0
        if ny + nh > ph and ph >= nh: ny = ph - nh
        y, h = ny, nh; changed = True
    if w < nw - 0.01:
        ha = t["ha"]
        dw = nw - w
        nx = x if ha == "Left" else (x - dw if ha == "Right" else x - dw / 2)
        if nx < 0 and x >= 0: nx = 0.0
        if nx + nw > pw and pw >= nw: nx = pw - nw
        x, w = nx, nw; changed = True
    out = changed and (x < -0.3 or y < -0.3 or x + w > pw + 0.3 or y + h > ph + 0.3)
    return x, y, w, h, out, changed


def _sync_shadows(pn, par):
    """Les ombres du texte (F2R_Shadow_<nom>) ont EXACTEMENT les propriétés de leur texte (taille de boîte, TextWrapped, TextScaled, contrainte de corps,
    LineHeight, police, alignement, UIPadding) ; seules la position (décalage d'ombre), la couleur et la transparence changent."""
    if par is None:
        return
    for sh in par["kids"]:
        if sh.get("sh_base") is pn and sh.get("text"):
            x, y, w, h = pn["box"]; dx, dy, dd = sh["sh_d"]
            sh["box"] = (x + dx, y + dy, w + dd, h + dd)
            sh["padding"] = pn["padding"]
            keep = {k: sh["text"][k] for k in ("color", "transp", "grad")}
            sh["text"] = dict(pn["text"], **keep)
            sh["max_ts"] = pn.get("max_ts"); sh["fixed_px"] = pn.get("fixed_px"); sh["ts_range"] = pn.get("ts_range")


def sync_all_shadows(units):
    """Passe finale : toutes les ombres reprennent les propriétés de leur texte (le texte a pu changer après leur création)."""
    def walk(pn, par):
        if pn.get("text"):
            _sync_shadows(pn, par)
        for c in pn["kids"]: walk(c, pn)
    for k in units:
        for c in k["kids"]: walk(c, k)


def adjust_text_boxes(units):
    """Règle du contrôle Studio : chaque texte TextScaled visible a, DANS son UIPadding, la hauteur et la largeur que Roblox exige (_text_need).
    Un cadre trop petit grandit en gardant son ancrage (haut, centre ou bas ; gauche, centre ou droite), dans son parent quand il y tient.
    Si un cadre à UIPadding ne tient pas dans son parent, le UIPadding est ramené à 6 % de chaque côté et le texte est centré (pastille de l'admin).
    Renvoie [cadres agrandis, boîtes élargies]."""
    n = [0, 0]
    for k in units:
        s = k.get("s390")
        if not s:
            continue
        def walk(pn, par=None):
            if pn["name"].startswith("F2R_"):
                return
            t = pn.get("text")
            if t and pn.get("ts_range") and pn["cls"] in ("TextLabel", "TextButton"):
                # TextScaled borné (Min / Max) sur 2 lignes possibles : la boîte du nom a la hauteur de 2 lignes, celle de la rareté d'une ligne
                mn_, mx_, hr_ = pn["ts_range"]
                t["scaled"] = True; t["wrap"] = True; t["line_h"] = 1.0; t["min_ts"] = mn_; pn["max_ts"] = mx_
                x, y, w, h = pn["box"]
                nh = hr_ / s
                if pn["name"] == "ItemName":
                    t["va"] = "Center"     # tous les noms centrés à la même hauteur, qu'ils tiennent sur 1 ou 2 lignes
                else:
                    y = y + h - nh
                pn["box"] = (x, y, w, nh)
                _sync_shadows(pn, par)
            if t and pn.get("fixed_px") and pn["cls"] in ("TextLabel", "TextButton"):
                # corps fixe (noms d'objets et raretés de l'Index) : TextScaled choisissait ~6 px à 2 lignes dans une boîte basse (mesuré sur capture, 15/12).
                # Le nom garde la place de 2 lignes (haut de la carte), la rareté d'une ligne (bas de la carte, même ligne de base).
                fp = pn["fixed_px"]
                t["scaled"] = False; t["line_h"] = 1.0
                x, y, w, h = pn["box"]
                if t["va"] == "Top" or pn["name"] == "ItemName":
                    t["va"] = "Top"; nh = 2 * fp * 1.06 / s; y = y
                else:
                    nh = fp * 1.3 / s; y = y + h - nh
                pn["box"] = (x, y, w, nh)
                _sync_shadows(pn, par)
            elif t and t.get("rich") and pn["cls"] in ("TextLabel", "TextButton") and pn["visible"]:
                # texte riche en taille fixe (Améliorations, ValueLabel) : Studio mesure largeur = texte x TextSize x 0,863, hauteur = TextSize
                raw = re.sub(r"</?font[^>]*>", "", t["text"] or "")
                fnt = R.font_for(t["family_name"], 100)
                need_w = (fnt.getlength(raw) * t["size"] / 100.0 * 0.863 * 1.05 + 2.0) / s
                need_h = (t["size"] + 3.0) / s
                x, y, w, h = pn["box"]; pw, ph = pn["parent"]
                if w < need_w - 0.01:
                    dw = need_w - w
                    x = x if t["ha"] == "Left" else (x - dw if t["ha"] == "Right" else x - dw / 2); w = need_w; n[1] += 1
                if h < need_h - 0.01:
                    dh = need_h - h
                    y = y if t["va"] == "Top" else (y - dh if t["va"] == "Bottom" else y - dh / 2); h = need_h; n[0] += 1
                pn["box"] = (x, y, w, h)
                _sync_shadows(pn, par)
            elif t and pn["cls"] in ("TextLabel", "TextButton") and pn["visible"] and t.get("scaled"):
                ox, oy, ow, oh = pn["box"]
                x, y, w, h, out, changed = _grow(pn, s, pn["padding"])
                if out and pn["padding"]:
                    pn["padding"] = (0.06, 0.06, 0.06, 0.06)
                    t["ha"] = "Center"
                    x, y, w, h, out, changed = _grow(pn, s, pn["padding"])
                if h > oh + 0.01: n[0] += 1
                if w > ow + 0.01: n[1] += 1
                if out and par is not None and par.get("clip"):
                    pn["out_parent"] = True    # agrandi mais ne tient pas dans son parent qui coupe : à signaler
                pn["box"] = (x, y, w, h)
                _sync_shadows(pn, par)
            for c in pn["kids"]: walk(c, pn)
        for c in k["kids"]: walk(c, k)
    return n


def floor_fonts(pn, s):
    """Bandeau réduit à l'échelle s : un texte dont le corps tomberait sous 11 px reçoit un plancher MinTextSize (corps dessiné 11 px)."""
    t = pn.get("text")
    if t and pn["cls"] in ("TextLabel", "TextButton") and t.get("em") and t["em"] * s < 11 - 0.05:
        t["min_ts"] = round(11.0 * t["size"] / t["em"], 3)
    for c in pn["kids"]:
        floor_fonts(c, s)


def fit_report(nodes):
    """Après réduction (échelle s à 844 x 332) : polices < 11 px, cadres de texte < 13 px, boutons < 44 px de haut. Ne change rien."""
    lines = []
    for k, s in nodes:
        fonts, boxes, buttons = {}, {}, {}
        def walk(pn):
            if pn["name"].startswith("F2R_") or pn["name"].startswith("Preview_"):
                return
            x, y, w, h = pn["box"]
            t = pn.get("text")
            if t and pn["cls"] in ("TextLabel", "TextButton"):
                em = max(t.get("em", 0) * s, 11.0 if t.get("min_ts") else 0.0)
                if em < 11 - 0.05: fonts[pn["name"]] = min(fonts.get(pn["name"], 99), round(em, 1))
                if h * s < 13 - 0.05 and pn["visible"]: boxes[pn["name"]] = min(boxes.get(pn["name"], 99), round(h * s, 1))
            if pn["cls"] == "TextButton" and pn["visible"] and h * s < 44 - 0.05:
                buttons[pn["name"]] = min(buttons.get(pn["name"], 99), round(h * s, 1))
            for c in pn["kids"]: walk(c)
        for c in k["kids"]: walk(c)
        fmt = lambda d: ", ".join("%s %g" % kv for kv in sorted(d.items())) or "aucun"
        lines.append("échelle %.3f à 844 x 332 (fenêtre %s) : polices < 11 px : %s | cadres de texte < 13 px : %s | boutons < 44 px : %s" % (s, k["name"], fmt(fonts), fmt(boxes), fmt(buttons)))
    return lines


def _backed(pn):
    """Le nœud a un fond, une image ou un contour, ou l'un de ses enfants en a un et le recouvre presque entièrement (bouton dont le Relief porte le fond)."""
    if pn.get("bg") or pn.get("image") or pn.get("grad") or pn.get("strokes"):
        return True
    w, h = pn["box"][2], pn["box"][3]
    for c in pn["kids"]:
        if (c.get("bg") or c.get("image") or c.get("grad")) and not c.get("text") and c["box"][2] >= 0.85 * w and c["box"][3] >= 0.85 * h:
            return True
        if c["kids"] and not c.get("text"):
            for c2 in c["kids"]:
                if (c2.get("bg") or c2.get("image") or c2.get("grad")) and not c2.get("text") and c2["box"][2] >= 0.85 * w and c2["box"][3] >= 0.85 * h:
                    return True
    return False


def _glyph(pn, s):
    """Rectangle estimé du texte dans son parent, en px réels à 844 x 390 : (x, y, largeur, hauteur) relatifs à la boîte du texte."""
    t = pn["text"]
    x, y, w, h = pn["box"]
    pl, pr, pt, pb = pn["padding"] or (0, 0, 0, 0)
    bx, by = w * s * pl, h * s * pt
    bw, bh = w * s * (1 - pl - pr), h * s * (1 - pt - pb)
    em = max((t.get("em") or 0) * s, 11.0 if t.get("min_ts") else 0.0) or 10.0
    if pn.get("fixed_px"): em = pn["fixed_px"] * 0.863
    lines = max(1, t.get("lines", 1))
    raw = re.sub(r"</?font[^>]*>", "", t["text"])
    try:
        tw = R.font_for(t["family_name"], 100).getlength(raw) * em / 100.0
    except Exception:
        tw = bw
    tw = min(bw, tw) if lines == 1 else bw
    th = min(bh, lines * em * 1.15)
    rx = bx if t["ha"] == "Left" else (bx + bw - tw if t["ha"] == "Right" else bx + (bw - tw) / 2)
    ry = by if t["va"] == "Top" else (by + bh - th if t["va"] == "Bottom" else by + (bh - th) / 2)
    return rx, ry, tw, th


def gap_fix(units, gap=3.0):
    """Écart minimal de `gap` px réels entre un texte et le bord de son parent (qui a un fond) : la boîte du texte est décalée de ce qui manque,
    seulement si l'autre côté a la place (jamais de redimensionnement). Les ombres suivent. Renvoie le nombre de textes décalés."""
    n = [0]
    for k in units:
        s = k.get("s390")
        if not s:
            continue
        def walk(pn, par):
            if not pn["visible"]:
                return
            t = pn.get("text")
            if (par is not None and t and pn["cls"] in ("TextLabel", "TextButton") and not pn["name"].startswith("F2R_") and par.get("box")
                    and (t.get("text") or "").strip() and _backed(par) and par["box"][2] * s > 12 and par["box"][3] * s > 8):
                pw, ph = par["box"][2] * s, par["box"][3] * s
                x, y, w, h = pn["box"]
                rx, ry, tw, th = _glyph(pn, s)
                gx, gy = x * s + rx, y * s + ry
                dx = dy = 0.0
                gl, gr = gx, pw - (gx + tw)
                gt, gb = gy, ph - (gy + th)
                if gl < gap and gr - (gap - gl) >= gap: dx = (gap - gl) / s
                elif gr < gap and gl - (gap - gr) >= gap: dx = -(gap - gr) / s
                if gt < gap and gb - (gap - gt) >= gap: dy = (gap - gt) / s
                elif gb < gap and gt - (gap - gb) >= gap: dy = -(gap - gb) / s
                if dx or dy:
                    pn["box"] = (x + dx, y + dy, w, h)
                    _sync_shadows(pn, par)
                    n[0] += 1
            for c in pn["kids"]: walk(c, pn)
        for c in k["kids"]: walk(c, k)
    return n[0]


def contact_report(units, gap=3.0):
    """Contrôle hors Studio (15/12) : rectangle réel (px à 844 x 390) occupé par chaque texte visible. Signale
    - CHEVAUCHEMENT : deux textes (ombres comprises, chacune avec la sienne) qui se recouvrent de plus de 0,5 px ;
    - CONTACT : un texte à moins de `gap` px du bord de son parent (si le parent a un fond, une image ou un contour) ;
    - OMBRE : une ombre dont la boîte ne suit pas exactement celle de son texte (+ décalage).
    Renvoie (chevauchements, contacts, ombres)."""
    over, touch, shad = [], [], []
    for k in units:
        s = k.get("s390")
        if not s:
            continue
        rects = []
        def walk(pn, ox, oy, par, path):
            if not pn["visible"]:
                return
            x, y, w, h = pn["box"]
            ax, ay = ox + x * s, oy + y * s
            t = pn.get("text")
            is_sh = pn["name"].startswith("F2R_Shadow_")
            if t and pn["cls"] in ("TextLabel", "TextButton") and pn["visible"] and (t.get("text") or "").strip():
                pl, pr, pt, pb = pn["padding"] or (0, 0, 0, 0)
                bx, by = ax + w * s * pl, ay + h * s * pt
                bw, bh = w * s * (1 - pl - pr), h * s * (1 - pt - pb)
                em = max((t.get("em") or 0) * s, 11.0 if t.get("min_ts") else 0.0) or 10.0
                if pn.get("fixed_px"): em = pn["fixed_px"] * 0.863
                lines = max(1, t.get("lines", 1))
                raw = re.sub(r"</?font[^>]*>", "", t["text"])
                try:
                    tw = R.font_for(t["family_name"], 100).getlength(raw) * em / 100.0
                except Exception:
                    tw = bw
                tw = min(bw, tw) if lines == 1 else bw
                th = min(bh, lines * em * 1.15)
                rx = bx if t["ha"] == "Left" else (bx + bw - tw if t["ha"] == "Right" else bx + (bw - tw) / 2)
                ry = by if t["va"] == "Top" else (by + bh - th if t["va"] == "Bottom" else by + (bh - th) / 2)
                if not is_sh:
                    rects.append((path + "." + pn["name"], rx, ry, tw, th, t["text"][:16]))
                    if par is not None and par.get("box") and _backed(par):
                        pw_, ph_ = par["box"][2] * s, par["box"][3] * s
                        px_, py_ = par["_ax"], par["_ay"]
                        g = min(rx - px_, ry - py_, px_ + pw_ - (rx + tw), py_ + ph_ - (ry + th))
                        if g < gap and pw_ > 12 and ph_ > 8 and not par["name"].startswith("F2R_"):
                            touch.append("%s « %s » %.1f px du bord de %s" % (pn["name"], t["text"][:14], g, par["name"]))
                else:
                    base = pn.get("sh_base")
                    if base is not None:
                        bxx, byy, bww, bhh = base["box"]; dx, dy, dd = pn["sh_d"]
                        bad = []
                        if max(abs(x - (bxx + dx)), abs(y - (byy + dy)), abs(w - (bww + dd)), abs(h - (bhh + dd))) > 0.02: bad.append("boîte")
                        bt = base["text"]
                        for key in ("text", "wrap", "scaled", "min_ts", "line_h", "family", "family_name", "weight", "size", "ha", "va", "lines", "rich"):
                            if bt.get(key) != t.get(key): bad.append(key)
                        for key in ("max_ts", "fixed_px", "padding"):
                            if base.get(key) != pn.get(key): bad.append(key)
                        if bad:
                            shad.append("%s « %s » : ombre différente de son texte (%s)" % (pn["name"], t["text"][:14], ", ".join(bad)))
            pn["_ax"], pn["_ay"] = ax, ay
            for c in pn["kids"]:
                walk(c, ax, ay, pn, path + "." + pn["name"][:10])
        k["_ax"], k["_ay"] = 0.0, 0.0
        for c in k["kids"]:
            walk(c, 0.0, 0.0, k, k["name"][:10])
        for i in range(len(rects)):
            for j in range(i + 1, len(rects)):
                a, b = rects[i], rects[j]
                ox_ = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1])
                oy_ = min(a[2] + a[4], b[2] + b[4]) - max(a[2], b[2])
                if ox_ > 0.5 and oy_ > 0.5:
                    over.append("« %s » / « %s » (%.1f x %.1f px)" % (a[5], b[5], ox_, oy_))
    return over, touch, shad


def studio_report(units):
    """Même règle que _text_need, après ajustement : cadres de texte visibles qui restent trop bas ou trop étroits (parent trop petit). Doit rester vide."""
    bad = []
    for k in units:
        s = k.get("s390")
        if not s:
            continue
        def walk(pn):
            if pn["name"].startswith("F2R_"):
                return
            t = pn.get("text")
            if t and pn["cls"] in ("TextLabel", "TextButton") and pn["visible"] and t.get("scaled"):
                pl, pr, pt, pb = pn["padding"] or (0, 0, 0, 0)
                need_h, need_w = _text_need(pn, s)
                hh = pn["box"][3] * s * (1 - pt - pb); ww = pn["box"][2] * s * (1 - pl - pr)
                out = bool(pn.get("out_parent"))
                if hh < need_h - 0.05 or ww < need_w - 0.05 or out:
                    bad.append("%s « %s » %.1fx%.1f (il faut %.1fx%.1f)%s" % (pn["name"], (t["text"] or "")[:14], ww, hh, need_w, need_h, " SORT DU PARENT" if out else ""))
            for c in pn["kids"]: walk(c)
        for c in k["kids"]: walk(c)
    return bad


# --- Listes qui se referment (17/12, chantier F2R ; option --listes, rien ne change sans elle) -------------------------------------
# Produit la structure de la boutique v7 de la PROD, que RobuxShopController sait déjà ajuster (fitGrid, fitContent : un bloc caché
# libère sa place, une grille prend la hauteur de ses cartes ; banc a208, tests.v2) :
#   conteneur « liste » : UIListLayout vertical (LayoutOrder) + UIAspectRatioConstraint ; chaque bloc : UIAspectRatioConstraint
#   d'après sa boîte Figma ; un bloc qui a une ombre F2R_Shadow_<Bloc> devient un cadre <Bloc> { Shadow, Card } (comme
#   boutique_v26_layouts.luau pour les modèles : l'ombre et la carte se cachent ensemble) ; marges haute et basse = cadres
#   F2R_Spacer_* à rapport fixe ; décor de fond (ex. Panel) sorti du flux, posé dans le canevas à rapport fixe ;
#   « grille » : UIGridLayout (cellule, écarts et colonnes lus sur les aperçus Preview_n avant --drop-previews), cadre ramené à la
#   première rangée, modèles Template* enveloppés { Shadow, Card } ; une section qui contient une grille garde son rapport (bloc).
# Fichier JSON : {"listes": [{"chemin": "Root/Window/List/Content", "decor": ["Panel"]}],
#                 "grilles": [{"chemin": "Root/Window/List/Content/BoostsSection/Grid", "colonnes": 1}, ...]}
LIST_NOTES = []


def _path_node(root, chemin):
    cur = root
    for seg in chemin.split("/"):
        hits = [k for k in cur["kids"] if k["name"] == seg]
        if len(hits) != 1:
            raise SystemExit("--listes : « %s » : %d nœud(s) nommé(s) « %s » (il en faut un seul)" % (chemin, len(hits), seg))
        cur = hits[0]
    return cur


def _parent_of(root, node):
    for pn in P.walk(root):
        if any(k is node for k in pn["kids"]):
            return pn
    return None


def measure_grid(g, colonnes=None, ecart_y=None):
    """Avant --drop-previews : géométrie de la grille lue sur ses cartes d'aperçu (sinon sur le modèle)."""
    cards = [k for k in g["kids"] if k["name"].startswith("Preview_")]
    models = [k for k in g["kids"] if k["name"].startswith("Template")]
    ref = cards or models
    if not ref:
        raise SystemExit("--listes : grille %s sans Preview_n ni Template" % g["name"])
    w, h = ref[0]["box"][2], ref[0]["box"][3]
    top = min(k["box"][1] for k in ref)
    first_row = sorted((k for k in ref if abs(k["box"][1] - top) < 1.0), key=lambda k: k["box"][0])
    cols = colonnes or (len(first_row) if cards else 1)
    gx = (first_row[1]["box"][0] - first_row[0]["box"][0] - w) if len(first_row) > 1 else 0.0
    ys = sorted({round(k["box"][1], 1) for k in ref})
    gy = ecart_y if ecart_y is not None else ((ys[1] - ys[0] - h) if len(ys) > 1 else gx)
    rows = max(1, len(ys))
    g["_grid_m"] = {"cw": w, "ch": h, "gx": gx, "gy": gy, "cols": cols, "top": top, "rows": rows}
    LIST_NOTES.append("grille %s : %d colonne(s), cellule %.1f x %.1f, écarts %.1f / %.1f, %d rangée(s) dans la maquette" % (g["name"], cols, w, h, gx, gy, rows))


def _wrap(k, shadow):
    """<Nom> { Shadow, Card } : le cadre garde le nom du contrat et la visibilité ; la carte et l'ombre sont dedans, visibles."""
    x, y, w, h = k["box"]
    wrap = P.new_node(k["name"], "Frame", (x, y, w, h), k["parent"], None)
    wrap["visible"] = k["visible"]
    wrap["attrs"] = {"F2RRole": "Enveloppe"}
    sx, sy, sw, sh = shadow["box"]
    shadow.update(name="Shadow", box=(sx - x, sy - y, sw, sh), parent=(w, h), visible=True)
    shadow.pop("cons", None)
    k.update(name="Card", box=(0.0, 0.0, w, h), parent=(w, h), visible=True)
    k.pop("cons", None)
    wrap["kids"] = [shadow, k]
    return wrap


def _flow(kids):
    """Enfants d'un conteneur de flux : chaque élément avec son ombre éventuelle (enveloppés ensemble)."""
    shadows = {k["name"][len("F2R_Shadow_"):]: k for k in kids if k["name"].startswith("F2R_Shadow_")}
    out = []
    for k in kids:
        if k["name"].startswith("F2R_Shadow_"):
            continue
        sh = shadows.pop(k["name"], None)
        out.append(_wrap(k, sh) if sh is not None else k)
    for name in shadows:
        LIST_NOTES.append("ALERTE : ombre F2R_Shadow_%s sans son élément (retirée)" % name)
    return out


def apply_grid(g):
    m = g.get("_grid_m")
    if m is None:
        raise SystemExit("--listes : grille %s non mesurée" % g["name"])
    x, y, W, H = g["box"]
    gh = m["rows"] * m["ch"] + (m["rows"] - 1) * m["gy"]
    g["box"] = (x, y + m["top"], W, gh)
    g["grid"] = {"cw": round(m["cw"] / W, 6), "ch": round(m["ch"] / gh, 6), "px": round(m["gx"] / W, 6), "py": round(m["gy"] / gh, 6),
                 "cols": m["cols"], "halign": "Center"}
    kids = sorted(_flow(g["kids"]), key=lambda k: (round(k["box"][1], 1), k["box"][0]))
    for i, k in enumerate(kids, start=1):
        k["layout_order"] = i
        if not (k["name"].startswith("Template") or k["name"].startswith("Preview_")):
            LIST_NOTES.append("ALERTE : %s dans la grille %s n'est pas une carte (il prendra une cellule)" % (k["name"], g["name"]))
    g["kids"] = kids
    g.pop("cons", None)


def apply_list(root, c, decor):
    lst = _parent_of(root, c)
    x, y, W, H = c["box"]
    flow = [k for k in c["kids"] if k["name"] not in decor]
    deco = [k for k in c["kids"] if k["name"] in decor]
    blocks = sorted(_flow(flow), key=lambda k: k["box"][1])
    if not blocks:
        raise SystemExit("--listes : %s sans bloc" % c["name"])
    gaps = [b2["box"][1] - (b1["box"][1] + b1["box"][3]) for b1, b2 in zip(blocks, blocks[1:])]
    gap = sorted(gaps)[len(gaps) // 2] if gaps else 0.0
    if gaps and max(abs(g_ - gap) for g_ in gaps) > 1.0:
        LIST_NOTES.append("ALERTE : %s : écarts de la maquette différents (%s px), un seul écart posé (%.1f px)" % (c["name"], ", ".join("%.1f" % g_ for g_ in gaps), gap))
    top = blocks[0]["box"][1] + min(y, 0.0)          # marge visible au-dessus du premier bloc (le haut de Content peut être sous l'en-tête)
    bottom = H - (blocks[-1]["box"][1] + blocks[-1]["box"][3])
    kids = []
    if top > 0.5:
        kids.append(P.new_node("F2R_Spacer_Top", "Frame", (0.0, 0.0, W, top), (W, H)))
    kids += blocks
    if bottom > 0.5:
        kids.append(P.new_node("F2R_Spacer_Bottom", "Frame", (0.0, 0.0, W, bottom), (W, H)))
    new_h = sum(k["box"][3] for k in kids) + gap * (len(blocks) - 1)
    for i, k in enumerate(kids, start=1):
        bx, by, bw, bh = k["box"]
        k["box"] = (0.0, 0.0, bw, bh)
        k["parent"] = (W, new_h)
        k["aspect"] = round(bw / bh, 5)
        k["layout_order"] = i
        k.pop("cons", None)
    c["kids"] = kids
    c["box"] = (x, max(y, 0.0), W, new_h)
    c["aspect"] = round(W / new_h, 6)
    c["listlayout"] = {"pad": round(gap / new_h, 6)}
    if lst is not None and lst["cls"] == "ScrollingFrame":
        lst["canvas_h"] = new_h
        for k in lst["kids"]:
            k["parent"] = (k["parent"][0], new_h)
        for d in deco:                                  # décor : dans le canevas, derrière le flux, à rapport fixe
            dx, dy, dw, dh = d["box"]
            d["box"] = (x + dx, max(y, 0.0) + dy, dw, dh)
            d["parent"] = (c["parent"][0], new_h)
            d["aspect"] = round(dw / dh, 6)
        lst["kids"] = deco + lst["kids"]
    elif deco:
        LIST_NOTES.append("ALERTE : décor %s laissé hors liste sans canevas" % ", ".join(d["name"] for d in deco))
    LIST_NOTES.append("liste %s : %d blocs, écart %.1f px, marges %.1f / %.1f px, hauteur %.1f px (maquette %.1f)" % (
        c["name"], len(blocks), gap, max(top, 0), max(bottom, 0), new_h, H))


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument("json")
    ap.add_argument("--screen", default="UI_Rewards_F2R")
    ap.add_argument("--images", help="JSON clé(8 car. du hash) -> {id, name, note}")
    ap.add_argument("--image-dir")
    ap.add_argument("--out", required=True)
    ap.add_argument("--calib")
    ap.add_argument("--anims", help="JSON des animations posées en attributs (anims.json)")
    ap.add_argument("--classes", help='JSON nom de calque -> classe Roblox (ex. {"DailyClaimButton":"TextButton"})')
    ap.add_argument("--ref-width", type=float)
    ap.add_argument("--date", default=datetime.date.today().isoformat())
    ap.add_argument("--drop-previews", action="store_true", help="retire les cartes Preview_n (aperçus de Figma) : ne reste que le Template caché que le code clone")
    ap.add_argument("--backup", default=None, help="suffixe du dossier de sauvegarde ServerStorage/MapBackups/<date>_<suffixe> (défaut : UI_F2R_<écran sans UI_ ni _F2R>, un dossier par écran)")
    ap.add_argument("--ls-fit", action="store_true", help="corps agrandi pour compenser l'espacement des lettres de Figma (titre des odds)")
    ap.add_argument("--fit", choices=["window", "banner"], help="fenêtre : 75 %% x 80 %% de la zone sûre, ratio verrouillé, 1000 px au plus ; bandeau : taille de téléphone gardée, ratio verrouillé")
    ap.add_argument("--fit-node", default="Root", help="nœud racine de la fenêtre (Root, ou Window pour Feedback)")
    ap.add_argument("--win-w", type=float, default=WIN_FW, help="fenêtre : part de la largeur de la zone sûre (défaut 0,75)")
    ap.add_argument("--banner-k", type=float, default=1.0, help="bandeau : échelle par rapport à la taille de téléphone de la maquette (0,6 = 60 %%) ; un texte sous 11 px reçoit un plancher")
    ap.add_argument("--banner-top", type=float, help="bandeau : bord haut à cette fraction de la hauteur de la zone sûre (0,01 = collé en haut)")
    ap.add_argument("--corner-y", type=float, help="pastilles d'un conteneur plein écran : collées au bord droit, bas à cette fraction de la hauteur (au-dessus du bloc HUD du bas à droite)")
    ap.add_argument("--fit-lock", default="", help="conteneurs plein écran à verrouiller en entier (virgules)")
    ap.add_argument("--dump-texts", help="écrit un JSON des textes (chemin, taille réelle prévue à 844 x 390, corps) pour comparer aux mesures de Studio")
    ap.add_argument("--insets", choices=["safe", "none"], default="safe", help="none : ScreenInsets.None, l'écran peut monter dans la barre Roblox (alerte, ruban, Unlocked)")
    ap.add_argument("--corner-k", type=float, default=1.0, help="pastilles : échelle par rapport à la maquette (0,5 = moitié ; un texte sous 11 px reçoit un plancher)")
    ap.add_argument("--win-cy", type=float, default=0.5, help="fenêtre : centre vertical (0,465 = remontée de 11 px à 844 x 390 pour garder une marge au-dessus de « Night in »)")
    ap.add_argument("--max-pc", type=float, default=MAX_PC_W, help="fenêtre : largeur maximale en PC (défaut 1000)")
    ap.add_argument("--textbox-scaled", action="store_true", help="champs de saisie en TextScaled, une ligne (taille qui suit la fenêtre)")
    ap.add_argument("--no-wrap2", action="store_true", help="ne pas supposer qu'un texte trop large passe sur 2 lignes (garde la hauteur d'une ligne)")
    ap.add_argument("--canvas-parent", action="store_true", help="CanvasSize en Scale de la hauteur du PARENT (mesuré dans Studio : Roblox prend la hauteur du parent, pas celle de la liste)")
    ap.add_argument("--listes", help="JSON : conteneurs en liste qui se referme et grilles à UIGridLayout (17/12, chantier F2R ; facultatif)")
    ap.add_argument("--strict", action="store_true", help="échoue (code 3) si un contrôle automatique trouve une erreur ou une alerte")
    a = ap.parse_args()
    if a.backup is None:
        a.backup = "UI_F2R_" + a.screen[3:-4] if a.screen.startswith("UI_") and a.screen.endswith("_F2R") else "UI_F2R_Daily"
    if not a.screen.endswith("_F2R"):
        raise SystemExit("ERREUR : --screen doit finir par _F2R (le script détruirait le vrai écran du jeu)")

    CANVAS_PARENT[0] = a.canvas_parent
    WRAP2[0] = not a.no_wrap2
    TEXTBOX_SCALED[0] = a.textbox_scaled
    WIN_CY[0] = a.win_cy
    MAX_W[0] = a.max_pc
    CORNER_K[0] = a.corner_k
    data = P.load(a.json)
    data["meta"]["screen"] = a.screen
    calib = json.load(open(a.calib, encoding="utf-8")) if a.calib else None
    if a.ls_fit:
        calib = dict(calib or {}); calib["ls_fit"] = True
    classes = json.load(open(a.classes, encoding="utf-8")) if a.classes else None
    images = json.load(open(a.images, encoding="utf-8")) if a.images else {}
    root, ctx = P.build_plan(data, a.image_dir, calib, a.ref_width, classes)
    listes = json.load(open(a.listes, encoding="utf-8")) if a.listes else None
    grids = []
    if listes:
        for gconf in listes.get("grilles", []):
            gnode = _path_node(root, gconf["chemin"])
            measure_grid(gnode, gconf.get("colonnes"), gconf.get("ecart_y"))
            grids.append(gnode)
    if a.drop_previews:
        def _drop(pn):
            # 17/12 (chantier F2R) : l'ombre d'un aperçu part avec lui (26 F2R_Shadow_Preview_* restaient dans la boutique ;
            # boutique_v26_layouts.luau point 3b les retirait à la main dans Studio).
            pn["kids"] = [k for k in pn["kids"] if not k["name"].startswith(("Preview_", "F2R_Shadow_Preview_"))]
            for k in pn["kids"]:
                _drop(k)
        _drop(root)

    fit_nodes = fit_screen(root, a.fit, a.fit_node, [s for s in a.fit_lock.split(",") if s], a.win_w, a.banner_k, a.banner_top, a.corner_y) if a.fit else []
    all_units = list(fit_nodes_all(root)) if a.fit else []
    n_grown = adjust_text_boxes(all_units) if a.fit else [0, 0]
    n_gap = gap_fix(all_units) if a.fit else 0
    if a.fit: sync_all_shadows(all_units)
    if listes:
        for gnode in grids:
            apply_grid(gnode)
        for lconf in listes.get("listes", []):
            apply_list(root, _path_node(root, lconf["chemin"]), set(lconf.get("decor", [])))
        P.assign_z(root)
        print("LISTES (--listes) :")
        for line in LIST_NOTES:
            print("  " + line)
    img_lines, decal_lines, published, to_publish = [], [], [], []
    for key in sorted(ctx.images):
        info = ctx.images[key]
        known = images.get(key, {})
        iid = str(known.get("id", "") or "")
        did = str(known.get("decal", "") or "")
        names = ", ".join(sorted(info["names"]))
        hidden = " (caché dans la maquette)" if not info["visible"] else ""
        if iid:
            img_lines.append('\t["%s"] = %s, -- %s%s' % (key, lstr("rbxassetid://" + iid), names, hidden))
            published.append("--   %s = rbxassetid://%s : %s (%s)" % (key, iid, known.get("name", names), known.get("source", "")))
        else:
            decal_lines.append('\t["%s"] = %s, -- %s%s' % (key, lstr(did), names, hidden))
            if did:
                published.append("--   %s = Decal %s (image lue par LoadAsset au lancement) : %s" % (key, did, known.get("name", names)))
            else:
                sz = ctx.image_size(key)
                to_publish.append("--   %s : %s%s -> data/images/%s.png%s" % (key, names, " %dx%d" % sz if sz else "", key,
                                                                              " (calque caché : inutile)" if not info["visible"] else ""))
    images_doc = "-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :\n"
    images_doc += "\n".join(to_publish) if to_publish else "--   (aucune)"
    images_doc += "\n-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :\n"
    images_doc += "\n".join(published) if published else "--   (aucune)"
    images_doc += "\n--"

    anim_rules = json.load(open(a.anims, encoding="utf-8"))["rules"] if a.anims else []
    anim_count = apply_anims(root, anim_rules) if anim_rules else {}

    body = ",\n\t".join(spec(k, 0) for k in root["kids"])
    meta = data["meta"]
    out = TEMPLATE.format(
        file=os.path.basename(a.out), figma_file=meta.get("file"), root_id=meta["rootId"], root_name=meta["name"],
        fw=int(meta["w"]), fh=int(meta["h"]), screen=a.screen, backup=a.date + "_" + a.backup, images_doc=images_doc,
        img_table="\n".join(img_lines), decal_table="\n".join(decal_lines), spec=body,
        insets="None" if a.insets == "none" else "CoreUISafeInsets",
        insets_note=("plein écran : le bandeau monte jusque dans la barre Roblox (entre ses boutons)" if a.insets == "none" else "sous la barre Roblox : la zone sûre fait 844 x 332 à 844 x 390 (le décor ne passe plus dessous)"))
    with open(a.out, "w", encoding="utf-8", newline="\n") as f:
        f.write(out)
    n = sum(1 for _ in P.walk(root)) - 1
    print("écrit %s : %d instances, %d octets" % (a.out, n, len(out.encode("utf-8"))))
    print("fusions calque-texte -> TextLabel :", len(ctx.merged))
    if ctx.hoisted:
        print("calques de recouvrement sortis d'un cadre qui coupe :", ", ".join("%s (de %s)" % h for h in ctx.hoisted))
    for msg, c in sorted(ctx.warnings.items()):
        print("  non géré / à vérifier (%d) : %s" % (c, msg))
    for key in sorted(ctx.images):
        k = images.get(key, {})
        if not k.get("id") and not k.get("decal"):
            print("  image sans ID :", key, sorted(ctx.images[key]["names"]))
    if anim_count:
        print("animations posées en attributs :", ", ".join("%s x%d" % kv for kv in sorted(anim_count.items())))
    import f2r_checks
    erreurs, alertes = f2r_checks.controles(root, ctx, images, a.screen, out)
    print("CONTRÔLES AUTOMATIQUES (REGLES_CLEMENT.md) : %d erreur(s), %d alerte(s)" % (len(erreurs), len(alertes)))
    for e in erreurs:
        print("  ERREUR :", e)
    for al in alertes:
        print("  alerte :", al)
    for ln in fit_report(fit_nodes):
        print("  RÉDUCTION :", ln)
    if a.fit:
        bad = studio_report(all_units)
        print("RÈGLE STUDIO (cadre de texte >= %g px réels à 844 x 390) : %d cadres agrandis, %d boîtes élargies, %d restent trop bas%s" % (MIN_REAL_BOX, n_grown[0], n_grown[1], len(bad), (" : " + ", ".join(bad)) if bad else ""))
    if a.fit:
        print("ÉCART 3 px : %d textes décalés pour garder 3 px de marge avec le bord de leur parent" % n_gap)
        over, touch, shad = contact_report(all_units)
        print("CONTACTS (hors Studio, >= 3 px) : %d chevauchements de textes, %d textes à moins de 3 px du bord de leur parent, %d ombres qui ne suivent pas leur texte" % (len(over), len(touch), len(shad)))
        for ln in (over[:6] + touch[:8] + shad[:6]):
            print("  contact :", ln)
    if not a.dump_texts and os.environ.get("F2R_DUMP_DIR") and a.fit:
        a.dump_texts = os.path.join(os.environ["F2R_DUMP_DIR"], a.screen + "_" + os.path.basename(a.json))
    if a.dump_texts and a.fit:
        dump = []
        for k in all_units:
            sc = k.get("s390")
            def walk(pn, chain):
                if pn["name"].startswith("F2R_") or pn["name"].startswith("Preview_"):
                    return
                t = pn.get("text")
                if t and pn["cls"] in ("TextLabel", "TextButton") and pn["visible"]:
                    dump.append({"chemin": ".".join(chain + [pn["name"]]), "w": pn["box"][2] * sc, "h": pn["box"][3] * sc, "em": (t.get("em") or 0) * sc,
                                 "text": t["text"], "wrap": t["wrap"], "lh": t.get("line_h"), "min_ts": t.get("min_ts"), "va": t["va"], "ha": t["ha"], "size": t.get("size"), "scaled": t.get("scaled"), "family": t["family_name"], "lines": t.get("lines", 1)})
                for c in pn["kids"]: walk(c, chain + [pn["name"]])
            walk(k, [])
        json.dump(dump, open(a.dump_texts, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    if erreurs or (a.strict and alertes):
        sys.exit(3)


if __name__ == "__main__":
    main()
