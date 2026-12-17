"""compare_boites.py : contrôle structurel d'une carte (composant) entre deux relevés, au même état (chantier F2R, 17/12).

Reprend le comparateur proposé par l'autre IA (kit « RoundStone-UI-v26 », comparer.py), avec trois corrections :
  - la visibilité se compare À L'INTÉRIEUR de la carte : la carte elle-même peut être cachée (un Template l'est toujours, c'est la
    seule référence qui partage les identifiants F2R d'un clone) ; le kit refusait alors toute comparaison (« référence masquée ») ;
  - --apparier-ordre (sur demande seulement) : des frères de même nom dont les identifiants F2R diffèrent (aperçu Preview_n de
    Clément contre clone du jeu) sont appariés dans l'ordre du relevé, et le rapport le dit ; sans l'option : INCOMPLET (kit) ;
  - sortie en UTF-8 (console Windows).
Appariement (consigne de Cantin, 17/12) : d'abord la clé fonctionnelle de l'offre (Card_<Key>) et la variante artistique
(table offre → variante) pour choisir les cartes, puis les identifiants F2R pour les éléments ; l'ordre du relevé seulement
sur demande explicite (--apparier-ordre), signalé élément par élément, et jamais tenu pour une validation.
Sources acceptées : JSON de spec_boxes.py (étape B, constructeur) ou bloc @@F2R@@ … @@FIN@@ de releve_boites_f2r.luau (étapes D, E).
Chemins : « /Root/… » (séparateur /). Chaque géométrie est ramenée à la largeur de SA carte (seuil 2 % par défaut).
Contrôles : nombre d'éléments par chemin (manquant, en plus), classe, visibilité locale, visibilité dans la carte, texte coupé
(TextFits du rendu), géométrie, image (entre deux relevés Studio). Non contrôlés : contenu dynamique, couleurs, pixels, clic,
recouvrement. Codes : 0 = aucun écart contrôlé, 1 = écarts, 2 = INCOMPLET (référence ambiguë, relevé tronqué, identifiants
impossibles à distinguer, usage invalide).
  python -I compare_boites.py --ref b.json --ref-card "GamepassesSection/Grid/Template" --got releve_E.txt --got-card "Card_FastOpen"
"""
import argparse, collections, json, math, sys
from pathlib import Path


def need(ok, msg):
    if not ok:
        raise ValueError(msg)


def load(path):
    s = Path(path).read_text(encoding="utf-8-sig").strip()
    if s.startswith("["):
        rows = json.loads(s)
        for r in rows:
            r.setdefault("vis", r.get("visible"))
    else:
        need(s.count("@@F2R@@") == s.count("@@FIN@@") == 1, "un seul relevé complet requis (@@F2R@@ … @@FIN@@)")
        _, tail = s.split("@@F2R@@")
        need("@@FIN@@" in tail, "bornes inversées")
        header, *rows = map(json.loads, tail.split("@@FIN@@")[0].strip().splitlines())
        need(header.get("stage") in ("D", "E") and header.get("enabled") is True and header.get("count") == len(rows)
             and header.get("rootW", 0) > 0 and header.get("rootH", 0) > 0, "en-tête du relevé incomplet ou nombre de lignes faux (relevé tronqué ?)")
        print("relevé", {k: header[k] for k in ("screen", "stage", "count", "rootW", "rootH") if k in header})
    need(isinstance(rows, list) and rows, "liste vide")
    return rows


def select(rows, suffix):
    target = "/" + suffix.strip("/")
    roots = [r for r in rows if r["path"].endswith(target)]
    need(len(roots) == 1, "carte absente ou ambiguë %s (%d trouvée(s))" % (target, len(roots)))
    b = roots[0]
    need(b["w"] > 0 and b["h"] > 0, "carte sans dimension")
    by_path = collections.defaultdict(list)
    for r in rows:
        if r["path"] == b["path"] or r["path"].startswith(b["path"] + "/"):
            by_path[r["path"]].append(r)
    result = collections.defaultdict(list)
    for r in rows:
        if not r["path"].startswith(b["path"] + "/"):
            continue
        rel = r["path"][len(b["path"]) + 1:]
        need(all(isinstance(r.get(k), (int, float)) and math.isfinite(r[k]) for k in ("x", "y", "w", "h")), rel + " : valeur non finie")
        need(r.get("cls") and type(r.get("vis")) is bool, rel + " : classe ou visibilité absente")
        # visible dans la carte : lui et chacun de ses ancêtres sous la carte (un ancêtre de même chemin doublé = ambigu)
        inside = r["vis"]
        parts = rel.split("/")
        for i in range(1, len(parts)):
            anc = by_path.get(b["path"] + "/" + "/".join(parts[:i]), [])
            need(len(anc) >= 1, rel + " : parent absent du relevé")
            if len(anc) == 1:
                inside = inside and anc[0]["vis"]
            elif not all(a["vis"] for a in anc) and any(a["vis"] for a in anc):
                inside = None  # ancêtres homonymes de visibilités différentes : non décidable
        r["_inside"] = inside
        result[rel].append(r)
    need(len(result) >= 1, "aucun enfant mesurable")
    return b, result


def check(ref, got, rc, gc, tol=.02, order=False):
    a, A = select(ref, rc)
    b, B = select(got, gc)
    need(0 <= tol < 1, "seuil non valide")
    issues, notes = [], []
    if not b.get("vis", True):
        notes.append("carte relevée cachée (modèle) : visibilités comparées dans la carte")

    def box(r, base):
        return [(r["x"] - base["x"]) / base["w"], (r["y"] - base["y"]) / base["w"], r["w"] / base["w"], r["h"] / base["w"]]

    for name in sorted(set(A) | set(B)):
        left, right = A[name], B[name]
        if len(left) != len(right):
            issues.append("%s : nombre %d -> %d (%s)" % (name, len(left), len(right), "manquant" if len(right) < len(left) else "en plus"))
            continue
        if len(left) > 1:
            ids_l = [r.get("f2r") for r in left]
            ids_r = [r.get("f2r") for r in right]
            unique = all(ids_l) and len(set(ids_l)) == len(ids_l) and all(ids_r) and len(set(ids_r)) == len(ids_r)
            if unique and set(ids_l) == set(ids_r):
                rmap = {r["f2r"]: r for r in right}
                pairs = [(x, rmap[x["f2r"]]) for x in left]
            elif order:
                pairs = list(zip(left, right))
                notes.append("%s : %d homonymes appariés dans l'ordre du relevé (--apparier-ordre)" % (name, len(left)))
            else:
                need(False, name + " : homonymes sans identifiants F2R uniques et concordants (référence du même modèle, ou --apparier-ordre)")
        else:
            pairs = [(left[0], right[0])]
        for x, y in pairs:
            key = name + (" [%s]" % y.get("f2r") if len(left) > 1 else "")
            if x["cls"] != y["cls"]:
                issues.append(key + " : classe " + x["cls"] + " -> " + y["cls"])
            if x["vis"] != y["vis"]:
                issues.append(key + " : visibilité locale %s -> %s" % (x["vis"], y["vis"]))
            if x["_inside"] is None or y["_inside"] is None:
                need(False, key + " : visibilité dans la carte non décidable (ancêtres homonymes)")
            if x["_inside"] != y["_inside"]:
                issues.append(key + " : visibilité dans la carte %s -> %s" % (x["_inside"], y["_inside"]))
            if y["_inside"] and y.get("fits") is False:
                issues.append(key + " : texte coupé (TextFits faux)")
            d = [j - i for i, j in zip(box(x, a), box(y, b))]
            if max(abs(v) for v in d) > tol:
                issues.append(key + " : géométrie x %+.3f y %+.3f w %+.3f h %+.3f (largeurs de carte)" % tuple(d))
            if "img" in x and "img" in y and x["img"] != y["img"]:
                issues.append(key + " : image %s -> %s" % (x["img"], y["img"]))
    ratio_ref, ratio_got = a["h"] / a["w"], b["h"] / b["w"]
    if abs(ratio_ref - ratio_got) > tol:
        issues.append(". : rapport hauteur/largeur de la carte %.3f -> %.3f" % (ratio_ref, ratio_got))
    notes.append("échelle de la carte : %.3f (largeur rendu / référence)" % (b["w"] / a["w"]))
    return issues, notes


def main(argv=None):
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    p = argparse.ArgumentParser()
    for arg in ("ref", "got", "ref-card", "got-card"):
        p.add_argument("--" + arg, required=True)
    p.add_argument("--seuil", type=float, default=.02)
    p.add_argument("--apparier-ordre", action="store_true")
    args = p.parse_args(argv)
    try:
        problems, notes = check(load(args.ref), load(args.got), args.ref_card, args.got_card, args.seuil, args.apparier_ordre)
    except (ValueError, TypeError, KeyError, AttributeError, OSError, OverflowError, json.JSONDecodeError) as e:
        print("INCOMPLET :", e)
        return 2
    for n in notes:
        print("note :", n)
    for problem in problems:
        print(problem)
    print("Écarts structurels : %d (contenu, couleurs et clics à vérifier séparément)" % len(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
