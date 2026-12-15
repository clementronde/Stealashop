# f2r_grab.py : récupère dans le journal de la session les résultats de figma_extract.js (use_figma) et les écrit dans data/.
# Le résultat d'un use_figma est lu en entier dans le journal : rien n'est recopié à la main.
# Usage : python -I -X utf8 f2r_grab.py <journal.jsonl> --list
#         python -I -X utf8 f2r_grab.py <journal.jsonl> --nth -1 --key a --out data/x.json
# --nth N : N-ième résultat contenant un extrait (0 = premier, -1 = dernier) ; --key : clé de l'objet si le retour en regroupe plusieurs.
import argparse, json, sys

def results(path):
    out = []
    for line in open(path, encoding="utf-8"):
        try:
            rec = json.loads(line)
        except ValueError:
            continue
        msg = rec.get("message") or {}
        content = msg.get("content")
        if not isinstance(content, list):
            continue
        for blk in content:
            if blk.get("type") != "tool_result":
                continue
            c = blk.get("content")
            texts = [c] if isinstance(c, str) else [x.get("text", "") for x in (c or []) if isinstance(x, dict)]
            for t in texts:
                if '"meta":{"file"' in t:
                    out.append(t)
    return out

def parse(t):
    i = t.index("{")
    dec = json.JSONDecoder()
    obj, _ = dec.raw_decode(t[i:])
    return obj

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("log")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--nth", type=int, default=-1)
    ap.add_argument("--key")
    ap.add_argument("--out")
    a = ap.parse_args()
    rs = results(a.log)
    if a.list:
        for n, t in enumerate(rs):
            try:
                o = parse(t)
                if "meta" not in o:
                    o = {k: v for k, v in o.items()}
                    keys = list(o.keys())
                    print(n, len(t), "clés", keys, [o[k]["meta"]["rootId"] + " " + o[k]["meta"]["name"] for k in keys if isinstance(o[k], dict) and "meta" in o[k]])
                else:
                    print(n, len(t), o["meta"]["rootId"], o["meta"]["name"])
            except Exception as e:
                print(n, len(t), "illisible", e)
        sys.exit(0)
    o = parse(rs[a.nth])
    if a.key:
        o = o[a.key]
    json.dump(o, open(a.out, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print("écrit", a.out, o["meta"]["rootId"], o["meta"]["name"], o["meta"]["bytes"])
