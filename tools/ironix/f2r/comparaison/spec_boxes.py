# spec_boxes.py : lit la table SPEC d'un script f2r_*.luau (généré par f2r_convert.py) et calcule la boîte absolue
# (px) de chaque nœud pour un Root posé à W x H. Lecture seule. Usage : python -I spec_boxes.py <script.luau> [--w 790] [--grep motif]
import re, sys, json, argparse

def tokenize(s):
    i, n = 0, len(s)
    out = []
    while i < n:
        c = s[i]
        if c in " \t\r\n,":
            i += 1
        elif c == "-" and s.startswith("--", i):
            j = s.find("\n", i); i = n if j < 0 else j
        elif c in "{}()=[]":
            out.append(c); i += 1
        elif c == '"':
            j = i + 1; buf = []
            while s[j] != '"':
                if s[j] == "\\": buf.append(s[j + 1]); j += 2
                else: buf.append(s[j]); j += 1
            out.append(("str", "".join(buf))); i = j + 1
        else:
            m = re.match(r"-?[0-9.]+(e-?\d+)?|[A-Za-z_][A-Za-z0-9_.:]*", s[i:])
            if not m:
                i += 1; continue
            t = m.group(0); i += len(t)
            if re.match(r"-?[0-9.]", t): out.append(("num", float(t)))
            else: out.append(("id", t))
    return out

class P:
    def __init__(self, toks): self.t = toks; self.i = 0
    def peek(self): return self.t[self.i] if self.i < len(self.t) else None
    def next(self): v = self.t[self.i]; self.i += 1; return v
    def value(self):
        t = self.next()
        if t == "{": return self.table()
        if t == "(":
            v = self.value()
            # (IMG["k"] or "")
            while self.peek() != ")": self.next()
            self.next(); return v
        if isinstance(t, tuple) and t[0] in ("str", "num"): return t[1]
        if isinstance(t, tuple) and t[0] == "id":
            if t[1] in ("true", "false"): return t[1] == "true"
            if self.peek() == "(":
                self.next(); args = []
                while self.peek() != ")":
                    args.append(self.value())
                self.next()
                return {"call": t[1], "args": args}
            if self.peek() == "[":
                self.next(); k = self.value(); self.next(); return {"index": t[1], "key": k}
            return {"id": t[1]}
        raise ValueError(t)
    def table(self):
        d, arr = {}, []
        while self.peek() != "}":
            t = self.peek()
            nxt = self.t[self.i + 1] if self.i + 1 < len(self.t) else None
            if isinstance(t, tuple) and t[0] == "id" and nxt == "=":
                self.next(); self.next(); d[t[1]] = self.value()
            else:
                arr.append(self.value())
        self.next()
        if arr and not d: return arr
        if arr: d["_arr"] = arr
        return d

def load_spec(path):
    s = open(path, encoding="utf-8").read()
    a = s.index("local SPEC = {")
    b = s.index("\nlocal function build", a)
    body = s[a + len("local SPEC = "):b]
    p = P(tokenize(body))
    p.next()  # {
    return p.table()

def ud(v):
    return v["args"] if isinstance(v, dict) and v.get("call") == "UDim2.new" else [0, 0, 0, 0]

def walk(node, px, py, pw, ph, path, out, mods_of_parent=None):
    p = node.get("p", {}) if isinstance(node, dict) else {}
    pos, size = ud(p.get("Position")), ud(p.get("Size"))
    w = size[0] * pw + size[1]; h = size[2] * ph + size[3]
    an = p.get("AnchorPoint")
    ax, ay = (an["args"] if isinstance(an, dict) else [0, 0])
    x = px + pos[0] * pw + pos[1] - ax * w
    y = py + pos[2] * ph + pos[3] - ay * h
    kids = node.get("k", []) if isinstance(node.get("k"), list) else []
    mods = [k for k in kids if "n" not in k]
    asp = next((m for m in mods if m.get("c") == "UIAspectRatioConstraint"), None)
    if asp:
        r = asp["p"]["AspectRatio"]
        # FitWithinMaxSize / DominantAxis Width : on garde la largeur, sauf Root (traité par l'appelant)
        h2 = w / r
        if h2 > h and asp["p"].get("AspectType"):
            w2 = h * r; x += (w - w2) * ax; w = w2
        else:
            y += (h - h2) * ay * 0; h = h2
    name = node.get("n", "?")
    full = path + "/" + name
    rec = {"path": full, "cls": node.get("c"), "x": round(x, 1), "y": round(y, 1), "w": round(w, 1), "h": round(h, 1),
           "visible": p.get("Visible", True), "f2r": (node.get("a") or {}).get("F2R")}
    for key in ("Text", "TextScaled", "TextSize", "ScaleType", "ClipsDescendants", "BackgroundColor3", "Image", "ZIndex", "CanvasSize"):
        if key in p: rec[key] = p[key] if not isinstance(p[key], dict) else json.dumps(p[key])[:80]
    grad = next((m for m in mods if m.get("c") == "UIGradient"), None)
    if grad: rec["grad"] = json.dumps(grad["p"].get("Color"))[:140]
    out.append(rec)
    cw, ch = w, h
    if node.get("c") == "ScrollingFrame":
        cs = ud(p.get("CanvasSize"))
        ch = cs[2] * (ph if CANVAS_PARENT[0] else h) + cs[3] if (cs[2] or cs[3]) else h
    for k in kids:
        if "n" in k:
            walk(k, x, y, cw, ch, full, out)

CANVAS_PARENT = [True]

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("luau"); ap.add_argument("--w", type=float, default=844); ap.add_argument("--h", type=float, default=390)
    ap.add_argument("--grep", default=None); ap.add_argument("--json", default=None)
    a = ap.parse_args()
    spec = load_spec(a.luau)
    out = []
    for top in (spec if isinstance(spec, list) else spec.get("_arr", [])):
        walk(top, 0, 0, a.w, a.h, "", out)
    if a.json:
        json.dump(out, open(a.json, "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    for r in out:
        if a.grep is None or re.search(a.grep, r["path"]):
            print("%-95s %-14s x=%7.1f y=%7.1f w=%6.1f h=%6.1f vis=%s %s" % (r["path"][-95:], r["cls"], r["x"], r["y"], r["w"], r["h"], r["visible"], r.get("Text", "")[:30] if isinstance(r.get("Text"), str) else ""))
