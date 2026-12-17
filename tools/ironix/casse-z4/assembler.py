#!/usr/bin/env python3
# L-953, raccord Z4 : assemble src/shared/StoreSmash/SurfacesZ4.luau depuis le journal de Studio (sortie de lire-mcp.luau :
# lignes « SASZ4|<passe>|<identifiant>|<i>|<n>|<morceau>|FIN »). Les données ne passent jamais par une conversation.
#   python -I assembler.py <journal Studio .log> <passe> <fichier de sortie>
import sys, re, base64
log, run, out = sys.argv[1], sys.argv[2], sys.argv[3]
pat = re.compile(r"SASZ4\|" + re.escape(run) + r"\|(\d+)\|(\d+)\|(\d+)\|([A-Za-z0-9+/=]*)\|FIN")
parts = {}
with open(log, "r", encoding="utf-8", errors="replace") as fh:
    for line in fh:
        m = pat.search(line)
        if m:
            key, i, n, chunk = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4)
            parts.setdefault(key, {"n": n, "c": {}})["c"][i] = chunk
data = {}
for key, p in parts.items():
    assert len(p["c"]) == p["n"], f"{key} : {len(p['c'])} morceaux sur {p['n']}"
    v = "".join(p["c"][i] for i in range(1, p["n"] + 1))
    raw = base64.b64decode(v, validate=True)
    assert raw[:4] == b"\x28\xb5\x2f\xfd", f"{key} : pas une trame zstd"
    data[key] = v
assert len(data) == 30, f"{len(data)} entrées (30 attendues)"
lines = [
    "--!strict",
    "-- GÉNÉRÉ (L-953, raccord Z4 de Clément) : ne pas modifier à la main, ne pas versionner (.gitignore : données de",
    "-- géométrie de la carte, Clément préfère ne pas les diffuser sur le dépôt). Produit par tools/ironix/casse-z4 (README),",
    "-- en lecture seule, par le PreparerZ4 de Clément sur la Zone_4 du DEV : 30 maillages de Mammoth Mart et RexCo,",
    "-- 1 984 cellules. Lu par Shared/StoreSmash/Contacts (bloc ADAPT (6)) qui en fait le dossier SurfacesZ4 de PanneauxZ4.",
    "-- Absent ou incomplet : la casse R2 (Features.StoreSmashZ4).",
    "return {",
]
for key in sorted(data):
    lines.append(f'\t["{key}"] = "{data[key]}",')
lines.append("}")
with open(out, "w", encoding="utf-8", newline="\n") as fh:
    fh.write("\n".join(lines) + "\n")
print(f"{out} : {len(data)} entrées, {sum(len(v) for v in data.values())} caractères")
