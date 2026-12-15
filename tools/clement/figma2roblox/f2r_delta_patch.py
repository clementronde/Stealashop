"""Reporte un delta Figma sur un fichier déjà préparé (propriétés ajoutées par la préparation conservées).
Usage : python -I -X utf8 f2r_delta_patch.py <ancien_brut.json> <delta.json> <fichier_prepare.json>
Pour chaque nœud changé : seules les propriétés qui diffèrent entre l'ancien brut et le nouveau sont reportées
(les clés posées par la préparation, comme cls ou fit, restent). Nœuds ajoutés / retirés : signalés, jamais devinés."""
import sys, json

def idx(tree):
    o = {}
    def r(n):
        o[n["id"]] = n
        for c in n.get("children") or []: r(c)
    r(tree)
    return o

def main(old_p, delta_p, prep_p):
    old = idx(json.load(open(old_p, encoding="utf-8"))["tree"])
    dl = json.load(open(delta_p, encoding="utf-8"))
    pd = json.load(open(prep_p, encoding="utf-8"))
    prep = idx(pd["tree"])
    n_set = n_miss = 0
    root_id = json.load(open(old_p, encoding="utf-8"))["tree"]["id"]   # la racine d'une extraction est en (0,0) : sa position dans le composite ne change jamais ici
    for c in dl["changed"]:
        i = c["id"]; new = c["own"]
        if i not in prep or i not in old:
            n_miss += 1; print("absent :", i, new.get("name")); continue
        o = {k: v for k, v in old[i].items() if k != "children"}
        p = prep[i]
        for k in set(o) | set(new):
            if k == "children" or (i == root_id and k in ("x", "y")): continue
            if o.get(k) != new.get(k):
                if k in new: p[k] = new[k]
                else: p.pop(k, None)
                n_set += 1
    for a in dl.get("added", []):
        print("AJOUTÉ (à traiter à la main) :", a["parent"], a["node"]["id"], a["node"].get("name"))
    for r in dl.get("removed", []):
        print("RETIRÉ (à traiter à la main) :", r)
    json.dump(pd, open(prep_p, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print("champs reportés %d, nœuds absents %d" % (n_set, n_miss))

if __name__ == "__main__":
    main(*sys.argv[1:4])
