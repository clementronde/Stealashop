#!/usr/bin/env python3
"""Lire et écrire docs/Liaison-Code-Visuel.md sans script jetable.
  py -I -X utf8 liaison.py lire L-1042 L-1050 T-904 [--tout]
  py -I -X utf8 liaison.py ecrire [--qui Ironix] [--sortie F] [--sec] <<'FIN'
  @ L-1042 statut=Codé, DEV (Ironix)      (statut= facultatif) puis le texte, sur autant de lignes que voulu
  @ noter T-904                           puis le texte
  @ retirer T-904 T-905
  @ neuve Clément | Titre | Débloque | Statut      puis le détail ; numéro pris tout seul
  @ fiche Cantin, à deux | Sujet : ...     nouvelle fiche T-, sous la dernière du même métier
  FIN
Tout ou rien : une ligne absente, en double ou mal formée arrête sans rien écrire. Garde CRLF et le reste octet pour octet.
N'écrit que le fichier (ou --sortie) ; ni git add, ni commit, ni push."""
import argparse,datetime,os,re,subprocess,sys
sys.stdin.reconfigure(encoding='utf-8');sys.stdout.reconfigure(encoding='utf-8')
REL='docs/Liaison-Code-Visuel.md'
def stop(m):sys.exit('liaison.py : '+m+' ; rien écrit')
def racine():
    r=subprocess.run(['git','rev-parse','--show-toplevel'],capture_output=True,text=True,encoding='utf-8');return r.stdout.strip() or stop('hors dépôt')
def cle(i):return '| '+i+' |' if i[0]=='L' else '- '+i+' |'
def seule(L,i):
    k=[n for n,l in enumerate(L) if l.startswith(cle(i))]
    if len(k)!=1:stop(f'{i} trouvée {len(k)} fois')
    return k[0]
def texte(x,quoi):
    t='<br>'.join(l.strip() for l in x if l.strip())
    if not t:stop(f'{quoi} : texte vide')
    if ' | ' in t:stop(f'{quoi} : « | » dans le texte casserait le tableau')
    return t
def lire(L,ids,tout,histo):
    V=[]
    for i in ids:
        k=[l for l in L if l.startswith(cle(i))]
        if not k:
            H=open(histo,encoding='utf-8').read().replace('\r','').split('\n') if os.path.exists(histo) else [];k=[l for l in H if l.startswith(cle(i))]
            print(f'{i} : '+('fermée, lue dans l\'historique' if k else 'introuvable (liaison et historique)'))
        if len(k)>1:print(f'{i} : {len(k)} lignes portent ce numéro')
        V+=[(i,l) for l in k]
    for i,l in V:
        if tout or i[0]=='T' or len(l)<1400:print(l);continue
        c=l.rstrip(' |').split(' | ')
        if len(c)<7:print(l);continue
        d=' | '.join(c[3:-3]);p=re.split(r'<br>(?=\*\*[^*<]{0,60}\d)',d)
        print(f"{i} | {c[1]} | {c[2]}\n  STATUT : {c[-1]}\n  DEMANDE : {p[0][:700]}{' […]' if len(p[0])>700 else ''}")
        fin=p[1:][-2:];cache=len(d)-min(700,len(p[0]))-sum(map(len,fin))
        for x in fin:print('  > '+x)
        if cache>0:print(f'  ({len(p)-1} réponses ; {cache} caractères cachés, --tout pour tout lire)')
def ecrire(L,src,qui,brut,autre):
    B=[]
    for l in src.replace('\r\n','\n').split('\n'):
        if l.startswith('@ '):B.append([l[2:].strip(),[]])
        elif B:B[-1][1].append(l)
        elif l.strip():stop('la première ligne doit commencer par « @ »')
    if not B:stop('aucune opération')
    n=datetime.datetime.now();sig='' if brut else f'**{qui}, {n:%d/%m}, {n.hour} h {n:%M}** : ';dit=[]
    num=lambda S:[int(m.group(1)) for l in S for m in [re.match(r'\| L-(\d+) \|',l)] if m]
    for tete,corps in B:
        if m:=re.fullmatch(r'(L-\d+)(?:\s+statut=(.+))?',tete):
            i,st=m.groups();k=seule(L,i);c=L[k].rsplit(' | ',3)
            if len(c)!=4 or not L[k].endswith(' |'):stop(f'{i} mal formée')
            if any(x.strip() for x in corps):c[0]+='<br>'+sig+texte(corps,i)
            elif not st:stop(f'{i} : ni texte ni statut')
            av=c[3][:-2]
            if st:c[3]=st.strip()+' |'
            L[k]=' | '.join(c);dit.append(f'{i} : +{len(texte(corps,i)) if any(x.strip() for x in corps) else 0} car.'+(f' ; statut « {av[:50]} » -> « {st[:50]} »' if st else ''))
        elif m:=re.fullmatch(r'noter (T-\d+)',tete):
            k=seule(L,m[1]);L[k]=L[k].rstrip()+' '+sig+texte(corps,m[1]);dit.append(m[1]+' : note ajoutée')
        elif re.fullmatch(r'retirer( T-\d+)+',tete):
            for i in tete.split()[1:]:del L[seule(L,i)]
            dit.append('retirées : '+' '.join(tete.split()[1:]))
        elif tete.startswith('neuve '):
            c=[x.strip() for x in tete[6:].split('|')]
            if len(c)!=4:stop('neuve : il faut Pour | Titre | Débloque | Statut')
            N=max(num(L)+num(autre))+1;k=max(n for n,l in enumerate(L) if re.match(r'\| L-\d+ \|',l))
            t=texte(corps,'neuve');L.insert(k+1,f"| L-{N} | {c[0]} | **{c[1].strip('*')}** | {t} | {c[2]} | {qui}, {n:%Y-%m-%d} | {c[3]} |");dit.append(f'L-{N} créée')
        elif tete.startswith('fiche '):
            q=tete[6:];k=[n for n,l in enumerate(L) if l.startswith('Prochain numéro : **T-')]
            if len(k)!=1 or ' | ' not in q:stop('fiche : il faut Qui | Sujet, et la ligne « Prochain numéro »')
            N=int(re.search(r'T-(\d+)',L[k[0]])[1]);L[k[0]]=L[k[0]].replace(f'T-{N}',f'T-{N+1}')
            w=q.split()[0].rstrip(',');p=max((n for n,l in enumerate(L) if re.match(r'- T-\d+ \| '+re.escape(w),l)),default=None)
            if p is None:stop(f'aucune fiche de {w} pour la placer')
            L.insert(p+1,f'- T-{N} | {q}');dit.append(f'T-{N} créée')
        else:stop(f'opération inconnue « {tete[:60]} »')
    return dit
def main():
    a=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('quoi',choices=['lire','ecrire']);a.add_argument('ids',nargs='*');a.add_argument('--tout',action='store_true')
    a.add_argument('--fichier');a.add_argument('--sortie');a.add_argument('--qui',default='Ironix');a.add_argument('--sec',action='store_true');a.add_argument('--brut',action='store_true',help='sans signature')
    o=a.parse_args();f=o.fichier or os.path.join(racine(),REL)
    b=open(f,'rb').read();crlf=b.count(b'\r\n')*2>b.count(b'\n');L=b.decode('utf-8').replace('\r\n','\n').split('\n')
    if o.quoi=='lire':return lire(L,o.ids,o.tout,os.path.join(os.path.dirname(os.path.abspath(f)),'Liaison-Historique.md'))
    autre=[]
    if not o.fichier: # numéro libre aussi vis-à-vis de ce que l'autre a déjà poussé
        g=subprocess.run(['git','show','origin/main:'+REL],capture_output=True);autre=g.stdout.decode('utf-8','replace').split('\n') if g.returncode==0 else []
    dit=ecrire(L,sys.stdin.read(),o.qui,o.brut,autre)
    if any(re.match(r'(<<<<<<<|=======|>>>>>>>)',l) for l in L):stop('marqueurs de conflit dans le fichier')
    if not o.sec:open(o.sortie or f,'wb').write(('\r\n' if crlf else '\n').join(L).encode('utf-8'))
    print('\n'.join(dit[:5])+(f'\n… {len(dit)-5} autres' if len(dit)>5 else '')+(' (essai, rien écrit)' if o.sec else ''))
if __name__=='__main__':main()
