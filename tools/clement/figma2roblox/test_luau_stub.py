#!/usr/bin/env python
"""test_luau_stub.py : exécute un script généré avec de faux Instance/Enum/UDim2 pour vérifier, hors Studio, que
la syntaxe passe ET que le constructeur crée bien toute la hiérarchie.
  python -I test_luau_stub.py ../f2r_ui015_daily.luau [chemin/luau.exe]
Rien de Roblox n'est testé ici (propriétés inconnues, rendu) : seulement la forme du script."""
import os
import re
import subprocess
import sys
import tempfile

STUB = r'''
warn = warn or print
local function mk(name) return function(...) return {kind = name, ...} end end
UDim2 = {new = mk("UDim2")}
UDim = {new = mk("UDim")}
Vector2 = {new = mk("Vector2")}
Color3 = {fromHex = mk("Color3")}
ColorSequence = {new = mk("ColorSequence")}
ColorSequenceKeypoint = {new = mk("CSK")}
NumberSequence = {new = mk("NumberSequence")}
NumberSequenceKeypoint = {new = mk("NSK")}
Font = {new = mk("Font")}
Enum = setmetatable({}, {__index = function(_, a) return setmetatable({}, {__index = function(_, b) return a .. "." .. b end}) end})
local GUI = {Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true}
local BTN = {TextButton = true, ImageButton = true}
local created = 0
local classes = {}
local function new(cls)
	local t = {ClassName = cls, Children = {}, Attrs = {}}
	setmetatable(t, {__newindex = function(self, k, v)
		rawset(self, k, v)
		if k == "Parent" and v then table.insert(v.Children, self) end
	end})
	t.IsA = function(self, c) return c == cls or (c == "GuiObject" and GUI[cls] == true) or (c == "GuiButton" and BTN[cls] == true) end
	t.SetAttribute = function(self, k, v) self.Attrs[k] = v end
	t.Clone = function(self) return new(cls) end
	t.Destroy = function() end
	t.FindFirstChild = function(self, n) for _, c in self.Children do if c.Name == n then return c end end return nil end
	created += 1
	classes[cls] = (classes[cls] or 0) + 1
	return t
end
Instance = {new = new}
local services = {}
local function svc(n) if not services[n] then services[n] = new("Service"); services[n].Name = n end return services[n] end
services.RunService = new("Service"); services.RunService.IsEdit = function() return true end
game = {PlaceId = 97573431489081, GetService = function(_, n) return svc(n) end}
local function depth(t, d) local m = d for _, c in t.Children do m = math.max(m, depth(c, d + 1)) end return m end
local function names(t, acc) acc[t.Name or t.ClassName] = true for _, c in t.Children do names(c, acc) end return acc end
STUB_REPORT = function()
	local sg = services.StarterGui
	local gui = sg:FindFirstChild("%SCREEN%")
	print(("STUB : %d instances créées ; ScreenGui trouvé : %s ; profondeur %d"):format(created, tostring(gui ~= nil), gui and depth(gui, 0) or -1))
	if gui then
		local n = names(gui, {})
		for _, want in {"Root", "Window", "DailyClaimButton", "Day1", "Day7", "DayLabel", "RewardName", "Tabs", "DailyTab"} do
			print("  nom présent :", want, n[want] == true)
		end
		print("  Enabled =", tostring(gui.Enabled))
	end
	local keys = {}
	for k, v in classes do table.insert(keys, k .. "=" .. v) end
	table.sort(keys)
	print("  classes :", table.concat(keys, " "))
end
'''


def main():
    src = sys.argv[1]
    luau = sys.argv[2] if len(sys.argv) > 2 else r"C:/Users/Charment/.rokit/tool-storage/luau-lang/luau/0.743.0/luau.exe"
    code = open(src, encoding="utf-8").read()
    screen = re.search(r'local SCREEN = "([^"]+)"', code).group(1)
    code = code.replace("local DRY_RUN = true", "local DRY_RUN = false")
    full = STUB.replace("%SCREEN%", screen) + "\n" + code + "\nSTUB_REPORT()\n"
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "stub_test.luau")
        open(p, "w", encoding="utf-8").write(full)
        r = subprocess.run([luau, p], capture_output=True, text=True, encoding="utf-8")
    print(r.stdout)
    print(r.stderr)
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()
