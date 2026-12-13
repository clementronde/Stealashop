#!/usr/bin/env bash
# Gardes git de Steal a Shop (Cantin, 13/12), sur le modèle de guard-src-push.sh.
# Hook PreToolUse de Claude Code (outils Bash et PowerShell) : reçoit l'appel d'outil en JSON sur stdin.
# Code de sortie 2 = appel bloqué, le message sur stderr est renvoyé à Claude.
#
#  1. Refuse « git add -A », « --all », « . », « docs », « docs/ » (et ./, .., :/, *, docs/*, -Av…) et
#     « git commit -a », « -am », « --all » : on ajoute des fichiers nommés (vidéos de Clément, fichiers non suivis).
#  2. Refuse « git push » quand un rebase ou un merge est en cours dans le dépôt visé (incident du 11/12 : rebase
#     raté puis push = fusion partielle sur main). Dépôt visé : dossier de la session (champ cwd), puis les « cd » ou
#     « Set-Location » qui précèdent dans la commande, puis « git -C ». Worktrees compris (git rev-parse --absolute-git-dir).
#     Refuse aussi un « git push » lancé dans le même appel après un « git rebase », « merge » ou « pull » dont l'échec
#     n'arrête pas la suite (pipe, « ; », saut de ligne ; seuls « && » et le « if ($?) » de PowerShell protègent) :
#     c'est la forme de l'incident (« git rebase … | tail » en conflit, puis push), que l'état du dépôt ne montre pas
#     encore au moment où le hook regarde.
#
# La commande est découpée comme le ferait le shell (guillemets, ;, &&, |, sous-commandes, heredocs, here-strings
# PowerShell, bash -c "…") : un message de commit qui cite « git add -A » ne déclenche rien.
# Essai à la main :
#   printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git add -A"}}' | bash .claude/hooks/guard-git.sh

input=$(cat)

# Filtre rapide : seules les commandes git add, commit et push nous intéressent.
case "$input" in *git*) ;; *) exit 0 ;; esac
case "$input" in *add*|*commit*|*push*) ;; *) exit 0 ;; esac

# Analyse (gawk). Sortie, champs séparés par \037 : « CWD dossier », puis par appel git concerné
# « REFUS commande » ou « PUSH cd-successifs git-C risque » (listes séparées par \034 ; risque = 1 quand un rebase,
# merge ou pull non protégé précède le push dans la même commande).
analyse=$(printf '%s' "$input" | awk '
function remplace(x, c, par,    n, p, i, r) {
	n = split(x, p, c); r = p[1]
	for (i = 2; i <= n; i++) r = r par p[i]
	return r
}
# Valeur texte d une cle du JSON (echappements JSON decodes).
function texte(k,    x) {
	x = V[k]
	if (x !~ /^"/) return x
	x = substr(x, 2, length(x) - 2)
	gsub(/\\n/, "\n", x); gsub(/\\t/, "\t", x); gsub(/\\r/, "", x); gsub(/\\\//, "/", x)
	x = remplace(x, "\002", "\""); return remplace(x, "\001", "\\")
}
function refus(x) { print "REFUS\037" x }
# Delimiteur de heredoc qui commence en i (<<) ; renvoie le nombre de heredocs en attente, POS = dernier caractere lu.
function lit_heredoc(cmd, i, HD, HDT, nh,    L, p, t, d, c, j) {
	L = length(cmd); p = i + 2; t = 0; d = ""
	if (substr(cmd, p, 1) == "-") { t = 1; p++ }
	while (substr(cmd, p, 1) ~ /[ \t]/) p++
	c = substr(cmd, p, 1)
	if (c == "\047" || c == "\"") {
		j = index(substr(cmd, p + 1), c)
		if (j == 0) { POS = i + 1; return nh }
		d = substr(cmd, p + 1, j - 1); p += j + 1
	} else {
		while (p <= L) { c = substr(cmd, p, 1); if (index(" \t\r\n;&|()<>\"\047", c)) break; if (c != "\\") d = d c; p++ }
	}
	POS = p - 1
	if (d == "") return nh
	nh++; HD[nh] = d; HDT[nh] = t
	return nh
}
# Saute les corps des heredocs en attente ; i = le saut de ligne qui les precede. Renvoie la nouvelle position.
function saute_heredocs(cmd, i, HD, HDT, nh,    L, h, p, reste, j, ligne) {
	L = length(cmd); p = i + 1
	for (h = 1; h <= nh && p <= L; ) {
		reste = substr(cmd, p); j = index(reste, "\n")
		ligne = j ? substr(reste, 1, j - 1) : reste
		sub(/\r$/, "", ligne); if (HDT[h]) sub(/^\t+/, "", ligne)
		if (ligne == HD[h]) h++
		p = j ? p + j : L + 1
	}
	return p - 1
}
# Decoupe une commande en commandes simples et en mots ; ps = regles PowerShell.
function decoupe(cmd, ps, prof,    L, i, c, n, mot, a_mot, W, nw, cible, redir, coupe, term, esc, HD, HDT, nh, j, q) {
	if (prof > 2) return
	L = length(cmd); nw = 0; mot = ""; a_mot = 0; cible = 0; nh = 0
	esc = ps ? "`" : "\\"
	for (i = 1; i <= L + 1; i++) {
		c = (i <= L) ? substr(cmd, i, 1) : ";"
		coupe = 0; redir = 0
		if (c == "\047") {
			j = index(substr(cmd, i + 1), "\047")
			if (j == 0) { mot = mot substr(cmd, i + 1); a_mot = 1; i = L; continue }
			mot = mot substr(cmd, i + 1, j - 1); a_mot = 1; i += j; continue
		}
		if (c == "\"") {
			for (i++; i <= L; i++) {
				c = substr(cmd, i, 1)
				if (c == "\"") break
				if (c == esc && i < L) {
					q = substr(cmd, i + 1, 1)
					if (ps || index("$`\"\\\n", q)) { i++; if (q != "\n") mot = mot q; continue }
				}
				if (!ps && c == "<" && substr(cmd, i, 2) == "<<" && substr(cmd, i + 2, 1) != "<") {
					nh = lit_heredoc(cmd, i, HD, HDT, nh); i = POS; continue
				}
				if (c == "\n" && nh) { i = saute_heredocs(cmd, i, HD, HDT, nh); nh = 0; delete HD; delete HDT; continue }
				mot = mot c
			}
			a_mot = 1; continue
		}
		if (c == esc && i < L) {
			q = substr(cmd, i + 1, 1); i++
			if (q == "\r" && substr(cmd, i + 1, 1) == "\n") i++
			else if (q != "\n") { mot = mot q; a_mot = 1 }
			continue
		}
		if (ps && c == "@" && index("\047\"", q = substr(cmd, i + 1, 1)) && substr(cmd, i + 2) ~ /^\r?\n/) {
			j = index(substr(cmd, i + 2), "\n" q "@")
			if (j == 0) { mot = mot substr(cmd, i + 2); a_mot = 1; i = L; continue }
			mot = mot substr(cmd, i + 2, j - 1); a_mot = 1; i += j + 3; continue
		}
		if (c == "#" && !a_mot) {
			j = index(substr(cmd, i), "\n"); i = j ? i + j - 2 : L; continue
		}
		if (ps && c == "<" && substr(cmd, i + 1, 1) == "#") {
			j = index(substr(cmd, i), "#>"); i = j ? i + j : L; continue
		}
		if (c == " " || c == "\t" || c == "\r") coupe = 1
		else if (c == ">" || c == "<") {
			coupe = 1; redir = 1
			if (!ps && c == "<" && substr(cmd, i, 2) == "<<" && substr(cmd, i + 2, 1) != "<") {
				nh = lit_heredoc(cmd, i, HD, HDT, nh); i = POS; redir = 0
			} else {
				if (a_mot && mot ~ /^[0-9]*$/) { mot = ""; a_mot = 0 }
				while (index("<>&", substr(cmd, i + 1, 1)) && i < L) i++
			}
		}
		else if (index("\n;&|()", c) || (ps && index("{}", c)) || (!ps && c == "`")) coupe = 2
		else { mot = mot c; a_mot = 1; continue }

		if (a_mot) { if (cible) cible = 0; else W[++nw] = mot }
		mot = ""; a_mot = 0
		if (redir) cible = 1
		if (coupe == 2) {
			term = c
			if (c == "&" && substr(cmd, i + 1, 1) == "&") { term = "&&"; i++ }
			else if (c == "|" && substr(cmd, i + 1, 1) == "|") { term = "||"; i++ }
			if (nw) { traite(W, nw, ps, prof); if (OP && term != "&&" && !index("(){}", term)) RISQUE = 1 }
			nw = 0; delete W; cible = 0
			if (c == "\n" && nh) { i = saute_heredocs(cmd, i, HD, HDT, nh); nh = 0; delete HD; delete HDT }
		}
	}
}
function traite(W, nw, ps, prof,    k, p, j, C, sous) {
	k = 1
	while (k <= nw && (W[k] ~ /^(\{|\}|!|then|do|else|elif|if|while|until|time|command|exec|nohup|env|sudo|\.)$/ || W[k] ~ /^[A-Za-z_][A-Za-z0-9_]*=/)) k++
	if (k > nw) return
	p = tolower(W[k])
	if (p == "$?") { RISQUE = 0; return }
	if (p ~ /^(cd|chdir|set-location|sl|pushd|push-location)$/) {
		for (j = nw; j > k; j--) if (W[j] !~ /^-/ && tolower(W[j]) != "/d") break
		if (j > k) CDS = CDS (CDS == "" ? "" : "\034") W[j]
		return
	}
	if (p ~ /(^|[\/\\])(bash|sh|zsh|pwsh|powershell|cmd)(\.exe)?$/) {
		for (j = k + 1; j < nw; j++) if (tolower(W[j]) ~ /^(-c|-lc|-command|\/c)$/) { decoupe(W[j + 1], p ~ /(pwsh|powershell)(\.exe)?$/, prof + 1); break }
		return
	}
	if (p !~ /(^|[\/\\])git(\.exe)?$/) return
	C = ""; j = k + 1
	while (j <= nw && W[j] ~ /^-/) {
		if (W[j] == "-C") { if (j < nw) C = C (C == "" ? "" : "\034") W[j + 1]; j += 2; continue }
		if (W[j] == "-c" || W[j] ~ /^--(git-dir|work-tree|namespace|config-env|super-prefix)$/) { j += 2; continue }
		j++
	}
	if (j > nw) return
	sous = W[j]
	if (sous == "add") verifie_add(W, j, nw)
	else if (sous == "commit") verifie_commit(W, j, nw)
	else if (sous == "push") print "PUSH\037" CDS "\037" C "\037" RISQUE
	else if (sous ~ /^(rebase|merge|pull)$/) OP = 1
}
function verifie_add(W, j, nw,    m, a, b, fin) {
	fin = 0
	for (m = j + 1; m <= nw; m++) {
		a = W[m]
		if (!fin && a == "--") { fin = 1; continue }
		if (!fin && a ~ /^--/) {
			if (a == "--all" || a == "--no-ignore-removal") refus("git add " a)
			else if (a == "--pathspec-from-file" || a == "--chmod") m++
			continue
		}
		if (!fin && a ~ /^-/) { if (a ~ /A/) refus("git add " a); continue }
		b = tolower(a); gsub(/\\/, "/", b)
		while (sub(/^\.\//, "", b)) ;
		while (b ~ /.\/$/) sub(/\/$/, "", b)
		if (b ~ /^(\.|\.\.|\*|:|:\/|:\/docs|docs|docs\/\*|)$/) refus("git add " a)
	}
}
function verifie_commit(W, j, nw,    m, a, q, ch) {
	for (m = j + 1; m <= nw; m++) {
		a = W[m]
		if (a == "--") return
		if (a ~ /^--/) {
			if (a == "--all") refus("git commit " a)
			else if (a ~ /^--(message|file|author|date|template|reuse-message|reedit-message|fixup|squash|trailer|cleanup|pathspec-from-file)$/) m++
			continue
		}
		if (a !~ /^-./) continue
		for (q = 2; q <= length(a); q++) {
			ch = substr(a, q, 1)
			if (ch == "a") { refus("git commit " a); break }
			if (index("mFCct", ch)) { if (q == length(a)) m++; break }
			if (ch == "S" || ch == "u") break
		}
	}
}
BEGIN { RS = "^$" }
{
	# JSON aplati jusqu a la profondeur 2 : V["cle"], V["cle.souscle"] (valeurs brutes).
	s = $0
	gsub(/\\\\/, "\001", s); gsub(/\\"/, "\002", s)
	n = patsplit(s, t, /"[^"]*"|[][{},:]|[^][{},:" \t\r\n]+/)
	d = 0; attend_cle = 0
	for (i = 1; i <= n; i++) {
		x = t[i]
		if (x == "{") { d++; obj[d] = 1; cle[d] = ""; attend_cle = 1; continue }
		if (x == "[") { d++; obj[d] = 0; cle[d] = ""; attend_cle = 0; continue }
		if (x == "}" || x == "]") { d--; attend_cle = 0; continue }
		if (x == ",") { attend_cle = obj[d]; continue }
		if (x == ":") { attend_cle = 0; continue }
		if (attend_cle) { cle[d] = substr(x, 2, length(x) - 2); continue }
		if (d == 1) V[cle[1]] = x
		else if (d == 2 && obj[2]) V[cle[1] "." cle[2]] = x
	}
}
END {
	print "CWD\037" texte("cwd")
	CDS = ""
	decoupe(texte("tool_input.command"), texte("tool_name") == "PowerShell", 0)
}
') || exit 0

cwd=""; refus=""; push=""
while IFS=$'\037' read -r quoi a b r; do
	case "$quoi" in
		CWD) cwd=$a ;;
		REFUS) refus+="  - $a"$'\n' ;;
		PUSH) push+="$a"$'\037'"$b"$'\037'"$r"$'\n' ;;
	esac
done <<< "$analyse"

if [ -n "$refus" ]; then
	{
		echo "GIT REFUSÉ : ajout en bloc."
		printf '%s' "$refus"
		echo ""
		echo "Règle (Steal a Shop) : on ajoute des fichiers nommés. « git add -A / --all / . / docs/ » et « git commit -a »"
		echo "embarqueraient les vidéos de Clément et les fichiers non suivis."
		echo "À faire : git add <fichier1> <fichier2>… (chemins exacts), relire git diff --cached --stat, puis git commit sans -a."
	} >&2
	exit 2
fi

if [ -n "$push" ]; then
	depart=${cwd:-${CLAUDE_PROJECT_DIR:-.}}
	while IFS=$'\037' read -r cds cs risque; do
		if [ "$risque" = 1 ]; then
			{
				echo "PUSH REFUSÉ : dans cette même commande, un git rebase, merge ou pull précède le push sans que son échec"
				echo "l'arrête (pipe, « ; » ou saut de ligne)."
				echo "Incident du 11/12 : « git rebase … | tail » a échoué en conflit sans que la suite le voie, et le push a"
				echo "envoyé l'état à moitié rebasé sur main."
				echo "À faire : lancer d'abord le rebase, merge ou pull seul (ou enchaîné avec && sans pipe), vérifier git status"
				echo "(aucun rebase ni merge en cours), puis git push dans un appel séparé."
			} >&2
			exit 2
		fi
		gd=$(
			set -f
			cd "$depart" 2>/dev/null || cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null
			IFS=$'\034'
			for d in $cds $cs; do
				case "$d" in "~") d=$HOME ;; "~/"*) d=$HOME/${d#"~/"} ;; esac
				[ -n "$d" ] && cd "$d" 2>/dev/null
			done
			git rev-parse --absolute-git-dir 2>/dev/null
		)
		[ -n "$gd" ] || continue
		for m in rebase-merge rebase-apply MERGE_HEAD; do
			[ -e "$gd/$m" ] || continue
			case "$m" in MERGE_HEAD) quoi="un merge" ;; *) quoi="un rebase" ;; esac
			{
				echo "PUSH REFUSÉ : $quoi est en cours dans ce dépôt ($gd/$m)."
				echo "Incident du 11/12 : rebase raté puis push = fusion partielle sur main."
				echo "À faire : git status ; finir (git rebase --continue, ou git commit pour un merge) ou annuler"
				echo "(git rebase --abort, git merge --abort), vérifier git log, puis seulement pousser."
			} >&2
			exit 2
		done
	done <<< "${push%$'\n'}"
fi
exit 0
