# Vue « DEV seulement » (PLAN-001, idée n° 1 de ChatGPT le 13/12) : liste les interrupteurs de Config/Features allumés
# dans le DEV (X_Dev = true) et éteints en PROD (X = false), avec la demande L-NNN citée dans leur commentaire et les tests
# T-NNN de la liaison qui les citent. Lit origin/main (rien de local), écrit docs/claude/DEV_SEULEMENT.md.
# Lancer depuis le dépôt :  python -I tools/clement/dev_seulement.py
import re, subprocess, io, sys, datetime

def show(path):
    return subprocess.run(["git", "show", "origin/main:" + path], capture_output=True, check=True).stdout.decode("utf-8")

feat = show("src/shared/Config/Features.luau").splitlines()
liaison = show("docs/Liaison-Code-Visuel.md").splitlines()
vals, comments = {}, {}
buf = []
for line in feat:
    m = re.match(r"^\s*([A-Za-z0-9_]+)\s*=\s*(true|false)\s*,", line)
    if m:
        vals[m.group(1)] = m.group(2)
        comments[m.group(1)] = " ".join(buf)
        buf = []
    elif line.strip().startswith("--"):
        buf.append(line.strip()[2:].strip())
    elif line.strip() == "":
        buf = []
tests = [l for l in liaison if re.match(r"^- T-\d+", l)]
rows = []
for k in sorted(vals):
    if k.endswith("Dev") or vals.get(k) != "false" or vals.get(k + "Dev") != "true":
        continue
    com = comments.get(k, "")
    lref = sorted(set(re.findall(r"L-\d+", com)), key=lambda s: int(s[2:]))
    what = re.sub(r"\s+", " ", com)[:180].replace("|", "/")
    tids = [re.match(r"^- (T-\d+)", t).group(1) for t in tests if re.search(r"\b" + re.escape(k) + r"(Dev)?\b", t)]
    rows.append((k, ", ".join(lref[:3]), what, ", ".join(tids[:4]) or "aucun test qui le cite"))
out = io.StringIO()
out.write("# Interrupteurs allumés dans le DEV et éteints en PROD\n\n")
out.write("Généré par `tools/clement/dev_seulement.py` le %s depuis origin/main (Config/Features + liste « Tests à faire » de la liaison). "
          "Une ligne = une fonction faite et visible dans le DEV, invisible en PROD tant que Cantin ne l'allume pas (décision C2).\n\n"
          % datetime.datetime.now().strftime("%d/%m/%Y %H:%M"))
out.write("**%d interrupteurs** ; **%d tests** dans la liste ; %d interrupteurs sans test qui les cite.\n\n"
          % (len(rows), len(tests), sum(1 for r in rows if r[3].startswith("aucun"))))
out.write("| Interrupteur | Demande | Ce que c'est (début du commentaire du code) | Tests |\n| --- | --- | --- | --- |\n")
for r in rows:
    out.write("| `%s` | %s | %s | %s |\n" % r)
io.open("docs/claude/DEV_SEULEMENT.md", "w", encoding="utf-8", newline="\n").write(out.getvalue())
print(len(rows), "interrupteurs ;", len(tests), "tests")
