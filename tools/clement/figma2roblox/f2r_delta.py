# f2r_delta.py : mise à jour d'une extraction Figma SANS tout relire (14/12 nuit).
# Le retour de use_figma passe par la conversation : un écran de 500 Ko ne tient pas. Ici on envoie à Figma la liste « id -> empreinte » de
# l'extraction qu'on a déjà ; Figma ne renvoie que les nœuds changés, nouveaux ou déplacés dans l'ordre, et la liste des nœuds retirés.
# Usage : python -I -X utf8 f2r_delta.py code <raw.json> <ROOT_ID> [prune,prune] > code.js   (à coller dans use_figma)
#         python -I -X utf8 f2r_delta.py apply <raw.json> <delta.json> <sortie.json>
import sys, json

def fnv(s):
    h = 0x811c9dc5
    b = s.encode("utf-16-le")
    for i in range(0, len(b), 2):
        h ^= b[i] | (b[i + 1] << 8)
        h = (h * 0x01000193) & 0xFFFFFFFF
    return h

def own_str(n):
    return json.dumps({k: v for k, v in n.items() if k != "children"}, ensure_ascii=False, separators=(",", ":"))

def hx(h, n):
    return ("%08x" % h)[:n]

def node_h(n):
    kids = n.get("children") or []
    return hx(fnv(own_str(n) + "|" + ",".join(k["id"] for k in kids)), 5)

def build_map(tree):
    out = []; prev = [None, 0]
    def rec(n):
        pre, num = n["id"].split(":")
        num = int(num)
        if prev[0] == pre and 0 <= num - prev[1] < 1000:
            e = "+%d,%s" % (num - prev[1], node_h(n))
        else:
            e = "%s:%d,%s" % (pre, num, node_h(n))
        prev[0] = pre; prev[1] = num
        out.append(e)
        for k in n.get("children") or []: rec(k)
    rec(tree)
    return ";".join(out)

JS = r'''
const MAP = "%MAP%";
const AF = Object.getPrototypeOf(async function(){}).constructor;
const src = figma.root.getSharedPluginData("f2r_tool","ex");
const a = '  if (n.visible === false) o.hidden = true;\n';
const patched = src.replace(a, a + '  if (n.constraints) { if (n.constraints.horizontal !== "MIN") o.ch = n.constraints.horizontal; if (n.constraints.vertical !== "MIN") o.cv = n.constraints.vertical; }\n');
const fn = new AF("ROOT_ID","PRUNE", patched.replace("const size = JSON.stringify(result).length;", "const size = 0;"));
const full = await fn("%ROOT%", %PRUNE%);
const fnv = (s) => { let h = 0x811c9dc5; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; } return h >>> 0; };
const hx = (h, n) => ("00000000" + h.toString(16)).slice(-8).slice(0, n);
const known = {}; let pp = null, pn = 0;
for (const e of MAP.split(";")) { const [i, h] = e.split(","); let id; if (i[0] === "+") { pn += +i.slice(1); id = pp + ":" + pn; } else { const q = i.split(":"); pp = q[0]; pn = +q[1]; id = i; } known[id] = h; }
const changed = [], seen = {}, added = [];
function own(n) { const o = {}; for (const k of Object.keys(n)) if (k !== "children") o[k] = n[k]; return o; }
function markAll(n) { seen[n.id] = 1; for (const c of n.children || []) markAll(c); }
function rec(n, parent) {
  seen[n.id] = 1;
  const kids = n.children || [];
  const k = known[n.id];
  if (!k) { added.push({ parent: parent, node: n }); for (const c of kids) markAll(c); return; }
  const h = hx(fnv(JSON.stringify(own(n)) + "|" + kids.map(c => c.id).join(",")), 5);
  if (k !== h) changed.push({ id: n.id, own: own(n), kids: kids.map(c => c.id) });
  for (const c of kids) rec(c, n.id);
}
rec(full.tree, null);
const removed = Object.keys(known).filter(id => !seen[id]);
const res = { meta: full.meta, images: full.images, changed, added, removed };
res.meta.bytes = JSON.stringify(res).length;
return res;
'''

def code(raw_path, root_id, prune=None):
    """Code court pour use_figma : le script commun est dans la donnée partagée f2r_tool/dl ; seule la carte change."""
    d = json.load(open(raw_path, encoding="utf-8"))
    m = build_map(d["tree"])
    return ('const AF = Object.getPrototypeOf(async function(){}).constructor;\n'
            'const f = new AF("MAP","ROOT","PRUNE", figma.root.getSharedPluginData("f2r_tool","dl"));\n'
            'return await f("%s", "%s", %s);' % (m, root_id, json.dumps(prune or [])))

def apply(raw_path, delta_path, out_path):
    d = json.load(open(raw_path, encoding="utf-8"))
    dl = json.load(open(delta_path, encoding="utf-8"))
    idx = {}
    def reg(n):
        idx[n["id"]] = n
        for k in n.get("children") or []: reg(k)
    reg(d["tree"])
    # 1. nœuds changés : propriétés propres remplacées, liste d'enfants remise dans l'ordre de Figma
    kidsof = {}
    for c in dl["changed"]:
        n = idx[c["id"]]
        old = {k["id"]: k for k in n.get("children") or []}
        n.clear(); n.update(c["own"])
        kidsof[c["id"]] = (c["kids"], old)
    # 2. nœuds ajoutés (avec leur sous-arbre)
    new = {a_["node"]["id"]: a_["node"] for a_ in dl["added"]}
    for nid, nd in new.items(): reg(nd)
    # 3. reconstitution des listes d'enfants des nœuds changés
    for pid, (ids, old) in kidsof.items():
        p = idx[pid]
        kids = []
        for i in ids:
            if i in old: kids.append(old[i])
            elif i in new: kids.append(new[i])
            elif i in idx: kids.append(idx[i])   # déplacé depuis un autre parent
        if kids: p["children"] = kids
        else: p.pop("children", None)
    d["images"].update(dl.get("images") or {})
    d["meta"] = dl["meta"]
    json.dump(d, open(out_path, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print("changés %d, ajoutés %d, retirés %d" % (len(dl["changed"]), len(dl["added"]), len(dl["removed"])))
    return d

if __name__ == "__main__":
    if sys.argv[1] == "code":
        sys.stdout.write(code(sys.argv[2], sys.argv[3], sys.argv[4].split(",") if len(sys.argv) > 4 else None))
    elif sys.argv[1] == "apply":
        apply(sys.argv[2], sys.argv[3], sys.argv[4])
