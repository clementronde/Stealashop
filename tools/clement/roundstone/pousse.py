"""Pousseur de Roundstone Studio (site Firebase).

Lit les données avec collect.py (lecture seule du dépôt, des sessions et du vault)
et les envoie dans la base Firestore du site. Tourne en fond sur le PC de Clément.

    pythonw pousse.py                 boucle (lancée à l'ouverture de session)
    python  pousse.py une             un seul tour, pour essayer
    python  pousse.py essai           construit les documents sans rien envoyer
    python  pousse.py retours         verdicts et notes envoyés depuis le site, pas encore traités
    python  pousse.py traite ID "..." marque un verdict ou une note comme traité, avec une réponse

Identifiants du collecteur, jamais dans le dépôt :
    ~/.roundstone/firebase_collecteur.json  {"projet": "...", "email": "...", "motdepasse": "..."}
"""
import json
import os
import sys
import time
import traceback
import urllib.error
import urllib.parse
import urllib.request
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import collect  # noqa: E402

DIR = os.path.join(os.path.expanduser("~"), ".roundstone")
CRED = os.path.join(DIR, "firebase_collecteur.json")
LOG = os.path.join(DIR, "pousse.log")
LOCK = os.path.join(DIR, "pousse.lock")
NDET, NTEST = 8, 2
T_FAST, T_FULL, T_STATS, T_CMD, T_POULS = 20, 300, 600, 60, 60
MAX_DOC = 900_000  # Firestore refuse un document de plus de 1 Mio


def log(msg):
    os.makedirs(DIR, exist_ok=True)
    try:
        if os.path.exists(LOG) and os.path.getsize(LOG) > 1_000_000:
            with open(LOG, "rb") as f:
                f.seek(-200_000, 2)
                keep = f.read()
            with open(LOG, "wb") as f:
                f.write(keep)
        with open(LOG, "a", encoding="utf-8") as f:
            f.write(time.strftime("%d/%m %H:%M:%S ") + msg.rstrip() + "\n")
    except OSError:
        pass


# ---------- connexion (compte « collecteur » créé par Clément dans Firebase) ----------
class Firebase:
    def __init__(self, cred=None):
        with open(cred or CRED, encoding="utf-8-sig") as f:
            c = json.load(f)
        self.projet, self.email, self.mdp = c["projet"], c["email"], c["motdepasse"]
        self.key = c.get("apiKey") or self._api_key()
        self.base = "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents" % self.projet
        self.token, self.refresh, self.until = "", "", 0

    def _api_key(self):
        # Clé publique de l'appli web, donnée par Firebase Hosting à cette adresse réservée.
        with urllib.request.urlopen("https://%s.web.app/__/firebase/init.json" % self.projet, timeout=20) as r:
            return json.load(r)["apiKey"]

    def _post(self, url, data, form=False):
        body = urllib.parse.urlencode(data).encode() if form else json.dumps(data).encode()
        ct = "application/x-www-form-urlencoded" if form else "application/json"
        req = urllib.request.Request(url, data=body, headers={"Content-Type": ct})
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.load(r)

    def auth(self):
        if self.token and time.time() < self.until - 300:
            return self.token
        if self.refresh:
            r = self._post("https://securetoken.googleapis.com/v1/token?key=" + self.key,
                           {"grant_type": "refresh_token", "refresh_token": self.refresh}, form=True)
            self.token, self.refresh, life = r["id_token"], r["refresh_token"], int(r["expires_in"])
        else:
            r = self._post("https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" + self.key,
                           {"email": self.email, "password": self.mdp, "returnSecureToken": True})
            self.token, self.refresh, life = r["idToken"], r["refreshToken"], int(r["expiresIn"])
        self.until = time.time() + life
        return self.token

    def call(self, method, path, body=None, query=""):
        url = self.base + "/" + path + (("?" + query) if query else "")
        data = json.dumps(body).encode() if body is not None else None
        req = urllib.request.Request(url, data=data, method=method,
                                     headers={"Authorization": "Bearer " + self.auth(), "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code == 404 and method == "GET":
                return None
            raise RuntimeError("Firestore %s %s : HTTP %s %s" % (method, path, e.code, e.read()[:300].decode("utf-8", "replace")))


# ---------- valeurs Firestore (retours et commandes : petits documents à plat) ----------
def to_value(v):
    if v is None:
        return {"nullValue": None}
    if isinstance(v, bool):
        return {"booleanValue": v}
    if isinstance(v, int):
        return {"integerValue": str(v)}
    if isinstance(v, float):
        return {"doubleValue": v}
    if isinstance(v, dict):
        return {"mapValue": {"fields": {k: to_value(x) for k, x in v.items()}}}
    if isinstance(v, (list, tuple)):
        return {"arrayValue": {"values": [to_value(x) for x in v]}}
    return {"stringValue": str(v)}


def from_value(v):
    if "integerValue" in v:
        return int(v["integerValue"])
    if "doubleValue" in v:
        return v["doubleValue"]
    if "mapValue" in v:
        return {k: from_value(x) for k, x in v["mapValue"].get("fields", {}).items()}
    if "arrayValue" in v:
        return [from_value(x) for x in v["arrayValue"].get("values", [])]
    for k in ("stringValue", "booleanValue", "timestampValue"):
        if k in v:
            return v[k]
    return None


def fields(doc):
    return {k: from_value(v) for k, v in (doc or {}).get("fields", {}).items()}


# ---------- documents etat/* (même découpage que la page) ----------
def docs_of(d):
    o = {}
    if "agents" in d:
        o["agents"] = {"agents": [dict(a, acts=(a.get("acts") or [])[:4]) for a in d["agents"]],
                       "news": d.get("news"), "git": d.get("git"), "at": d["at"]}
    for k in ("taches", "interrupteurs", "vault", "jeu"):
        if d.get(k):
            o[k] = dict(d[k], at=d["at"])
    if "vault" in o:
        o["vault"]["base"] = collect.VAULT
    if d.get("stats"):
        o["stats"] = d["stats"]
    if "details" in d:
        parts = [{} for _ in range(NDET)]
        for k, v in d["details"].items():
            parts[zlib.crc32(k.encode()) % NDET][k] = v
        for i, p in enumerate(parts):
            o["details%d" % i] = {"d": p}
    if "testsFull" in d:
        parts = [[] for _ in range(NTEST)]
        for t in d["testsFull"]:
            parts[zlib.crc32(str(t[0]).encode()) % NTEST].append(t)
        for i, p in enumerate(parts):
            o["tests%d" % i] = {"t": p}
    return o


def round_data(kind, force=False):
    collect.NOW = time.time()
    if kind == "stats":
        data = {"stats": collect.analytics(refresh=True, force=force)}
    else:
        data = collect.full() if kind == "full" else collect.fast()
    data["at"] = int(time.time() * 1000)
    return docs_of(data)


class Pousseur:
    def __init__(self, fb):
        self.fb, self.sent = fb, {}

    def push(self, docs):
        n = 0
        for k, v in docs.items():
            key = json.dumps({**v, "at": 0}, ensure_ascii=False, sort_keys=True)
            if self.sent.get(k) == key:
                continue
            j = json.dumps(v, ensure_ascii=False, separators=(",", ":"))
            if len(j.encode()) > MAX_DOC:
                log("document %s trop gros (%d octets) : pas envoyé" % (k, len(j.encode())))
                continue
            self.fb.call("PATCH", "etat/" + k, {"fields": {"j": {"stringValue": j}, "at": to_value(int(time.time() * 1000))}})
            self.sent[k] = key
            n += 1
        return n

    def pouls(self):
        now = int(time.time() * 1000)
        self.fb.call("PATCH", "etat/pouls", {"fields": {"j": {"stringValue": json.dumps({"at": now})}, "at": to_value(now)}})

    def demande_relire(self, last):
        r = fields(self.fb.call("GET", "commandes/relire"))
        at = int(r.get("at") or 0)
        return at if at > last else 0


def boucle():
    import msvcrt
    os.makedirs(DIR, exist_ok=True)
    lock = open(LOCK, "w")
    try:
        msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
    except OSError:
        return  # déjà lancé
    log("démarrage")
    fb, p = None, None
    nxt = {"full": 0, "fast": 0, "stats": 0, "cmd": 0, "pouls": 0}
    last_cmd = int(time.time() * 1000)
    while True:
        now = time.time()
        try:
            if fb is None:
                fb = Firebase()
                p = Pousseur(fb)
            if now >= nxt["full"]:
                p.push(round_data("full"))
                nxt["full"] = now + T_FULL
                nxt["fast"] = now + T_FAST
            elif now >= nxt["fast"]:
                p.push(round_data("fast"))
                nxt["fast"] = now + T_FAST
            if now >= nxt["cmd"]:
                nxt["cmd"] = now + T_CMD
                at = p.demande_relire(last_cmd)
                if at:
                    last_cmd = at
                    p.push(round_data("stats", force=True))
                    nxt["stats"] = now + T_STATS
            if now >= nxt["stats"]:
                p.push(round_data("stats"))
                nxt["stats"] = now + T_STATS
            if now >= nxt["pouls"]:
                p.pouls()
                nxt["pouls"] = now + T_POULS
        except FileNotFoundError:
            log("identifiants absents : %s" % CRED)
            time.sleep(300)
            continue
        except Exception as e:  # le pousseur ne doit jamais s'arrêter seul
            log("erreur : %s\n%s" % (e, traceback.format_exc(limit=3)))
            if isinstance(e, (urllib.error.HTTPError, KeyError)):
                fb = None  # connexion à refaire
            time.sleep(60)
            continue
        time.sleep(5)


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "boucle"
    if mode == "boucle":
        return boucle()
    if mode == "essai":
        docs = round_data("full")
        docs.update(round_data("stats"))
        for k, v in sorted(docs.items()):
            print("%-14s %7d octets" % (k, len(json.dumps(v, ensure_ascii=False, separators=(",", ":")).encode())))
        return
    fb = Firebase()
    if mode == "une":
        p = Pousseur(fb)
        n = p.push(round_data("full")) + p.push(round_data("stats"))
        p.pouls()
        print("%d documents envoyés" % n)
    elif mode == "retours":
        r = fb.call("GET", "retours", query="pageSize=300") or {}
        todo = [fields(d) for d in r.get("documents", [])]
        todo = [d for d in todo if not d.get("traite")]
        todo.sort(key=lambda d: d.get("at") or 0)
        print(json.dumps(todo, ensure_ascii=False, indent=1) if todo else "aucun verdict en attente")
    elif mode == "traite":
        rid = "".join(c if c.isalnum() or c in "_-" else "_" for c in sys.argv[2])
        rep = " ".join(sys.argv[3:])[:300]
        body = {"fields": {"traite": to_value(int(time.time() * 1000)), "reponse": to_value(rep)}}
        fb.call("PATCH", "retours/" + rid, body, query="updateMask.fieldPaths=traite&updateMask.fieldPaths=reponse"
                "&currentDocument.exists=true")
        print("traité : " + rid)
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
