"""Relais de Roundstone Studio sur le PC de Cantin (L-907, V0).

Montre dans l'onglet AGENTS du site les sous-agents Claude Code lancés depuis ce dépôt.
Pour chacun il envoie seulement : id, nom (la courte description que Claude Code affiche),
type, statut (travaille, attend une autorisation, fini), tâches L-/T- citées,
heure de début et heure de fin. Rien d'autre : ni consigne, ni action, ni code, ni chemin.

    python  relais_cantin.py essai   montre exactement ce qui serait envoyé, sans rien envoyer
    python  relais_cantin.py une     un seul envoi, pour essayer
    pythonw relais_cantin.py         boucle en fond (lue toutes les 20 s, envoi seulement
                                     quand ça change, signe de vie toutes les 2 min)

Identifiants du compte « relais-cantin », jamais dans le dépôt :
    ~/.roundstone/relais_cantin.json  {"projet": "roundstone-studio",
                                       "email": "relais-cantin@roundstone-studio.firebaseapp.com",
                                       "motdepasse": "..."}
Ce compte ne peut écrire que le document etat/agents_cantin (règles de la base).
Journal : ~/.roundstone/relais.log
"""
import glob
import json
import os
import re
import sys
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import collect  # noqa: E402  (lecture des traces, même analyse que chez Clément)
import pousse   # noqa: E402  (connexion à la base)

DIR = pousse.DIR
CRED = os.path.join(DIR, "relais_cantin.json")
pousse.LOG = os.path.join(DIR, "relais.log")
LOCK = os.path.join(DIR, "relais.lock")
DOC = "etat/agents_cantin"
WINDOW = 3 * 3600      # agents montrés s'ils ont bougé dans les 3 dernières heures
MAX_AGENTS = 24
T_SCAN, T_VIE = 20, 120
TASK = re.compile(r"\b[LT]-\d{2,4}\b")


def dossiers():
    """Dossiers des sessions Claude Code de ce dépôt (même nom que celui que Claude Code leur donne)."""
    base = os.path.join(collect.HOME, ".claude", "projects")
    noms = {re.sub(r"[^A-Za-z0-9]", "-", collect.REPO), re.sub(r"[:\\/]", "-", collect.REPO)}
    return [os.path.join(base, n) for n in sorted(noms) if os.path.isdir(os.path.join(base, n))]


def consigne(path):
    """Début de la consigne d'un sous-agent : sert seulement à y chercher les numéros L-/T-, jamais envoyé."""
    try:
        with open(path, "rb") as f:
            for l in f.read(65536).decode("utf-8", "replace").splitlines():
                o = json.loads(l)
                if o.get("type") == "user":
                    c = (o.get("message") or {}).get("content")
                    if isinstance(c, list):
                        c = " ".join(str(b.get("text", "")) for b in c if isinstance(b, dict))
                    return str(c or "")[:600]
    except Exception:
        pass
    return ""


def agents():
    collect.NOW = time.time()
    out = []
    for d in dossiers():
        for sf in glob.glob(os.path.join(d, "*", "subagents", "*.jsonl")):
            smt = os.path.getmtime(sf)
            if collect.NOW - smt > WINDOW:
                continue
            meta = {}
            try:
                with open(sf[:-6] + ".meta.json", encoding="utf-8") as f:
                    meta = json.load(f)
            except Exception:
                pass
            st = collect.analyse(collect.tail(sf, 200000), smt, sub=True)["st"]
            desc = str(meta.get("description") or "")
            taches = []
            for t in TASK.findall(desc + " " + consigne(sf)):
                if t not in taches:
                    taches.append(t)
            out.append({"id": os.path.basename(sf)[:-6].replace("agent-", "")[:20],
                        "nom": collect.clean(desc, 60) or None,
                        "type": collect.clean(meta.get("agentType") or "agent", 30),
                        "st": st, "taches": taches[:3],
                        "debut": collect.head_ts(sf),
                        "fin": int(smt * 1000) if st == "done" else None})
    out.sort(key=lambda a: a["fin"] or a["debut"] or 0, reverse=True)
    return out[:MAX_AGENTS]


def envoyer(fb, liste):
    now = int(time.time() * 1000)
    j = json.dumps({"agents": liste, "at": now, "v": 1}, ensure_ascii=False, separators=(",", ":"))
    fb.call("PATCH", DOC, {"fields": {"j": {"stringValue": j}, "at": pousse.to_value(now)}})


def boucle():
    import msvcrt
    os.makedirs(DIR, exist_ok=True)
    lock = open(LOCK, "w")
    try:
        msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
    except OSError:
        return  # déjà lancé
    pousse.log("démarrage du relais")
    fb, sent, vie = None, None, 0
    while True:
        try:
            if fb is None:
                fb = pousse.Firebase(CRED)
            liste = agents()
            sig = json.dumps(liste, sort_keys=True)
            if sig != sent or time.time() >= vie:
                envoyer(fb, liste)
                sent, vie = sig, time.time() + T_VIE
        except FileNotFoundError:
            pousse.log("identifiants absents : %s" % CRED)
            time.sleep(300)
            continue
        except Exception as e:  # le relais ne doit jamais s'arrêter seul
            pousse.log("erreur : %s\n%s" % (e, traceback.format_exc(limit=3)))
            fb = None
            time.sleep(60)
            continue
        time.sleep(T_SCAN)


def main():
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except (AttributeError, ValueError):
        pass  # pythonw : pas de console
    mode = sys.argv[1] if len(sys.argv) > 1 else "boucle"
    if mode == "boucle":
        return boucle()
    if mode == "essai":
        print("Dossiers lus :", ", ".join(dossiers()) or "aucun (pas de session Claude Code pour ce dépôt)")
        print(json.dumps(agents(), ensure_ascii=False, indent=1))
        return
    if mode == "une":
        liste = agents()
        envoyer(pousse.Firebase(CRED), liste)
        print("%d agent(s) envoyé(s)" % len(liste))
        return
    print(__doc__)


if __name__ == "__main__":
    main()
