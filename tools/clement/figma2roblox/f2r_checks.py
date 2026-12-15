"""Contrôles automatiques du convertisseur (règles de Clément, REGLES_CLEMENT.md, section « Contrôles automatiques »).

Appelé par f2r_convert.py après chaque génération. Retourne (erreurs, alertes) :
  erreurs : ce qui doit faire échouer la génération avec --strict (ID de Decal dans un ImageLabel, ScreenInsets autre que CoreUISafeInsets, depuis le 14/12) ;
  alertes : une liste à lire (texte sous 11 px à 667 x 317, image sans ID, nom du contrat absent, élément coupé par ClipsDescendants,
            contour Miter sur un cadre rond).
Contrôle du contrat : seulement les chemins littéraux non facultatifs de l'écran dans src/shared/Contract/UI.luau (lu sur origin/main) ;
les chemins construits en boucle (Day{n}, Marker_{n}) ne sont pas vérifiés ici.
"""
import csv, os, re, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
DECAL_CSVS = [os.path.join(HERE, "data", "f2r_images_ids.csv"),
              r"C:\Users\Charment\Documents\StealAShop-Art\Icons\Manquantes_2026-12-14\ids.csv"]


def decal_ids():
    ids = set()
    for p in DECAL_CSVS:
        if os.path.exists(p):
            for r in csv.DictReader(open(p, encoding="utf-8-sig")):
                if r.get("AssetId"):
                    ids.add(str(r["AssetId"]).strip())
    return ids


def contract_text():
    try:
        return subprocess.run(["git", "-C", REPO, "show", "origin/main:src/shared/Contract/UI.luau"], capture_output=True, text=True,
                              encoding="utf-8", timeout=20, check=True).stdout
    except Exception:
        fb = os.path.join(os.environ.get("TEMP", ""), "UI.luau")
        return open(fb, encoding="utf-8").read() if os.path.exists(fb) else ""


def _block(text, start):
    """Texte de l'accolade ouvrante à text[start] jusqu'à sa fermante."""
    depth = 0
    for i in range(start, len(text)):
        c = text[i]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return text[start:i + 1]
    return text[start:]


def contract_required(text, screen):
    """Chemins littéraux non facultatifs de l'écran (nom du contrat, sans _F2R)."""
    m = re.search(r'Name\s*=\s*"%s"' % re.escape(screen), text)
    if not m:
        return None
    tail = text[m.end():m.end() + 400]
    e = re.search(r'Elements\s*=\s*(\{|[A-Za-z_]\w*)', tail)
    if not e:
        return None
    if e.group(1) == "{":
        block = _block(text, m.end() + e.start(1))
    else:
        var = e.group(1)
        d = re.search(r'local\s+%s\s*=\s*\{' % var, text)
        if not d:
            return None
        block = _block(text, d.end() - 1)
        for ins in re.finditer(r'table\.insert\(%s,\s*\{(.*?)\}\s*\)' % var, text):
            block += "{" + ins.group(1) + "}"
    out = []
    for em in re.finditer(r'\{\s*Path\s*=\s*"([^"]+)"([^{}]*)\}', block):
        if "Optional = true" not in em.group(2):
            out.append(em.group(1))
    return out


def _has_path(root, path):
    """Chaque segment se cherche en profondeur sous le précédent (comme FindFirstChild(nom, true))."""
    nodes = [root]
    for seg in path.split("."):
        nxt = []
        for n in nodes:
            stack = list(n["kids"])
            while stack:
                k = stack.pop()
                if k["name"] == seg:
                    nxt.append(k)
                stack.extend(k["kids"])
        if not nxt:
            return False
        nodes = nxt
    return True


def _walk(n, path=""):
    yield n, path
    for k in n["kids"]:
        yield from _walk(k, path + "/" + k["name"])


def controles(root, ctx, images, screen, luau_text):
    erreurs, alertes = [], []
    # 1. texte sous 11 px à 667 x 317 ou qui déborde (relevé pendant la conversion)
    for msg, c in sorted(ctx.warnings.items()):
        if msg.startswith("texte sous 11 px") or "déborde" in msg:
            alertes.append("TEXTE : " + msg)
    # 1b. motifs en tuiles : la taille d'une tuile se mesure sur l'image d'ORIGINE de Figma (original x sf), pas sur le PNG exporté,
    # qui peut être réduit (croisillon 700 px exporté en 128 px = tuiles 5 fois trop petites, « damier »). Mesurable : la clé doit être
    # dans data/image_orig_sizes.json (figma_extract.js la relève : images[hash].iw/ih).
    try:
        import json as _j, os as _o, re as _r
        _f = _o.path.join(_o.path.dirname(_o.path.abspath(__file__)), "data", "image_orig_sizes.json")
        _orig = _j.load(open(_f, encoding="utf-8")) if _o.path.exists(_f) else {}
        for key in sorted(set(_r.findall(r'IMG\["([0-9a-z]+)"\] or ""\),(?:ImageTransparency=[0-9.]+,)?ScaleType=Enum\.ScaleType\.Tile', luau_text))):
            if key not in _orig:
                alertes.append("TUILE : %s est un motif en tuiles dont la taille d'origine Figma est inconnue (ajouter la clé à data/image_orig_sizes.json, sinon TileSize faux)" % key)
    except Exception as e:  # le contrôle ne doit jamais casser la conversion
        alertes.append("TUILE : contrôle impossible (%s)" % e)
    # 2. images : sans ID, ou ID connu comme Decal
    decals = decal_ids()
    for key in sorted(ctx.images):
        k = images.get(key, {})
        iid = str(k.get("id", "") or "")
        if iid and iid in decals:
            erreurs.append("IMAGE : %s porte l'ID %s, qui est un ID de Decal (ne charge pas dans un ImageLabel) : mettre l'ID d'image" % (key, iid))
        if not iid and not k.get("decal"):
            alertes.append("IMAGE sans ID : %s %s" % (key, sorted(ctx.images[key]["names"])))
    # 3. nom du contrat absent
    cname = re.sub(r"_F2R$", "", screen)
    req = contract_required(contract_text(), cname)
    if req is None:
        alertes.append("CONTRAT : écran %s introuvable dans src/shared/Contract/UI.luau (origin/main) : noms non vérifiés" % cname)
    else:
        for p in req:
            if not _has_path(root, p):
                alertes.append("CONTRAT : %s absent (obligatoire pour %s)" % (p, cname))
    # 4. ScreenInsets
    for m in re.finditer(r"ScreenInsets\s*=\s*Enum\.ScreenInsets\.(\w+)", luau_text):
        if m.group(1) != "CoreUISafeInsets":
            erreurs.append("ScreenInsets = %s (doit être CoreUISafeInsets : sous la barre Roblox, 14/12)" % m.group(1))
    if "ScreenInsets" not in luau_text:
        erreurs.append("ScreenInsets non posé (doit être CoreUISafeInsets)")
    # 5a. rayons (Sunburst, Rays) : ils restent DANS leur case, coupés par un cadre intérieur. Un rayon visible qui sort de son
    # parent sans qu'un cadre coupe autour est une erreur (Feedback : les rayons de BUG et IDEA dépassaient des boutons).
    def _rays(n, ox, oy, clips):
        x, y, w, h = n["box"]
        ax, ay = ox + x, oy + y
        c2 = clips + ([(ax, ay, w, h)] if n["clip"] else [])
        for k in n["kids"]:
            if not k["visible"]:
                continue
            kx, ky, kw, kh = k["box"]
            if any(s in k["name"] for s in ("Sunburst", "Rays")) and k["image"]:
                inside = any(cx - 0.75 <= ax + 0 and cy - 0.75 <= ay and cx + cw + 0.75 >= ax + w and cy + ch + 0.75 >= ay + h for cx, cy, cw, ch in c2)
                out = kx < -0.75 or ky < -0.75 or kx + kw > w + 0.75 or ky + kh > h + 0.75
                if out and not inside:
                    alertes.append("RAYONS : %s sort de sa case %s sans cadre qui coupe (ClipsDescendants sur un conteneur intérieur)" % (k["name"], n["name"]))
            _rays(k, ax, ay, c2)
    try:
        _rays(root, 0, 0, [])
    except Exception as e:
        alertes.append("RAYONS : contrôle impossible (%s)" % e)
    # 5. éléments coupés par ClipsDescendants (contours et textes seulement : les rayons et images de fond coupés par leur carte sont voulus)
    for n, path in _walk(root):
        if not n["clip"] or not n["visible"]:
            continue
        w, h = n["box"][2], n["box"][3]
        for k in n["kids"]:
            if not k["visible"]:
                continue
            x, y, kw, kh = k["box"]
            out = 0.0
            for st in k["strokes"]:
                if st.get("pos") in ("Outer", "Outside", "Border") or st.get("kind") == "border":
                    out = max(out, st.get("thick", 0) or 0)
            if (k["strokes"] or k["text"]) and (x - out < -0.75 or y - out < -0.75 or x + kw + out > w + 0.75 or y + kh + out > h + 0.75):
                alertes.append("COUPÉ : %s%s dépasse de son parent %s (ClipsDescendants)" % (path, "/" + k["name"], n["name"]))
    # 6. contour Miter sur un cadre rond
    for n, path in _walk(root):
        if (n["corner"] or 0) >= 0.45:
            for st in n["strokes"]:
                if st.get("join") == "Miter":
                    alertes.append("MITER : %s est rond (UICorner %.2f) avec un contour Miter (carré noir autour d'un rond)" % (path, n["corner"]))
    return erreurs, alertes
