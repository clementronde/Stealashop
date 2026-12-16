# Roundstone Studio : collecteur local de la V1, en lecture seule.
# Lit les sessions Claude Code de ce dépôt (et leurs sous-agents), les sessions Astra (Codex), la liaison et
# Config/Features d'origin/main, les fiches de docs/claude/taches, PLAN-001 et le vault. N'écrit qu'un fichier JSON
# dans le dossier temporaire et imprime son chemin. Lancé par l'appli Roundstone Studio :
#   python -I tools/clement/roundstone/collect.py fast    agents, nouvelles, commits (toutes les 15 s)
#   python -I tools/clement/roundstone/collect.py full    + tâches, interrupteurs, vault (toutes les 5 min)
import json, os, re, subprocess, sys, tempfile, time, glob, datetime, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
HOME = os.path.expanduser("~")
PROJ = os.path.join(HOME, ".claude", "projects", re.sub(r"[:\\/]", "-", REPO))
CODEX = os.path.join(HOME, ".codex", "sessions")
NOW = time.time()
CFG = {}
try:
    CFG = json.load(open(os.path.join(HERE, "config.json"), encoding="utf-8"))
except Exception:
    pass
VAULT = os.path.abspath(os.path.join(REPO, CFG.get("vault", "../StealAShop-Art/_Vault")))
SESSION_WINDOW = 3 * 3600      # sessions montrées si actives dans les 3 dernières heures
SUB_WINDOW = 45 * 60           # sous-agents finis montrés 45 min dans le studio
NEWS_WINDOW = 3 * 3600         # et cités dans les nouvelles pendant 3 h
MAX_SUBS = 5                   # au plus 5 sous-agents par session dans le studio
STALE = 10 * 60                # sans écriture depuis 10 min : plus « en train de travailler »


def ms(ts):
    try:
        return int(datetime.datetime.fromisoformat(ts.replace("Z", "+00:00")).timestamp() * 1000)
    except Exception:
        return None


def tail(path, size=300000):
    with open(path, "rb") as f:
        f.seek(0, 2)
        n = f.tell()
        f.seek(max(0, n - size))
        lines = f.read().decode("utf-8", "replace").splitlines()
    out = []
    for l in (lines[1:] if n > size else lines):
        try:
            o = json.loads(l)
            if isinstance(o, dict):
                out.append(o)
        except Exception:
            pass
    return out


def head_ts(path):
    try:
        with open(path, "rb") as f:
            for l in f.read(65536).decode("utf-8", "replace").splitlines():
                try:
                    t = ms(json.loads(l).get("timestamp", ""))
                    if t:
                        return t
                except Exception:
                    pass
    except Exception:
        pass
    return None


def clean(s, n=110):
    s = re.sub(r"\*\*|`|\[\[|\]\]|<[^>]+>", "", str(s or ""))
    s = re.sub(r"\s+", " ", s).strip()
    return s if len(s) <= n else s[: n - 1].rstrip() + "…"


def longtext(s, n=2600):
    """Texte gardé presque entier : retours à la ligne conservés, <br> en saut de ligne."""
    s = re.sub(r"<br ?/?>", "\n", str(s or ""))
    s = re.sub(r"[ \t]+", " ", s).strip()
    return s if len(s) <= n else s[: n - 1].rstrip() + "…"


def who_of(qui, txt=""):
    a, b = ("Clément" in qui or "Clement" in qui), ("Cantin" in qui or "Ironix" in qui)
    if a and b:
        return "both"
    if a:
        return "cl"
    if b:
        return "ca"
    return "cl" if "Clément" in txt[:200] else "ca"


def owner_of(qui, txt=""):
    """Propriétaire d'un test d'après le début de « Qui » (« Cantin, … par Clément » reste à Cantin)."""
    parts = [x.strip() for x in re.sub(r"\([^)]*\)?", "", qui).split(",")]
    if not parts or not parts[0]:
        return who_of(qui, txt)
    head = [parts[0]] + [x for x in parts[1:] if re.match(r"(puis|ou|et) ", x)]
    h = " ".join(head)
    a, b = ("Clément" in h or "Clement" in h), ("Cantin" in h or "Ironix" in h)
    return "both" if a and b else "cl" if a else "ca" if b else who_of(qui, txt)


def latest_note(key):
    files = sorted(f for f in git("ls-tree", "--name-only", "origin/main", "docs/claude/notes/").split()
                   if key in f and f.endswith(".md"))
    return files[-1] if files else ""


def tests_plan():
    """Classe de chaque test : plan de tests le plus récent (*plan_tests*), sinon tri complet (*tri-tests-complet*)."""
    plan, tri = {}, {}
    f_plan, f_tri = latest_note("plan_tests"), latest_note("tri-tests-complet")
    for f, dest in ((f_plan, plan), (f_tri, tri)):
        if not f:
            continue
        for l in git("show", "origin/main:" + f).splitlines():
            if l.startswith("| T-"):
                p = [x.strip() for x in l.strip().strip("|").split("|")]
                if len(p) >= 3:
                    dest.setdefault(p[0], p)
    return plan, tri, [f for f in (f_plan, f_tri) if f]


GRP = {"bloque": "bloqué", "seul": "sort seul", "claude": "Claude d'abord", "retrait": "à retirer", "question": "question"}


def test_state(tid, line, qui, plan, tri):
    """(groupe, raison) ; groupe vide = à jouer maintenant."""
    if re.search(r"\braté\b|test gardé|pas encore corrigé", line, re.I):
        return "bloque", "attend un correctif"
    if tid in plan:
        c, sea = plan[tid][2].lower(), (plan[tid][5] if len(plan[tid]) > 5 else "")
        d = re.search(r"\d+/\d+", c)
        if c.startswith("bloqu"):
            return "bloque", "bloqué, attend le code"
        if c.startswith("sortira seul"):
            return "seul", "sort seul" + (" le " + d.group(0) if d else "")
        if c.startswith("obsol"):
            return "retrait", "obsolète, à retirer"
        if c.startswith("claude"):
            return "claude", "Claude vérifie d'abord"
        return "", ""
    if tid in tri:
        c, quoi = re.sub(r"[*\\]", "", tri[tid][1]).upper(), " ".join(tri[tid][2:])
        if c.startswith("A_RETIRER"):
            return "retrait", "proposé au retrait (tri du 15/12)"
        if (c.startswith("DEJA_FAIT") or c.startswith("HUMAIN") and "*" in tri[tid][1]
                or c.startswith("HUMAIN") and re.search(r"[Rr]etirable[^;|]{0,24}(18|20)/12", quoi)):
            d = re.search(r"(18|20)/12", c + " " + quoi)
            d = d.group(0) if d else ("18/12" if "11/12" in quoi else "20/12" if "13/12" in quoi else "")
            return "seul", "sort seul" + (" le " + d if d else " (règle des 7 jours)")
        if c.startswith("CLAUDE"):
            return "claude", "Claude vérifie d'abord"
        if c.startswith("QUESTION"):
            return "question", "question à trancher (tri du 15/12)"
        if re.search(r"\b[Dd]épend de", quoi):
            return "bloque", "attend un élément (voir la ligne)"
    if re.search(r"\b(une fois|après la pose|après pose|après création|après le rangement)\b", qui):
        return "bloque", "attend un élément (voir Qui)"
    return "", ""


def first_sentence(s, n=90):
    s = clean(s, 400)
    m = re.match(r"(.+?[.!?])(\s|$)", s)
    return clean(m.group(1) if m else s, n)


def base(p):
    return os.path.basename(str(p or "").replace("\\", "/")) or "un fichier"


STUDIO = {"execute_luau": "exécute du Luau", "screen_capture": "fait une capture", "video_capture": "filme",
          "start_stop_play": "lance ou arrête un Play", "save_place": "enregistre la place", "multi_edit": "modifie des objets",
          "inspect_instance": "inspecte un objet", "search_game_tree": "parcourt l'arbre du jeu", "script_read": "lit un script",
          "get_console_output": "lit la sortie"}


def label(name, inp):
    """(texte de l'action, petite étiquette) pour un appel d'outil."""
    inp = inp if isinstance(inp, dict) else {}
    short = name.split("__")[-1]
    d = clean(inp.get("description"), 90)
    if name in ("Bash", "PowerShell"):
        return d or "Lance une commande", "COMMANDE"
    if name == "Read":
        return "Lit " + base(inp.get("file_path")), "LIT"
    if name in ("Edit", "Write", "NotebookEdit"):
        return "Écrit " + base(inp.get("file_path")), "ÉCRIT"
    if name in ("Grep", "Glob"):
        return "Cherche dans les fichiers", "CHERCHE"
    if name in ("Agent", "Task"):
        return "Lance un agent : " + d, "AGENT"
    if name == "Skill":
        return "Charge le savoir-faire " + clean(inp.get("skill"), 40), "SKILL"
    if name in ("WebSearch", "WebFetch"):
        return "Cherche sur le web", "WEB"
    if name in ("SubagentHandback",):
        return "Rend son résultat", "FINI"
    if "Roblox_Studio" in name:
        return "Studio : " + STUDIO.get(short, short.replace("_", " ")), "STUDIO"
    if "chrome" in name or "Claude_Browser" in name:
        return "Navigateur : " + short.replace("_", " "), "NAVIGATEUR"
    if "Blender" in name:
        return "Blender : " + short.replace("_", " "), "BLENDER"
    if "figma" in name.lower() or name.startswith("mcp__26c2c088"):
        return "Figma : " + short.replace("_", " "), "FIGMA"
    if "meshy" in name:
        return "Meshy : " + short.replace("meshy_", "").replace("_", " "), "MESHY"
    if short == "update_plan":
        return "Met à jour son plan", "PLAN"
    if short == "wrap_up":
        return "Fait le point", "BILAN"
    if short in ("SendMessage", "send_message", "start_session"):
        return "Parle à une autre session", "MESSAGE"
    if "artifacts" in name:
        return "Artifact : " + short.replace("_", " "), "ARTIFACT"
    if short == "ToolSearch":
        return "Charge des outils", "OUTILS"
    return short.replace("_", " "), short[:10].upper()


def is_human(o):
    if o.get("type") != "user":
        return False
    c = (o.get("message") or {}).get("content")
    if isinstance(c, str):
        return not c.startswith("<")
    if isinstance(c, list):
        return any(isinstance(b, dict) and b.get("type") == "text" and not str(b.get("text", "")).startswith("<") for b in c) \
            and not any(isinstance(b, dict) and b.get("type") == "tool_result" for b in c)
    return False


def analyse(entries, mtime, sub=False):
    """État, mission, dernières actions d'une session ou d'un sous-agent."""
    acts, pending, results = [], {}, set()
    plan, plan_idx, wrap, turn_start, last, handback = None, None, None, None, None, False
    for o in entries:
        t = o.get("type")
        if t not in ("user", "assistant"):
            continue
        last = o
        ts = ms(o.get("timestamp", ""))
        msg = o.get("message") or {}
        c = msg.get("content")
        if is_human(o):
            turn_start, wrap = ts, None
        if not isinstance(c, list):
            continue
        for b in c:
            if not isinstance(b, dict):
                continue
            if b.get("type") == "tool_result":
                results.add(b.get("tool_use_id"))
            elif b.get("type") == "tool_use":
                name, inp = b.get("name", ""), b.get("input") or {}
                pending[b.get("id")] = name
                text, tag = label(name, inp)
                acts.append([ts, text, tag])
                short = name.split("__")[-1]
                if name == "SubagentHandback":
                    handback = True
                if short == "update_plan" and isinstance(inp, dict):
                    if isinstance(inp.get("items"), list):
                        plan = [[clean(i.get("content"), 80), i.get("status")] for i in inp["items"] if isinstance(i, dict)]
                    elif plan:
                        if inp.get("advance"):
                            cur = next((k for k, p in enumerate(plan) if p[1] == "in_progress"), None)
                            if cur is not None:
                                plan[cur][1] = "completed"
                            nxt = next((k for k, p in enumerate(plan) if p[1] == "pending"), None)
                            if nxt is not None:
                                plan[nxt][1] = "in_progress"
                        for k in inp.get("done") or []:
                            if isinstance(k, int) and 0 < k <= len(plan):
                                plan[k - 1][1] = "completed"
                        k = inp.get("start")
                        if isinstance(k, int) and 0 < k <= len(plan):
                            for p in plan:
                                if p[1] == "in_progress":
                                    p[1] = "pending"
                            plan[k - 1][1] = "in_progress"
                if short == "wrap_up" and isinstance(inp, dict):
                    wrap = inp
    age = NOW - mtime
    open_tools = [n for i, n in pending.items() if i not in results]
    st = "done"
    if last is not None:
        lm = last.get("message") or {}
        if last.get("type") == "assistant" and lm.get("stop_reason") == "end_turn":
            st = "done"
        elif open_tools and any(n == "AskUserQuestion" for n in open_tools[-1:]):
            st = "wait"
        elif age < STALE:
            st = "work"
        elif open_tools:
            st = "wait"          # un outil sans réponse depuis longtemps : souvent une autorisation à donner
    if sub and handback:
        st = "done"
    if not sub and st == "done" and wrap and (wrap.get("ask") or wrap.get("blocked")):
        st = "wait"
    mission = None
    if plan:
        cur = next((p[0] for p in plan if p[1] == "in_progress"), None)
        mission = cur
    recap = first_sentence(wrap.get("recap")) if wrap else None
    return {"st": st, "acts": acts[-6:][::-1], "plan": plan, "mission": mission, "recap": recap,
            "ask": clean(wrap.get("ask"), 100) if wrap and wrap.get("ask") else None,
            "turnStart": turn_start, "tool": acts[-1][2] if acts else None}


def agents():
    out, news = [], []
    if os.path.isdir(PROJ):
        files = sorted(glob.glob(os.path.join(PROJ, "*.jsonl")), key=os.path.getmtime, reverse=True)
        for f in files[:40]:
            mt = os.path.getmtime(f)
            sid = os.path.basename(f)[:-6]
            sdir = os.path.join(PROJ, sid)
            subs = []
            for sf in glob.glob(os.path.join(sdir, "subagents", "*.jsonl")):
                smt = os.path.getmtime(sf)
                if NOW - smt > NEWS_WINDOW:
                    continue
                a = analyse(tail(sf, 200000), smt, sub=True)
                meta = {}
                try:
                    meta = json.load(open(sf[:-6] + ".meta.json", encoding="utf-8"))
                except Exception:
                    pass
                start = head_ts(sf)
                subs.append({"id": os.path.basename(sf)[:-6], "kind": "sub", "parent": sid,
                             "name": clean(meta.get("agentType") or "agent", 30), "job": clean(meta.get("description") or a["mission"] or "", 80),
                             "st": a["st"], "startMs": start, "lastMs": int(smt * 1000), "acts": a["acts"], "tool": a["tool"],
                             "result": a["recap"], "show": a["st"] != "done" or NOW - smt <= SUB_WINDOW})
            subs.sort(key=lambda x: x["lastMs"], reverse=True)
            shown = [x for x in subs if x["show"]][:MAX_SUBS]
            for x in subs:
                x["show"] = x in shown
            if NOW - mt > SESSION_WINDOW and not shown:
                continue
            a = analyse(tail(f), mt)
            title = None
            try:
                title = json.load(open(os.path.join(sdir, "custom-title.json"), encoding="utf-8")).get("customTitle")
            except Exception:
                pass
            if NOW - mt > SESSION_WINDOW and a["st"] != "wait":
                a["st"] = "done"
            out.append({"id": sid, "kind": "session", "name": clean(title or ("Session " + sid[:8]), 70),
                        "boss": bool(title and "chef de projet" in title.lower()),
                        "job": a["mission"] or a["recap"] or (a["acts"][0][1] if a["acts"] else ""), "st": a["st"], "ask": a["ask"],
                        "startMs": a["turnStart"], "lastMs": int(mt * 1000), "acts": a["acts"], "tool": a["tool"],
                        "plan": a["plan"], "result": a["recap"]})
            for s in sorted(subs, key=lambda x: x["startMs"] or 0):
                if s["show"]:
                    out.append(s)
                if s["startMs"]:
                    news.append([s["startMs"], s["name"], "lancé : " + s["job"]])
                if s["st"] == "done":
                    news.append([s["lastMs"], s["name"], "a fini : " + s["job"]])
            if a["st"] == "wait":
                news.append([int(mt * 1000), out[-1 - len(shown)]["name"], "attend ta réponse" + (" : " + a["ask"] if a["ask"] else "")])
    # Astra (Codex)
    if os.path.isdir(CODEX):
        cf = sorted(glob.glob(os.path.join(CODEX, "*", "*", "*", "*.jsonl")), key=os.path.getmtime, reverse=True)[:6]
        for f in cf:
            mt = os.path.getmtime(f)
            if NOW - mt > SESSION_WINDOW:
                continue
            st, msg, acts, done_at, task = "work", None, [], None, None
            for o in tail(f, 1500000):
                pl = o.get("payload") or {}
                ts = ms(o.get("timestamp", ""))
                ty = pl.get("type")
                if ty == "task_started":
                    st, msg, done_at = "work", None, None
                elif ty == "task_complete":
                    st, msg, done_at = "done", pl.get("last_agent_message") or msg, ts
                elif ty in ("function_call", "custom_tool_call"):
                    nm = str(pl.get("name") or "")
                    txt = {"exec": "Exécute du code", "wait": "Attend la fin d'une commande",
                           "apply_patch": "Modifie des fichiers"}.get(nm)
                    if not txt:
                        txt = ("Studio : " + nm.split("__")[-1].replace("_", " ")) if "roblox" in nm.lower() else "Outil : " + clean(nm, 40)
                    acts.append([ts, txt, "STUDIO" if txt.startswith("Studio") else "OUTIL"])
                elif ty == "message" and pl.get("role") == "user":
                    for b in pl.get("content") or []:
                        t = b.get("text") if isinstance(b, dict) else None
                        if t and not t.lstrip().startswith("<"):
                            task = re.sub(r"^#+\s*", "", t.strip().splitlines()[0])
                elif ty == "message" and pl.get("role") == "assistant":
                    for b in pl.get("content") or []:
                        if isinstance(b, dict) and b.get("text"):
                            msg = b["text"]
            if st == "work" and NOW - mt > STALE:
                st = "done"
            out.append({"id": "codex-" + os.path.basename(f)[-12:-6], "kind": "codex", "name": "Astra (Codex)",
                        "job": (first_sentence(msg) if st == "done" and msg else clean(task, 90) if task else "Session Astra"), "st": st, "startMs": head_ts(f),
                        "lastMs": int(mt * 1000), "acts": acts[-6:][::-1], "tool": "ASTRA", "result": first_sentence(msg) if msg else None})
            if st == "done":
                news.append([done_at or int(mt * 1000), "Astra", "a fini : " + (first_sentence(msg, 70) if msg else "")])
    return out, news


def git(*args):
    r = subprocess.run(["git", *args], cwd=REPO, capture_output=True,
                       creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))  # pas de fenêtre sous pythonw
    return r.stdout.decode("utf-8", "replace")


def commits(author, n=8):
    rows = []
    for l in git("log", "origin/main", "--no-merges", "--author=" + author, "-%d" % n, "--format=%ct|%s").splitlines():
        if "|" in l:
            t, s = l.split("|", 1)
            rows.append([int(t) * 1000, clean(s, 100)])
    return rows


def fast():
    a, news = agents()
    ironix = commits("Ironix")
    for t, s in ironix[:3]:
        news.append([t, "Cantin", s])
    news.sort(key=lambda x: x[0] or 0, reverse=True)
    return {"agents": a, "news": news[:10], "git": {"ironix": ironix}, "jeu": jeu_cached()}


# ---------- tâches, tests, interrupteurs (origin/main) ----------
COL = [("encours", ("en cours",)), ("afaire", ("à faire", "a faire", "ouvert", "à brancher", "à lire")),
       ("ferme", ("fait", "pour info", "répondu", "validé", "refusé", "annulé", "info", "abandonn", "v8.6 validée"))]


def col_of(st):
    s = st.lower().strip()
    for k, keys in COL:
        if any(s.startswith(x) for x in keys):
            return k
    return "attente"   # À vérifier, Question, Codé, À tester, En attente, À valider, autres


def full():
    data = fast()
    blame = git("blame", "--line-porcelain", "origin/main", "--", "docs/Liaison-Code-Visuel.md")
    lines, t = [], 0
    for l in blame.splitlines():
        if l.startswith("author-time "):
            t = int(l.split()[1]) * 1000
        elif l.startswith("\t"):
            lines.append((t, l[1:].rstrip("\r")))
    cols = {k: [] for k in ("encours", "afaire", "attente")}
    titles, tests, details, testsFull = {}, [], {}, []
    plan_t, tri_t, plan_f = tests_plan()
    for t, l in lines:
        if l.startswith("| L-"):
            p = l.split(" | ")
            if len(p) < 4:
                continue
            lid = p[0][2:].strip()
            pour, quoi = p[1], p[2]
            st = re.sub(r" \|$", "", p[-1]).strip()
            st1 = re.sub(r" *([;(:,]|\*\*).*", "", st)
            titles[lid] = clean(quoi, 100)
            k = col_of(st1)
            if k == "ferme":
                continue
            own = "cl" if "Clément" in pour or "Clement" in pour else "ca"
            cols[k].append([lid, clean(quoi, 100), own, t, clean(st1, 24), "liaison", "URGENT" in l])
            if len(p) >= 7:
                det, debl, ajt = " | ".join(p[3:len(p) - 3]), p[-3], p[-2]
            else:
                det, debl, ajt = " | ".join(p[3:-1]), "", ""
            details[lid] = {"pour": clean(pour, 80), "quoi": clean(quoi, 500), "detail": longtext(det),
                            "debloque": clean(debl, 400), "ajoute": clean(ajt, 60), "statut": clean(st, 500), "src": "liaison"}
        elif re.match(r"^- T-\d+", l):
            p = l.split(" | ")
            tid0 = re.match(r"^- (T-\d+)", l).group(1)
            qui = p[1] if len(p) > 1 else ""
            txt = " | ".join(p[2:]) if len(p) > 2 else l[len("- " + tid0):].lstrip(" :|—-")
            txt = re.sub(r"\s*\|\s*$", "", txt)
            own = owner_of(qui, txt)
            if tid0 in plan_t and not qui.strip():
                own = "cl"
            if len(plan_t.get(tid0, [])) > 5 and plan_t[tid0][5] == "Cantin":
                own = "ca"
            grp, st = test_state(tid0, l, qui, plan_t, tri_t)
            tests.append([tid0, qui, clean(txt, 100), t, own, grp])
            testsFull.append([tid0, clean(qui, 80), longtext(txt, 2200), t, own, False, st, grp])
    # fiches de tâches des agents de Clément (copie locale, la plus fraîche)
    TST = {"IN_PROGRESS": "encours", "EN": "encours", "TODO": "afaire", "READY_FOR_REVIEW": "attente", "BLOCKED": "attente"}
    plan = {"done": 0, "total": 0, "next": []}
    for f in sorted(glob.glob(os.path.join(REPO, "docs", "claude", "taches", "*.md"))):
        try:
            txt = open(f, encoding="utf-8").read()
        except Exception:
            continue
        tid = os.path.basename(f)[:-3]
        m = re.search(r"^# *\S+ *[—-] *(.+)$", txt, re.M)
        title = clean(m.group(1) if m else tid, 100)
        titles.setdefault(tid, title)
        body = re.sub(r"^# .*$", "", txt, count=1, flags=re.M).strip()
        m = re.search(r"\*\*Statut\*\* *: *([A-ZÉ_]+)", txt)
        k = TST.get(m.group(1) if m else "", None)
        if tid == "PLAN-001":
            dn = len(re.findall(r"^\s*- \[x\]", txt, re.M))
            todo = re.findall(r"^\s*- \[ \] *(.+)$", txt, re.M)
            plan = {"done": dn, "total": dn + len(todo), "next": [clean(x, 100) for x in todo[:5]]}
            k = "encours"
            title = "Plan du test du 13/12 (%d cases sur %d)" % (dn, dn + len(todo))
        if k:
            details[tid] = {"pour": "agents de Clément", "quoi": title, "detail": longtext(body, 3000),
                            "statut": m.group(1) if m else "", "src": "docs/claude/taches/" + os.path.basename(f)}
            own = "cl" if k == "attente" else "ia"
            cols[k].append([tid, title, own, int(os.path.getmtime(f) * 1000),
                            "à relire" if k == "attente" else ("en cours" if k == "encours" else "à faire"), "tâche", False])
    for k in cols:
        cols[k].sort(key=lambda x: (not x[6], -(x[3] or 0)))
    # interrupteurs
    feat = git("show", "origin/main:src/shared/Config/Features.luau").splitlines()
    vals, com, buf = {}, {}, []
    for l in feat:
        m = re.match(r"^\s*([A-Za-z0-9_]+)\s*=\s*(true|false)\s*,", l)
        if m:
            vals[m.group(1)], com[m.group(1)], buf = m.group(2), " ".join(buf), []
        elif l.strip().startswith("--"):
            buf.append(l.strip()[2:].strip())
        elif not l.strip():
            buf = []
    dev, prod = [], []
    for k in sorted(vals):
        if k.endswith("Dev"):
            continue
        c = clean(com.get(k, ""), 100)
        if vals[k] == "false" and vals.get(k + "Dev") == "true":
            lst = [tt[0] for tt in testsFull if re.search(r"\b" + re.escape(k) + r"(Dev)?\b", tt[2] + " " + tt[1])]
            nt = len(lst)
            dev.append([k, c, nt])
            details["F:" + k] = {"pour": "Cantin (code)", "quoi": k, "detail": longtext(" ".join(com.get(k, "").split()), 1500) or "(pas de commentaire dans le code)",
                                 "statut": "allumé en DEV, éteint en PROD", "tests": lst[:30], "src": "src/shared/Config/Features.luau"}
        elif vals[k] == "true":
            prod.append([k, c])
    maj = CFG.get("maj", {})
    data["taches"] = {"cols": cols, "titles": {i: titles.get(i, "") for i in maj.get("ids", [])},
                      "maj": {"quand": maj.get("quand"), "ids": maj.get("ids", [])},
                      "tests": {"total": len(tests), "jouer": sum(1 for x in tests if not x[5]),
                                "cl": sum(1 for x in tests if x[4] in ("cl", "both") and not x[5]),
                                "ca": sum(1 for x in tests if x[4] in ("ca", "both") and not x[5]),
                                "clTotal": sum(1 for x in tests if x[4] in ("cl", "both")),
                                "caTotal": sum(1 for x in tests if x[4] in ("ca", "both")), "sources": plan_f},
                      "plan": plan}
    data["interrupteurs"] = {"dev": dev, "prod": prod, "sansTest": sum(1 for d in dev if d[2] == 0)}
    data["vault"] = vault()
    data["details"] = details
    data["testsFull"] = testsFull
    data["stats"] = analytics(refresh=False)
    return data


# ---------- le jeu en PROD (chiffres publics de Roblox, sans clé) ----------
def buckets(hist, since, step):
    """Garde le maximum de joueurs en ligne par tranche de `step` ms."""
    out = {}
    for t, n, *_ in hist:
        if t >= since:
            k = t - t % step
            out[k] = max(out.get(k, 0), n)
    return [[k, v] for k, v in sorted(out.items())]


def jeu():
    u = (CFG.get("jeu") or {}).get("universe")
    if not u:
        return None
    def get(url):
        r = urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "roundstone-collector"}), timeout=10)
        return json.load(r)
    g = get("https://games.roblox.com/v1/games?universeIds=%d" % u)["data"][0]
    v = get("https://games.roblox.com/v1/games/votes?universeIds=%d" % u)["data"][0]
    now = int(time.time() * 1000)
    hp = os.path.join(HOME, ".roundstone", "historique_jeu.json")
    hist = []
    try:
        hist = json.load(open(hp, encoding="utf-8"))
    except Exception:
        pass
    hist = [h for h in hist if now - h[0] < 7 * 86400000]
    hist.append([now, int(g.get("playing") or 0), int(g.get("visits") or 0)])
    os.makedirs(os.path.dirname(hp), exist_ok=True)
    with open(hp + ".tmp", "w", encoding="utf-8") as f:
        json.dump(hist, f)
    os.replace(hp + ".tmp", hp)
    day = [h for h in hist if now - h[0] < 86400000]
    return {"enLigne": int(g.get("playing") or 0), "visites": int(g.get("visits") or 0),
            "favoris": int(g.get("favoritedCount") or 0), "pour": int(v.get("upVotes") or 0),
            "contre": int(v.get("downVotes") or 0), "majJeu": ms(g.get("updated") or ""),
            "visites24h": (day[-1][2] - day[0][2]) if len(day) > 1 else None,
            "depuis": hist[0][0], "lu": now,
            "hist": buckets(day, now - 86400000, 5 * 60000),
            "hist7": buckets(hist, now - 7 * 86400000, 30 * 60000)}


def jeu_cached():
    """Chiffres publics relus au plus une fois par minute (le collecteur rapide tourne toutes les 15 s)."""
    cp = os.path.join(tempfile.gettempdir(), "roundstone", "jeu.json")
    old = None
    try:
        old = json.load(open(cp, encoding="utf-8"))
    except Exception:
        pass
    if old and time.time() * 1000 - old.get("lu", 0) < 58000:
        return old
    try:
        j = jeu()
    except Exception as e:
        if old:
            old["err"] = clean(e, 120)
        return old
    if j:
        os.makedirs(os.path.dirname(cp), exist_ok=True)
        with open(cp + ".tmp", "w", encoding="utf-8") as f:
            json.dump(j, f)
        os.replace(cp + ".tmp", cp)
    return j


# ---------- stats détaillées (API Analytics de Roblox, clé gardée sur ce PC) ----------
KEYFILE = os.path.join(HOME, ".roundstone", "cle_roblox.txt")
ANCACHE = os.path.join(HOME, ".roundstone", "analytics.json")
AN_EVERY = 3600
PERIODES = (1, 7)   # dernières 24 h et 7 jours (le jeu PROD est sorti le 11/12)
FUNNELS = [("FUNNEL_TYPE_ONBOARDING", "Tutoriel (nouveaux joueurs)"), ("FirstSteps", "Premiers pas"),
           ("Progression", "Zones atteintes"), ("RobuxShop", "Boutique Robux"), ("WeaponShop", "Boutique d'armes"),
           ("PlayerTheft", "Vol chez un autre joueur")]
EVENTS = [("WindowBroken", "vitrines cassées"), ("HeistSecured", "objets ramenés en zone safe"),
          ("GuardCatch", "attrapés par un vigile"), ("PvPTheftSuccess", "vols entre joueurs réussis"),
          ("PvPTheftFail", "vols entre joueurs ratés")]
DAILY = [("DailyActiveUsers", "dau"), ("Visits", "visites"), ("AverageSessionLengthMinutes", "duree"),
         ("ForwardD1Retention", "j1"), ("ForwardD7Retention", "j7"), ("PeakConcurrentPlayers", "pic"),
         ("TotalPlayTimeHours", "temps"), ("ItemMonetizationRevenue", "robux")]
FINS = {"Secured": "ramené en zone safe", "Caught": "attrapé par le vigile", "NightClosed": "couloir fermé par la nuit",
        "Bat": "assommé à la batte", "Died": "mort", "Left": "a quitté le jeu", "InventoryFull": "inventaire plein"}
PLATS = {"Phone": "Téléphone", "Computer": "Ordinateur", "Tablet": "Tablette", "Console": "Console", "VR": "Casque VR"}


def analytics(refresh=True, force=False):
    """Lit les stats de Roblox au plus une fois par heure ; garde la dernière réponse sur ce PC.
    refresh=False : renvoie seulement la copie gardée (aucun appel réseau)."""
    cache = None
    try:
        cache = json.load(open(ANCACHE, encoding="utf-8"))
    except Exception:
        pass
    if not os.path.isfile(KEYFILE):
        return None
    if not refresh:
        return cache
    if cache and not force and time.time() * 1000 - cache.get("at", 0) < AN_EVERY * 1000 and not cache.get("err") and cache.get("v") == 3:
        return cache
    try:
        key = open(KEYFILE, encoding="utf-8-sig").read().strip()
        u = (CFG.get("jeu") or {}).get("universe")
        import concurrent.futures, urllib.error
        now = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
        iso = lambda d: d.isoformat().replace("+00:00", "Z")
        span = lambda days: {"startTime": iso(now - datetime.timedelta(days=days)), "endTime": iso(now)}

        def call(method, path, body=None):
            req = urllib.request.Request("https://apis.roblox.com/analytics-query-api/" + path, method=method,
                                         data=json.dumps(body).encode() if body else None,
                                         headers={"x-api-key": key, "Content-Type": "application/json", "User-Agent": "roundstone-collector"})
            try:
                return json.load(urllib.request.urlopen(req, timeout=20))
            except urllib.error.HTTPError as e:
                try:
                    msg = json.loads(e.read().decode("utf-8", "replace")).get("error", {}).get("message", "")
                except Exception:
                    msg = ""
                raise RuntimeError("HTTP %d %s" % (e.code, clean(msg, 100)))

        def query(days, body):
            for essai in range(4):
                try:
                    r = call("POST", "v1/universes/%d/metrics" % u, {**span(days), **body})
                    break
                except RuntimeError as e:
                    if "HTTP 429" not in str(e) or essai == 3:
                        raise
                    time.sleep(4 * (essai + 1))
            for _ in range(20):
                if r.get("done") is False and r.get("path"):
                    time.sleep(1.5)
                    r = call("GET", r["path"])
                else:
                    break
            return (r.get("response") or r).get("values") or []

        F = lambda dim, vals: [{"dimension": dim, "values": vals, "operation": "In"}]
        jobs, errs = {}, []
        with concurrent.futures.ThreadPoolExecutor(2) as ex:
            for m, k in DAILY:
                jobs["d:" + k] = ex.submit(query, 28, {"metric": m, "granularity": "OneDay"})
            jobs["h"] = ex.submit(query, 7, {"metric": "PeakConcurrentPlayers", "granularity": "OneHour"})
            jobs["rh"] = ex.submit(query, 2, {"metric": "ItemMonetizationRevenue", "granularity": "OneHour"})
            for d in PERIODES:
                for f, _ in FUNNELS:
                    jobs["f%d:%s" % (d, f)] = ex.submit(query, d, {"metric": "FunnelStepTotalCount", "granularity": "None",
                                                                     "filter": F("FunnelName", [f]), "breakdown": ["FunnelStep"]})
                for e, _ in EVENTS:
                    jobs["e%d:%s" % (d, e)] = ex.submit(query, d, {"metric": "CustomEventCount", "granularity": "None",
                                                                     "filter": F("CustomEventName", [e])})
                jobs["fin%d" % d] = ex.submit(query, d, {"metric": "CustomEventCount", "granularity": "None",
                                                         "filter": F("CustomEventName", ["HeistEnded"]), "breakdown": ["CustomField1"]})
                for b in ("ProductKey", "ProductType"):
                    jobs["r%d:%s" % (d, b)] = ex.submit(query, d, {"metric": "ItemMonetizationRevenue", "granularity": "None", "breakdown": [b]})
                for b in ("Platform", "Country", "IsNewUser"):
                    jobs["u%d:%s" % (d, b)] = ex.submit(query, d, {"metric": "DailyActiveUsers", "granularity": "None", "breakdown": [b]})
            res = {}
            for k, j in jobs.items():
                try:
                    res[k] = j.result()
                except Exception as e:
                    res[k] = []
                    errs.append("%s : %s" % (k, clean(e, 80)))
        if len(errs) == len(jobs):
            raise RuntimeError(errs[0])
        pts = lambda vals: [[ms(p["time"]), round(float(p["value"]), 4)] for v in vals[:1] for p in v.get("dataPoints", [])]
        tot = lambda v: sum(float(p["value"]) for p in v.get("dataPoints", []))
        lab = lambda v: str(((v.get("breakdowns") or [{}])[0]).get("displayValue") or ((v.get("breakdowns") or [{}])[0]).get("value") or "")

        def parts(vals, names=None, n=12):
            out = [[(names or {}).get(lab(v), lab(v)), int(round(tot(v)))] for v in vals]
            out = [x for x in out if x[0] and x[1] > 0]
            out.sort(key=lambda x: -x[1])
            return out[:n]

        per = {}
        for d in PERIODES:
            ent = []
            for f, label in FUNNELS:
                steps = []
                for v in res.get("f%d:%s" % (d, f), []):
                    b = (v.get("breakdowns") or [{}])[0]
                    steps.append([int(b.get("value") or 0), clean(b.get("displayValue") or b.get("value"), 60), int(tot(v))])
                steps.sort()
                if steps:
                    ent.append({"nom": label, "etapes": [[x[1], x[2]] for x in steps]})
            fins = []
            for v in res.get("fin%d" % d, []):
                r = lab(v).replace("Reason - ", "")
                fins.append([FINS.get(r, r), int(tot(v))])
            fins.sort(key=lambda x: -x[1])
            per[str(d)] = {
                "entonnoirs": ent,
                "evenements": [[label, int(sum(tot(v) for v in res.get("e%d:%s" % (d, e), [])[:1]))] for e, label in EVENTS],
                "fins": fins,
                "robuxProduits": parts(res.get("r%d:ProductKey" % d, []), {"privateserver_%d" % u: "Serveurs privés"}, 20),
                "robuxTypes": parts(res.get("r%d:ProductType" % d, []), {"GamePass": "Gamepasses", "DevProduct": "Produits (achats répétables)", "PrivateServer": "Serveurs privés"}),
                "plateformes": parts(res.get("u%d:Platform" % d, []), PLATS),
                "pays": parts(res.get("u%d:Country" % d, []), None, 12),
                "nouveaux": parts(res.get("u%d:IsNewUser" % d, []), {"New": "Nouveaux", "Returning": "Revenus"}),
            }
        out = {"v": 3, "at": int(time.time() * 1000), "jours": {k: pts(res.get("d:" + k, [])) for _, k in DAILY},
               "heures": pts(res.get("h", [])), "robuxHeures": pts(res.get("rh", [])), "p": per}
        if errs:
            out["avert"] = errs[:5]
    except Exception as e:
        out = dict(cache or {})
        out["err"] = clean(e, 160)
        out["errAt"] = int(time.time() * 1000)
    os.makedirs(os.path.dirname(ANCACHE), exist_ok=True)
    with open(ANCACHE + ".tmp", "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False)
    os.replace(ANCACHE + ".tmp", ANCACHE)
    return out


# ---------- vault ----------
def vault():
    notes = {}
    for root, dirs, files in os.walk(VAULT):
        dirs[:] = [d for d in dirs if not d.startswith(".") and d not in ("_medias", "_outils")]
        for fn in files:
            if fn.endswith(".md"):
                p = os.path.join(root, fn)
                rel = os.path.relpath(p, VAULT).replace("\\", "/")
                folder = rel.split("/")[0] if "/" in rel else "Racine"
                notes[rel] = {"folder": folder, "name": fn[:-3], "deg": 0}
    byname = {}
    for rel, n in notes.items():
        byname.setdefault(n["name"].lower(), rel)
        byname.setdefault(rel[:-3].lower(), rel)
    edges, total = {}, 0
    for rel, n in notes.items():
        try:
            txt = open(os.path.join(VAULT, rel), encoding="utf-8", errors="replace").read()
        except Exception:
            continue
        for m in re.finditer(r"\[\[([^\]|#^]+)", txt):
            tgt = m.group(1).strip().lower()
            tr = byname.get(tgt) or byname.get(tgt.split("/")[-1])
            if not tr or tr == rel:
                continue
            total += 1
            n["deg"] += 1
            notes[tr]["deg"] += 1
            a, b = sorted((n["folder"], notes[tr]["folder"]))
            if a != b:
                edges[(a, b)] = edges.get((a, b), 0) + 1
    folders = {}
    for n in notes.values():
        folders[n["folder"]] = folders.get(n["folder"], 0) + 1
    top = {}
    for rel, n in sorted(notes.items(), key=lambda kv: -kv[1]["deg"]):
        lst = top.setdefault(n["folder"], [])
        if len(lst) < 30:
            lst.append([clean(n["name"], 60), rel, n["deg"]])
    E = sorted(([a, b, w] for (a, b), w in edges.items()), key=lambda e: -e[2])[:80]
    return {"notes": len(notes), "links": total, "folders": folders, "edges": E, "top": top}


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "fast"
    if mode == "stats":
        data = {"stats": analytics(refresh=True, force="force" in sys.argv[2:])}
    else:
        data = full() if mode == "full" else fast()
    data["at"] = int(time.time() * 1000)
    data["mode"] = mode
    out = os.path.join(tempfile.gettempdir(), "roundstone")
    os.makedirs(out, exist_ok=True)
    path = os.path.join(out, "etat_%s.json" % mode)
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
    os.replace(tmp, path)
    print(path)


if __name__ == "__main__":
    main()
