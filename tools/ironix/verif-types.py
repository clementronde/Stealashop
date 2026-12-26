#!/usr/bin/env python3
"""Typecheck A/B (luau-lsp, ancien et nouveau solveur) entre deux versions du code, sans copie à préparer.

    python tools/ironix/verif-types.py <avant> <après>     avant, après = commit, branche, ou dossier contenant src/
    python tools/ironix/verif-types.py <après>              avant = origin/main (point de départ commun)

Chaque version est analysée une seule fois : le résultat est rangé sous l'empreinte de tout src/, de luau-lsp, de ses
définitions et de ce fichier. Même contenu = même résultat, d'où qu'il vienne ; un octet changé = nouvelle analyse.
Une analyse coupée, plantée ou avec un « Unknown require » n'est jamais rangée.
Sortie : 0 = aucune erreur nouvelle ; 1 = erreurs nouvelles ; 2 = outil introuvable ; 3 = rien vérifié ; 4 = Unknown require.
TYPES_SANS_CACHE=1 : tout refaire."""
import sys,os,re,glob,json,hashlib,subprocess,shutil,tempfile,time,collections
from concurrent.futures import ThreadPoolExecutor
for s in(sys.stdout,sys.stderr): s.reconfigure(encoding='utf-8')
H=os.path.expanduser('~'); A=os.environ.get('APPDATA',''); T0=time.time()
def fin(c,m): print('types : '+m,file=sys.stderr); sys.exit(c)
def dernier(motif):
    l=glob.glob(motif); return max(l,key=lambda p:[int(n) for n in re.findall(r'\d+',p)]) if l else None
LSP=os.environ.get('LUAU_LSP') or dernier(H+'/.vscode/extensions/johnnymorganz.luau-lsp-*-win32-x64/bin/server.exe')
ROJO=os.environ.get('ROJO') or dernier(H+'/.rokit/tool-storage/rojo-rbx/rojo/*/rojo.exe')
DEF=A+'/Code/User/globalStorage/johnnymorganz.luau-lsp/globalTypes.PluginSecurity.d.luau'
for n,p in(('luau-lsp',LSP),('rojo',ROJO),('définitions Roblox',DEF)):
    if not p or not os.path.isfile(p): fin(2,f'{n} introuvable ({p}) : rien vérifié')
LOC=os.environ.get('TYPES_CACHE') or os.path.join(os.environ.get('LOCALAPPDATA',H),'steal-types')
def git(*a,**k): return subprocess.run(['git',*a],capture_output=True,**k)
def sha(b): return hashlib.sha256(b).hexdigest()
def lire(p):
    with open(p,'rb') as f: return f.read()
OUTILS=sha(b'\0'.join([lire(os.path.abspath(__file__)).replace(b'\r\n',b'\n'),LSP.encode(),str(os.path.getsize(LSP)).encode(),lire(DEF)]))[:16]
def poser(quoi,d):
    """met src/ de cette version dans d"""
    if os.path.isdir(os.path.join(quoi,'src')): shutil.copytree(os.path.join(quoi,'src'),os.path.join(d,'src')); return quoi
    r=git('rev-parse','--verify','--quiet',quoi+'^{commit}',text=True)
    if r.returncode: fin(3,f'« {quoi} » n’est ni un commit ni un dossier avec src/ : rien vérifié')
    t=git('archive','--format=tar',r.stdout.strip(),'src')
    if t.returncode: fin(3,'git archive a échoué : '+t.stderr.decode('utf8','replace')[:200])
    import tarfile,io
    with tarfile.open(fileobj=io.BytesIO(t.stdout)) as z: z.extractall(d,filter='data')
    return r.stdout.strip()[:9]
def analyser(quoi,nom,W):
    # un commit : l'empreinte git de src/ suffit pour retrouver le résultat, sans rien extraire
    al=None
    if not os.path.isdir(os.path.join(quoi,'src')):
        r=git('rev-parse',quoi+'^{commit}',quoi+':src',text=True); r=r.stdout.split() if r.returncode==0 else []
        if len(r)==2:
            al=os.path.join(LOC,'arbre-'+r[1]+'-'+OUTILS)
            if os.path.isfile(al) and not os.environ.get('TYPES_SANS_CACHE'):
                f=os.path.join(LOC,lire(al).decode())
                if os.path.isfile(f): return r[0][:9],json.load(open(f,encoding='utf8')),True
    d=os.path.join(W,nom); os.makedirs(d); v=poser(quoi,d); fs=[]
    for r,_,f in os.walk(os.path.join(d,'src')): fs+=[os.path.join(r,x) for x in f]
    rel=lambda p:os.path.relpath(p,d).replace('\\','/')
    fs.sort(key=rel); cle=sha('\n'.join(rel(p)+' '+sha(lire(p).replace(b'\r\n',b'\n')) for p in fs).encode())[:32]+'-'+OUTILS
    c=os.path.join(LOC,cle+'.json')
    def alias():
        if al: open(al,'w').write(os.path.basename(c))
    if os.path.isfile(c) and not os.environ.get('TYPES_SANS_CACHE'): alias(); return v,json.load(open(c,encoding='utf8')),True
    D=d.replace('\\','/'); P=lambda x:{'$path':f'{D}/src/{x}'}
    json.dump({'name':'S','tree':{'$className':'DataModel','ReplicatedStorage':{'Shared':P('shared')},'ServerScriptService':{'Server':P('server')},
        'StarterPlayer':{'StarterPlayerScripts':{'Client':P('client')}}}},open(d+'/default.project.json','w'))
    m=d+'/sourcemap.json'; r=subprocess.run([ROJO,'sourcemap',d+'/default.project.json','-o',m],capture_output=True)
    if r.returncode or not os.path.isfile(m): fin(3,'rojo sourcemap a échoué : rien vérifié')
    # rojo écrit des chemins relatifs quand projet et code sont sur le même disque : luau-lsp les veut entiers
    def entier(n):
        n['filePaths']=[os.path.normpath(os.path.join(d,p)).replace('\\','/').replace('//?/','') for p in n.get('filePaths',[])]; [entier(e) for e in n.get('children',[])]
    j=json.load(open(m,encoding='utf8')); entier(j); json.dump(j,open(m,'w',encoding='utf8'))
    liste=[rel(p) for p in fs if p.endswith('.luau') and '/Packages/' not in rel(p)]
    def solveur(s):
        x=[LSP,'analyze']+(['--flag:LuauSolverV2=true'] if s=='nouveau' else [])+['--platform=roblox','--sourcemap='+m,'--definitions=@roblox='+DEF]+liste
        try: r=subprocess.run(x,cwd=d,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=280)
        except subprocess.TimeoutExpired: fin(3,f'analyse {v} ({s}) coupée après 280 s : rien vérifié')
        o=r.stdout.decode('utf8','replace')
        if r.returncode not in(0,1): fin(3,f'analyse {v} ({s}) plantée (code {r.returncode}) : rien vérifié\n'+o[-400:])
        e=set()
        for l in o.splitlines():
            if 'TypeError' in l or 'SyntaxError' in l:
                l=l.replace('\\','/'); l=re.sub(r'^.*/src/','src/',l); l=re.sub(r' \[[^]]*\]','',l,count=1); e.add(re.sub(r'\((\d+),\d+\)',r':\1',l,count=1))
        return sorted(e)
    with ThreadPoolExecutor(2) as ex: fu={s:ex.submit(solveur,s) for s in('ancien','nouveau')}; R={s:f.result() for s,f in fu.items()}
    R['fichiers']=len(liste); R['inconnus']=sum('Unknown require' in l for s in('ancien','nouveau') for l in R[s])
    if not R['inconnus'] and liste:
        os.makedirs(LOC,exist_ok=True); t=c+f'.{os.getpid()}.{nom}'; json.dump(R,open(t,'w',encoding='utf8'),ensure_ascii=False); os.replace(t,c); alias()
    return v,R,False
def main():
    a=sys.argv[1:]
    if len(a)==1:
        b=git('merge-base','origin/main',a[0],text=True); a=[b.stdout.strip() or 'origin/main',a[0]]
    if len(a)!=2: sys.exit(__doc__)
    W=tempfile.mkdtemp(prefix='types-')
    try:
        with ThreadPoolExecutor(2) as ex: r=[f.result() for f in[ex.submit(analyser,q,n,W) for q,n in zip(a,'AB')]]
    finally: shutil.rmtree(W,ignore_errors=True)
    for (v,R,rep),n in zip(r,('avant','après')): print(f"{n} {v} : ancien solveur {len(R['ancien'])} erreurs, nouveau {len(R['nouveau'])} ; {R['fichiers']} fichiers ; require inconnus {R['inconnus']}"+(' (déjà analysé)' if rep else ''))
    if not r[1][1]['fichiers']: fin(3,'aucun fichier analysé')
    n=lambda l:collections.Counter(re.sub(r'\.luau:\d+:','.luau:',x) for x in l); neuf=0
    for s in('ancien','nouveau'):
        x,y=n(r[0][1][s]),n(r[1][1][s])
        for k in sorted((x-y)): print(f'- {s} : {k[:240]}')
        for k in sorted((y-x)):
            neuf+=1; li=[l for l in r[1][1][s] if re.sub(r'\.luau:\d+:','.luau:',l)==k]; print(f'+ {s} : {" | ".join(li)[:300]}')
    print(f'{neuf} erreur(s) nouvelle(s), {time.time()-T0:.1f} s')
    if r[0][1]['inconnus']+r[1][1]['inconnus']: fin(4,'« Unknown require » : des modules ne sont pas vérifiés, ce résultat ne valide rien')
    sys.exit(1 if neuf else 0)
main()
