# Inventaire des remotes client -> serveur (chef code, 29/11).
# Lit src/shared/Net/Definitions.luau et cherche dans src/server chaque gestionnaire
# (Net.Server.<Nom>:Connect, aussi (Net.Server :: any).<Nom>:Connect et Net.Server["<Nom>"]:Connect).
# Écrit la partie générée de docs/claude/inventaire-remotes.md, entre les deux marqueurs ; le reste du
# fichier (l'audit de confiance, écrit à la main) est gardé tel quel.
# Usage : py -I -X utf8 tools/ironix/inventaire-remotes.py   (depuis la racine du dépôt)
import os, re

DEFS = 'src/shared/Net/Definitions.luau'
SERVER = 'src/server'
OUT = 'docs/claude/inventaire-remotes.md'
BEGIN = '<!-- debut genere par tools/ironix/inventaire-remotes.py : ne pas modifier a la main -->'
END = '<!-- fin genere -->'


def rd(p):
    with open(p, encoding='utf-8') as f:
        return f.read()


def strip_comments(src):
    # Retire les commentaires Luau (-- ... et --[[ ... ]]) hors chaînes simples.
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c in '"\'':
            j = i + 1
            while j < n and src[j] != c:
                j += 2 if src[j] == '\\' else 1
            out.append(src[i:j + 1]); i = j + 1
        elif c == '`':
            j = src.index('`', i + 1); out.append(src[i:j + 1]); i = j + 1
        elif src.startswith('--[[', i):
            j = src.index(']]', i); out.append('\n' * src.count('\n', i, j)); i = j + 2
        elif src.startswith('--', i):
            j = src.find('\n', i); i = n if j < 0 else j
        else:
            out.append(c); i += 1
    return ''.join(out)


defs_src = strip_comments(rd(DEFS))
consts = {m.group(1): m.group(2) for m in re.finditer(r'local\s+(MAX_[A-Z_]+)\s*=\s*([0-9_.e]+)', defs_src)}
helpers = {  # fonctions d'aide de Definitions (relues ici pour ne pas les deviner)
    'id': 'string 1..' + consts.get('MAX_ID_LENGTH', '?'),
    'index': 'int ' + '1..' + consts.get('MAX_INDEX', '?'),
    'holdPhase': 'string 1..8 (Begin/End/Cancel)',
}
m = re.search(r'local function holdPhase\(\)[^{]*\{([^}]*)\}', defs_src)
if m:
    mx = re.search(r'Max\s*=\s*(\w+)', m.group(1))
    if mx:
        helpers['holdPhase'] = 'string 1..' + consts.get(mx.group(1), mx.group(1)) + ' (Begin/End/Cancel)'
budgets = {b.group(1): (b.group(2), b.group(3)) for b in re.finditer(
    r'(\w+)\s*=\s*\{\s*RatePerSecond\s*=\s*([0-9.]+)\s*,\s*Burst\s*=\s*([0-9.]+)\s*\}', defs_src)}


def top_blocks(s, start):
    # Blocs { ... } de premier niveau dans la table qui s'ouvre à s[start].
    depth, cur, blocks = 0, None, []
    for i in range(start, len(s)):
        c = s[i]
        if c == '{':
            depth += 1
            if depth == 2:
                cur = i
        elif c == '}':
            if depth == 2:
                blocks.append(s[cur:i + 1])
            depth -= 1
            if depth == 0:
                break
    return blocks


def val(v):
    v = v.strip()
    return consts.get(v, v)


def fmt_arg(a):
    a = a.strip().rstrip(',').strip()
    h = re.match(r'(\w+)\(\s*"?(\w*)"?\s*\)$', a)
    if h:
        return (h.group(2) or 'phase') + ' : ' + helpers.get(h.group(1), h.group(1) + '()')
    f = dict(re.findall(r'(\w+)\s*=\s*("[^"]*"|[^,}\s]+)', a))
    name = f.get('Name', '?').strip('"')
    kind = f.get('Kind', '?').strip('"')
    lo, hi = f.get('Min'), f.get('Max')
    if kind == 'string' and lo is None:
        lo = '1'
    bound = ''
    if lo is not None or hi is not None:
        bound = ' ' + (val(lo) if lo is not None else '') + '..' + (val(hi) if hi is not None else '')
    opt = ' (facultatif)' if f.get('Optional') == 'true' else ''
    return f'{name} : {kind}{bound}{opt}'


def split_args(body):
    items, depth, cur = [], 0, ''
    for c in body:
        if c in '({':
            depth += 1
        elif c in ')}':
            depth -= 1
        if c == ',' and depth == 0:
            items.append(cur); cur = ''
        else:
            cur += c
    if cur.strip():
        items.append(cur)
    return [x for x in items if x.strip()]


lst = defs_src.index('local List')
remotes = []
for b in top_blocks(defs_src, defs_src.index('= {', lst) + 2):
    name = re.search(r'Name\s*=\s*"(\w+)"', b).group(1)
    if 'ClientToServer' not in b:
        continue
    am = re.search(r'Args\s*=\s*\{', b)
    i, depth = am.end() - 1, 0
    for j in range(i, len(b)):
        depth += {'{': 1, '}': -1}.get(b[j], 0)
        if depth == 0:
            break
    args = [fmt_arg(a) for a in split_args(b[i + 1:j])]
    rate = re.search(r'RatePerSecond\s*=\s*([0-9.]+)', b)
    jitter = re.search(r'Jitter\s*=\s*([0-9.]+)', b)
    budget = re.search(r'Budget\s*=\s*"(\w+)"', b)
    lim = (rate.group(1) + '/s') if rate else 'aucun'
    if jitter:
        lim += ' régulier (Jitter ' + jitter.group(1) + ')'
    if budget:
        r, bu = budgets.get(budget.group(1), ('?', '?'))
        lim += f' + budget {budget.group(1)} ({r}/s, réserve {bu})'
    remotes.append((name, args, lim))

# --- gestionnaires côté serveur ---
files = []
for root, _, fs in os.walk(SERVER):
    for f in fs:
        if f.endswith('.luau'):
            files.append(os.path.join(root, f).replace('\\', '/'))
files.sort()
conn_re = re.compile(r'\(?\s*Net\.Server(?:\s*::\s*any\s*\))?\s*(?:\.(\w+)|\[\s*"(\w+)"\s*\])\s*:\s*Connect\s*\(\s*(function\b|[\w.]+)')
handlers = {}
for path in files:
    lines = rd(path).splitlines()
    for n, ln in enumerate(lines, 1):
        if ln.lstrip().startswith('--'):
            continue
        for m in conn_re.finditer(ln):
            nm = m.group(1) or m.group(2)
            fn = m.group(3)
            where = f'{path}:{n}'
            if fn != 'function':
                for k, l2 in enumerate(lines, 1):
                    if re.match(rf'\s*local\s+function\s+{re.escape(fn)}\s*\(', l2) or re.match(rf'\s*(local\s+)?{re.escape(fn)}\s*=\s*function', l2):
                        where += f' ({fn}, l. {k})'
                        break
                else:
                    where += f' ({fn})'
            # conditions qui entourent le Connect : lignes « if … then » moins indentées, en remontant
            ind = len(ln) - len(ln.lstrip('\t '))
            conds = []
            for k in range(n - 2, -1, -1):
                l2 = lines[k]
                if not l2.strip() or l2.lstrip().startswith('--'):
                    continue
                i2 = len(l2) - len(l2.lstrip('\t '))
                if i2 < ind:
                    s = l2.strip()
                    if s.startswith(('if ', 'elseif ')):
                        conds.append(re.sub(r'\s+then\s*(--.*)?$', '', s))
                    elif s.startswith('else'):
                        conds.append('else')
                    if s.startswith(('function', 'local function', 'return function')) or i2 == 0:
                        break
                    ind = i2
            if conds:
                where += ' ; sous ' + ' / '.join(reversed(conds))
            handlers.setdefault(nm, []).append(where)

# --- écriture ---
rows = ['| Remote | Arguments (bornes de Definitions) | Débit limité | Gestionnaire (fichier:ligne) |',
        '| --- | --- | --- | --- |']
missing = []
for name, args, lim in remotes:
    h = handlers.get(name)
    if not h:
        missing.append(name)
    rows.append('| `{}` | {} | {} | {} |'.format(
        name, '<br>'.join(args) if args else '(aucun)', lim,
        '<br>'.join('`' + x.replace('|', '/') + '`' for x in h) if h else '**aucun trouvé**'))
gen = [BEGIN, '',
       f'{len(remotes)} remotes client → serveur dans `{DEFS}` ; {len(remotes) - len(missing)} ont au moins un gestionnaire dans `{SERVER}`.',
       '« sous … » : conditions `if` qui entourent le `Connect` (un gestionnaire branché seulement si un interrupteur est vrai au démarrage).',
       'Net contrôle nombre, types, bornes et débit ; les règles de jeu restent dans le gestionnaire.', '']
gen += rows
if missing:
    gen += ['', 'Sans gestionnaire trouvé : ' + ', '.join('`' + x + '`' for x in missing) + '.']
gen += ['', END]
gen_txt = '\n'.join(gen)

if os.path.exists(OUT):
    old = rd(OUT)
    if BEGIN in old and END in old:
        new = old[:old.index(BEGIN)] + gen_txt + old[old.index(END) + len(END):]
    else:
        new = old.rstrip('\n') + '\n\n' + gen_txt + '\n'
else:
    new = '# Inventaire des remotes client → serveur\n\n' + gen_txt + '\n'
with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
    f.write(new)
print(f'{len(remotes)} remotes client -> serveur, {len(missing)} sans gestionnaire ; écrit {OUT}')
