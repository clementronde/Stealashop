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
import f2r_plan as P  # noqa: E402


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
    p.append("Position=" + udim2(x / pw, 0, y / ph, 0))
    p.append("Size=" + udim2(w / pw, 0, h / ph, 0))
    if pn["anchor"]:
        p.append("AnchorPoint=Vector2.new(%s,%s)" % (num(pn["anchor"]), num(pn["anchor"])))
    if pn["rot"]:
        p.append("Rotation=" + num(pn["rot"]))
    if not pn["visible"]:
        p.append("Visible=false")
    if pn["clip"]:
        p.append("ClipsDescendants=true")
    p.append("ZIndex=%d" % pn["z"])
    if pn["bg"]:
        p.append("BackgroundColor3=" + color(pn["bg"][0]))
        p.append("BackgroundTransparency=" + num(pn["bg"][1]))
    cls = pn["cls"]
    if pn["text"] and cls in ("TextLabel", "TextButton"):
        t = pn["text"]
        p.append("Text=" + lstr(t["text"]))
        p.append("FontFace=Font.new(%s,Enum.FontWeight.%s,Enum.FontStyle.Normal)" % (lstr(t["family"]), t["weight"]))
        p.append("TextSize=%d" % t["size"])
        p.append("TextColor3=" + color(t["color"]))
        if t["transp"]:
            p.append("TextTransparency=" + num(t["transp"]))
        p.append("TextXAlignment=Enum.TextXAlignment." + t["ha"])
        p.append("TextYAlignment=Enum.TextYAlignment." + t["va"])
        p.append("TextWrapped=" + ("true" if t["wrap"] else "false"))
        if abs(t["line_h"] - 1.0) > 0.001:
            p.append("LineHeight=" + num(t["line_h"]))
    if pn["image"] and cls in ("ImageLabel", "ImageButton"):
        im = pn["image"]
        p.append("Image=" + (lstr(im["raw"]) if im.get("raw") else 'IMG["%s"]' % im["key"]))
        if im["color"] != "#ffffff":
            p.append("ImageColor3=" + color(im["color"]))
        if im["transp"]:
            p.append("ImageTransparency=" + num(im["transp"]))
        p.append("ScaleType=Enum.ScaleType." + im["scale_type"])
        if im["tile"]:
            p.append("TileSize=" + udim2(im["tile"][0], 0, im["tile"][1], 0))
    parts = ["n=" + lstr(pn["name"]), 'c="%s"' % cls, "a={F2R=%s}" % lstr(pn["figma_id"] or ""), "p={%s}" % ",".join(p)]
    mods = []
    if pn["corner"]:
        mods.append('{c="UICorner",p={CornerRadius=UDim.new(%s,0)}}' % num(pn["corner"]))
    if pn["padding"]:
        l, r, t, b = pn["padding"]
        mods.append('{c="UIPadding",p={PaddingLeft=UDim.new(%s,0),PaddingRight=UDim.new(%s,0),PaddingTop=UDim.new(%s,0),PaddingBottom=UDim.new(%s,0)}}' % (num(l), num(r), num(t), num(b)))
    if pn["aspect"]:
        mods.append('{c="UIAspectRatioConstraint",p={AspectRatio=%s,DominantAxis=Enum.DominantAxis.Width}}' % num(pn["aspect"]))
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
                   "StrokeSizingMode=Enum.StrokeSizingMode.FixedSize"]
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

local SCREEN = "{screen}"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "{backup}"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "{file} : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`{file} : place {{game.PlaceId}} refusée (seulement le DEV {{DEV_PLACE_ID}} ou le LAB {{LAB_PLACE_ID}}).`
)

-- IDs d'image : "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {{
{img_table}
}}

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
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	for _, s in SPEC do
		build(s, gui)
	end
	gui.Parent = StarterGui
	print(`[F2R] {{SCREEN}} construit : {{total}} instances, Enabled = false. Images sans ID : {{if #missing == 0 then "aucune" else table.concat(missing, ", ")}}`)
	if #missing > 0 then
		warn("[F2R] publier ces images (data/images/<clé>.png) puis remplir IMG, sinon elles restent vides.")
	end
end
'''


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
    ap.add_argument("--classes", help='JSON nom de calque -> classe Roblox (ex. {"DailyClaimButton":"TextButton"})')
    ap.add_argument("--ref-width", type=float)
    ap.add_argument("--date", default=datetime.date.today().isoformat())
    a = ap.parse_args()

    data = P.load(a.json)
    data["meta"]["screen"] = a.screen
    calib = json.load(open(a.calib, encoding="utf-8")) if a.calib else None
    classes = json.load(open(a.classes, encoding="utf-8")) if a.classes else None
    images = json.load(open(a.images, encoding="utf-8")) if a.images else {}
    root, ctx = P.build_plan(data, a.image_dir, calib, a.ref_width, classes)

    img_lines, published, to_publish = [], [], []
    for key in sorted(ctx.images):
        info = ctx.images[key]
        known = images.get(key, {})
        iid = str(known.get("id", "") or "")
        names = ", ".join(sorted(info["names"]))
        img_lines.append('\t["%s"] = %s, -- %s%s' % (key, lstr("rbxassetid://" + iid) if iid else '""', names,
                                                     " (caché dans la maquette)" if not info["visible"] else ""))
        if iid:
            published.append("--   %s = rbxassetid://%s : %s (%s)" % (key, iid, known.get("name", names), known.get("source", "")))
        else:
            sz = ctx.image_size(key)
            to_publish.append("--   %s : %s%s -> data/images/%s.png%s" % (key, names, " %dx%d" % sz if sz else "", key,
                                                                          " (calque caché : inutile)" if not info["visible"] else ""))
    images_doc = "-- IMAGES À PUBLIER (ID manquant, Clément publie ; fichier PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :\n"
    images_doc += "\n".join(to_publish) if to_publish else "--   (aucune)"
    images_doc += "\n-- IMAGES DÉJÀ PUBLIÉES (IDs réutilisés, lus dans le DEV ou les scripts du dépôt) :\n"
    images_doc += "\n".join(published) if published else "--   (aucune)"
    images_doc += "\n--"

    body = ",\n\t".join(spec(k, 0) for k in root["kids"])
    meta = data["meta"]
    out = TEMPLATE.format(
        file=os.path.basename(a.out), figma_file=meta.get("file"), root_id=meta["rootId"], root_name=meta["name"],
        fw=int(meta["w"]), fh=int(meta["h"]), screen=a.screen, backup=a.date + "_UI_F2R_Daily", images_doc=images_doc,
        img_table="\n".join(img_lines), spec=body)
    with open(a.out, "w", encoding="utf-8", newline="\n") as f:
        f.write(out)
    n = sum(1 for _ in P.walk(root)) - 1
    print("écrit %s : %d instances, %d octets" % (a.out, n, len(out.encode("utf-8"))))
    print("fusions calque-texte -> TextLabel :", len(ctx.merged))
    for msg, c in sorted(ctx.warnings.items()):
        print("  non géré / à vérifier (%d) : %s" % (c, msg))
    for key in sorted(ctx.images):
        if not images.get(key, {}).get("id"):
            print("  image sans ID :", key, sorted(ctx.images[key]["names"]))


if __name__ == "__main__":
    main()
