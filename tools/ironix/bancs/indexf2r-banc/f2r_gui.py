# f2r_gui.py (banc indexf2r, L-910, L-917) : lit la table SPEC de l'écran validé de Clément (tools/clement/f2r_ui_index_code_pret.luau,
# ou f2r_ui_index_pret.luau avec les aperçus) et écrit une fonction Luau <nom>(parent, screenName) (buildIndexF2RGui par défaut) pour le faux Roblox du banc : mêmes noms, mêmes classes,
# même arbre, mêmes Visible, Text, Size, Position, ImageColor3, BackgroundColor3 ; images posées (placeholder), UIGridLayout
# et UIGradient gardés (dégradé neutre), autres objets sans nom (UIStroke, UICorner…) laissés de côté.
#   python f2r_gui.py <pret.luau> <sortie.luau> [nom de la fonction]
import re
import sys


def matching(text, start):
    """Indice de l'accolade fermante qui répond à text[start] == '{' (chaînes "…" sautées)."""
    depth = 0
    i = start
    in_str = False
    while i < len(text):
        ch = text[i]
        if in_str:
            if ch == "\\":
                i += 2
                continue
            if ch == '"':
                in_str = False
        elif ch == '"':
            in_str = True
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError("accolade sans fin")


def entries(text):
    """Entrées { … } de premier niveau d'une liste."""
    out = []
    i = 0
    while True:
        j = text.find("{", i)
        if j < 0:
            return out
        k = matching(text, j)
        out.append(text[j + 1 : k])
        i = k + 1


def field_block(body, name):
    """Contenu du bloc name={…} de premier niveau de l'entrée."""
    depth = 0
    in_str = False
    i = 0
    while i < len(body):
        ch = body[i]
        if in_str:
            if ch == '"':
                in_str = False
        elif ch == '"':
            in_str = True
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
        elif depth == 0 and body.startswith(name + "={", i) and (i == 0 or body[i - 1] in ",{ \t\n"):
            k = matching(body, i + len(name) + 1)
            return body[i + len(name) + 2 : k]
        i += 1
    return None


def props(p):
    out = []
    if p is None:
        return out
    if re.search(r"\bVisible=false", p):
        out.append("Visible = false")
    m = re.search(r'\bText="((?:[^"\\]|\\.)*)"', p)
    if m:
        out.append('Text = "%s"' % m.group(1))
    for key in ("Size", "Position"):
        m = re.search(r"\b%s=UDim2\.new\(([^)]*)\)" % key, p)
        if m:
            out.append("%s = UDim2.new(%s)" % (key, m.group(1)))
    for key in ("ImageColor3", "BackgroundColor3", "TextColor3"):
        m = re.search(r'\b%s=Color3\.fromHex\("(#[0-9a-fA-F]{6})"\)' % key, p)
        if m:
            out.append('%s = Color3.fromHex("%s")' % (key, m.group(1)))
    if re.search(r"\bImage=\(IMG\[", p):
        out.append('Image = "rbxassetid://1"')
    return out


counter = [0]


def emit(body, parent, lines):
    n = re.match(r'\s*n="([^"]*)"', body)
    c = re.search(r'\bc="([^"]*)"', body)
    cls = c.group(1) if c else None
    if n is None and cls not in ("UIGridLayout", "UIGradient"):
        return
    counter[0] += 1
    var = "i%d" % counter[0]
    fields = []
    if n:
        fields.append('Name = "%s"' % n.group(1))
    if cls == "UIGradient":
        fields.append("Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.5, 0.5, 0.5))")
    elif cls != "UIGridLayout":
        fields += props(field_block(body, "p"))
    lines.append('\tlocal %s = make("%s", { %s }, %s)' % (var, cls, ", ".join(fields), parent))
    kids = field_block(body, "k")
    if kids:
        for child in entries(kids):
            emit(child, var, lines)


def main():
    src, dst = sys.argv[1], sys.argv[2]
    fn = sys.argv[3] if len(sys.argv) > 3 else "buildIndexF2RGui"
    text = open(src, encoding="utf-8").read()
    start = text.index("local SPEC = {")
    brace = text.index("{", start)
    spec = text[brace + 1 : matching(text, brace)]
    lines = [
        "--!nocheck",
        "-- GÉNÉRÉ par f2r_gui.py (banc indexf2r) depuis l'écran validé de Clément : ne pas modifier.",
        "function %s(parent, screenName)" % fn,
        '\tlocal gui = make("ScreenGui", { Name = screenName or "UI_Index_F2R", Enabled = false, ResetOnSpawn = false })',
    ]
    for entry in entries(spec):
        emit(entry, "gui", lines)
    lines += ["\tif parent then", "\t\tgui.Parent = parent", "\tend", "\treturn gui", "end", "%s_INSTANCES = %d" % (fn, counter[0]), ""]
    open(dst, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
    print("f2r_gui.py : %d instances" % counter[0])


main()
