#!/usr/bin/env python3
# Range des demandes finies : déplace des lignes « | L-NNN | … | » de docs/Liaison-Code-Visuel.md
# vers le tableau de docs/Liaison-Historique.md. Le texte ne change pas ; seul l'état (dernière colonne) devient
# « Fait, vérifié dans le code le 23/12 (Ironix) (avant : <ancien état>) ».
#
#   python tools/ironix/liaison-ranger.py --essai agents-rapport/liaison-rangement-2312.tsv     contrôle, n'écrit rien
#   python tools/ironix/liaison-ranger.py agents-rapport/liaison-rangement-2312.tsv             range
#   python tools/ironix/liaison-ranger.py 931 L-887                                             numéros seuls, sans empreinte
#
# Liste (.tsv) : numéro, preuve, empreinte du texte lu (facultative), séparés par des tabulations ; « # » = commentaire.
# Rejouable : une ligne déjà rangée est passée ; une ligne dont le texte a changé depuis la relecture (empreinte), ou
# reliée à un essai T- encore ouvert, RESTE dans la liaison et le script le dit.
# Refus, sans rien écrire (code 1) : numéro inconnu ou porté par deux lignes, ligne qui n'est pas adressée à Ironix, tableau
# introuvable, ou le moindre écart au contrôle (nombre de lignes L- des deux fichiers, numéros, texte à l'octet près).
import hashlib
import os
import re
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LIAISON = os.path.join(ROOT, "docs", "Liaison-Code-Visuel.md")
HISTORIQUE = os.path.join(ROOT, "docs", "Liaison-Historique.md")
ETAT = "Fait, vérifié dans le code le 23/12 (Ironix) (avant : %s)"
LIGNE = re.compile(r"\| L-(\d+) \| ")


def refuse(msg):
    print("REFUS, rien n'est écrit : " + msg)
    sys.exit(1)


def lire(chemin):
    with open(chemin, "rb") as f:
        texte = f.read().decode("utf-8")
    eol = "\r\n" if "\r\n" in texte else "\n"
    if eol == "\r\n" and re.search(r"(?<!\r)\n", texte):
        refuse("fins de ligne mélangées dans " + chemin)
    return texte.split(eol), eol


def numero(ligne):
    m = LIGNE.match(ligne)
    return int(m.group(1)) if m else None


def couper(ligne):
    """(texte jusqu'à la barre avant l'état, état, fin) ; quelques lignes n'ont pas de « | » à la fin."""
    fin = " |" if ligne.endswith(" |") else ""
    corps = ligne[: len(ligne) - len(fin)]
    texte, sep, etat = corps.rpartition(" | ")
    if not sep:
        refuse("ligne sans colonnes : " + ligne[:80])
    return texte + sep, etat, fin


def empreinte(ligne):
    return hashlib.sha256(ligne.encode("utf-8")).hexdigest()[:16]


def liste(args):
    out = {}
    for a in args:
        if re.fullmatch(r"(?:L-)?\d+", a):
            entrees = [[a]]
        else:
            with open(a, encoding="utf-8") as f:
                entrees = [l.rstrip("\r\n").split("\t") for l in f if l.strip() and not l.startswith("#")]
        for e in entrees:
            m = re.fullmatch(r"(?:L-)?(\d+)", e[0].strip())
            if not m:
                refuse("numéro illisible : " + repr(e[0]))
            n = int(m.group(1))
            if n in out:
                refuse("L-%03d deux fois dans la liste" % n)
            out[n] = e[2].strip() if len(e) > 2 else ""
    return out


def essais_ouverts(lignes):
    """T- ouverts, et numéros L- cités par leurs fiches."""
    tests, cites = set(), set()
    for l in lignes:
        m = re.match(r"- T-(\d+) \|", l)
        if m:
            tests.add(int(m.group(1)))
            cites.update(int(x) for x in re.findall(r"\bL-(\d+)", l))
    return tests, cites


def controle(avant, apres, ranges):
    """Chaque ligne L- d'avant se retrouve une fois après, identique, sauf l'état des lignes rangées ; le reste ne bouge pas."""
    (l0, h0), (l1, h1) = avant, apres
    tout0 = [x for x in l0 + h0 if numero(x) is not None]
    tout1 = [x for x in l1 + h1 if numero(x) is not None]
    if len(tout0) != len(tout1):
        refuse("%d lignes L- avant, %d après" % (len(tout0), len(tout1)))
    if Counter(map(numero, tout0)) != Counter(map(numero, tout1)):
        refuse("numéro perdu ou en double")
    if [x for x in l0 if numero(x) not in ranges] != l1:
        refuse("une autre ligne de la liaison a changé")
    nouvelles = [x for x in h1 if numero(x) in ranges]
    if [x for x in h1 if numero(x) not in ranges] != h0:
        refuse("une autre ligne de l'historique a changé")
    vieilles = {numero(x): x for x in l0 if numero(x) in ranges}
    if len(nouvelles) != len(ranges) or len(vieilles) != len(ranges):
        refuse("toutes les lignes à ranger ne sont pas arrivées")
    for x in nouvelles:
        t0, e0, _ = couper(vieilles[numero(x)])
        if not x.startswith(t0) or x[len(t0):] != ETAT % e0.strip() + " |":
            refuse("texte modifié : L-%03d" % numero(x))


def main():
    args = sys.argv[1:]
    essai = "--essai" in args
    args = [a for a in args if a != "--essai"]
    if not args:
        refuse("donner une liste .tsv ou des numéros")
    demandes = liste(args)
    l0, eol_l = lire(LIAISON)
    h0, eol_h = lire(HISTORIQUE)
    dans_l, dans_h = {}, {numero(x) for x in h0 if numero(x) is not None}
    for x in l0:
        if numero(x) is not None:
            dans_l.setdefault(numero(x), []).append(x)
    tests, cites = essais_ouverts(l0)

    ranges, deja, restent = {}, [], []
    for n, emp in demandes.items():
        lignes = dans_l.get(n, [])
        if not lignes:
            if n not in dans_h:
                refuse("L-%03d n'est ni dans la liaison ni dans l'historique" % n)
            deja.append(n)
            continue
        if len(lignes) > 1 or n in dans_h:
            refuse("L-%03d est portée par plusieurs lignes" % n)
        x = lignes[0]
        if x.split(" | ")[1].strip() != "Ironix":
            refuse("L-%03d n'est pas adressée à Ironix" % n)
        if emp and emp != empreinte(x):
            restent.append((n, "texte changé depuis la relecture"))
        elif n in cites or tests & {int(t) for t in re.findall(r"\bT-(\d+)", x)}:
            restent.append((n, "essai encore ouvert"))
        else:
            ranges[n] = x

    # Fin du tableau des demandes : la dernière ligne L- avant la première section « ## ».
    section = next((i for i, x in enumerate(h0) if x.startswith("## ")), len(h0))
    derniere = max((i for i in range(section) if numero(h0[i]) is not None), default=None)
    if derniere is None:
        refuse("tableau de l'historique introuvable")
    neuves = []
    for x in l0:  # dans l'ordre de la liaison
        if numero(x) in ranges:
            texte, etat, _ = couper(x)
            neuves.append(texte + ETAT % etat.strip() + " |")
    l1 = [x for x in l0 if numero(x) not in ranges]
    h1 = h0[: derniere + 1] + neuves + h0[derniere + 1:]
    controle((l0, h0), (l1, h1), ranges)

    if ranges and not essai:
        # L'historique d'abord : un arrêt entre les deux laisse un double, jamais une perte.
        for chemin, lignes, eol in ((HISTORIQUE, h1, eol_h), (LIAISON, l1, eol_l)):
            with open(chemin + ".tmp", "wb") as f:
                f.write(eol.join(lignes).encode("utf-8"))
            os.replace(chemin + ".tmp", chemin)
        controle((l0, h0), (lire(LIAISON)[0], lire(HISTORIQUE)[0]), ranges)

    total = sum(len(v) for v in dans_l.values())
    print("%s : %d lignes rangées, %d déjà rangées, %d laissées" % ("ESSAI" if essai else "FAIT", len(ranges), len(deja), len(restent)))
    print("Liaison : %d -> %d lignes L- ; total des deux fichiers inchangé (%d)" % (
        total, total - len(ranges), total + sum(1 for x in h0 if numero(x) is not None)))
    for n, pourquoi in restent:
        print("  reste L-%03d : %s" % (n, pourquoi))


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    main()
