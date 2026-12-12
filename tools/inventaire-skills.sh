#!/usr/bin/env bash
# Inventaire des skills, agents et plugins de Claude sur cette machine (Cantin, 13/12).
# À lancer en début de session, après le sommaire de la liaison : silencieux si rien n'a changé depuis le dernier
# lancement ; sinon liste les ajouts (+), modifications (~) et retraits (-), à intégrer avec le skill integration-skills.
#   bash tools/inventaire-skills.sh                    compare, affiche les changements, enregistre le nouvel inventaire
#   bash tools/inventaire-skills.sh --etat             affiche l'inventaire complet, n'enregistre rien
#   bash tools/inventaire-skills.sh --sans-enregistrer compare et affiche, n'enregistre rien
# Recense : skills personnels (~/.claude/skills/*/SKILL.md) et du projet (.claude/skills/*/SKILL.md), agents du projet
# (.claude/agents/*.md) et personnels (~/.claude/agents/*.md), plugins (~/.claude/plugins/installed_plugins.json, nom et
# version) et les skills et agents fournis par chaque plugin (dans son installPath).
# Inventaire précédent : propre à la machine, hors dépôt, dans ~/.claude/stealashop-inventaire-skills.tsv.
# Essais : INVENTAIRE_HOME (faux dossier personnel, contenant .claude) et INVENTAIRE_DEPOT (faux dépôt) remplacent les vrais.
set -eu
export LC_ALL=C

mode=normal
case "${1:-}" in
	"") ;;
	--etat) mode=etat ;;
	--sans-enregistrer) mode=sans ;;
	*) echo "usage : bash tools/inventaire-skills.sh [--etat | --sans-enregistrer]" >&2; exit 2 ;;
esac

# Chemin Windows (C:\x\y) vers chemin du shell (/c/x/y).
posix() {
	if command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"
	else printf '%s\n' "$1" | sed 's#\\#/#g; s#^\([A-Za-z]\):#/\L\1#'; fi
}

# Dossier personnel de Claude.
if [ -n "${INVENTAIRE_HOME:-}" ]; then
	perso="$INVENTAIRE_HOME/.claude"
elif [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
	perso="$(posix "$CLAUDE_CONFIG_DIR")"
elif [ -n "${USERPROFILE:-}" ] && [ -d "$(posix "$USERPROFILE")/.claude" ]; then
	perso="$(posix "$USERPROFILE")/.claude"
else
	perso="$HOME/.claude"
fi

# Racine du dépôt.
case "$0" in */*) ici="${0%/*}" ;; *) ici=. ;; esac
if [ -n "${INVENTAIRE_DEPOT:-}" ]; then
	depot="$INVENTAIRE_DEPOT"
elif depot="$(git -C "$ici" rev-parse --show-toplevel 2>/dev/null)"; then
	depot="$(posix "$depot")"
else
	depot="$(cd "$ici/.." && pwd)"
fi

etat="$perso/stealashop-inventaire-skills.tsv"

# 1. Liste des éléments : type, nom, fichier.
shopt -s nullglob
liste=""
ajoute() { liste+="$1"$'\t'"$2"$'\t'"$3"$'\n'; }
for f in "$perso"/skills/*/SKILL.md; do d="${f%/SKILL.md}"; ajoute skill-perso "${d##*/}" "$f"; done
for f in "$depot"/.claude/skills/*/SKILL.md; do d="${f%/SKILL.md}"; ajoute skill-projet "${d##*/}" "$f"; done
for f in "$perso"/agents/*.md; do b="${f##*/}"; ajoute agent-perso "${b%.md}" "$f"; done
for f in "$depot"/.claude/agents/*.md; do b="${f##*/}"; ajoute agent-projet "${b%.md}" "$f"; done

plugins=""   # lignes : nom, version, chemin
reg="$perso/plugins/installed_plugins.json"
if [ -f "$reg" ]; then
	# Une clé par ligne, même si le JSON est compact ; garde la première installation de chaque plugin.
	plugins="$(tr -d '\r' < "$reg" | sed 's/\([{[,]\)/\1\n/g' | awk '
		/"[^"]*@[^"]*"[ \t]*:[ \t]*\[/ { match($0, /"[^"]*@[^"]*"/); nom = substr($0, RSTART + 1, RLENGTH - 2); ver = ""; chem = ""; next }
		nom != "" && /"version"[ \t]*:[ \t]*"/ { v = $0; sub(/.*"version"[ \t]*:[ \t]*"/, "", v); sub(/".*/, "", v); ver = v }
		nom != "" && /"installPath"[ \t]*:[ \t]*"/ { c = $0; sub(/.*"installPath"[ \t]*:[ \t]*"/, "", c); sub(/"[^"]*$/, "", c); gsub(/\\\\/, "\\", c); chem = c }
		nom != "" && /}/ { if (chem != "" && !(nom in vu)) { vu[nom] = 1; print nom "\t" ver "\t" chem } ver = ""; chem = "" }
	')"
fi
lignes_plugins=""
tilde="~/.claude/"
if [ -n "$plugins" ]; then
	while IFS=$'\t' read -r nom ver chem; do
		case "$chem" in [A-Za-z]:*) chem="$(posix "$chem")" ;; esac
		lignes_plugins+="plugin"$'\t'"$nom"$'\t'"${chem/#"$perso"\//$tilde}"$'\t'"$ver"$'\t'"-"$'\t'"-"$'\n'
		court="${nom%%@*}"
		for f in "$chem"/skills/*/SKILL.md; do d="${f%/SKILL.md}"; ajoute skill-plugin "$court:${d##*/}" "$f"; done
		for f in "$chem"/agents/*.md; do b="${f##*/}"; ajoute agent-plugin "$court:${b%.md}" "$f"; done
	done <<< "$plugins"
fi

# 2. Empreinte, taille et disable-model-invocation, en un seul passage par outil (rapide sous Windows).
nouveau="$(
	{
		printf '%s' "$lignes_plugins"
		if [ -n "$liste" ]; then
			mapfile -t fichiers < <(printf '%s' "$liste" | cut -f3)
			{
				printf '%s' "$liste"
				echo "@@SHA"; sha1sum -- "${fichiers[@]}"
				echo "@@TAILLE"; stat -c '%s' -- "${fichiers[@]}"
				echo "@@MANUEL"; awk 'FNR == 1 { fm = ($0 ~ /^---/); next } fm && /^---/ { fm = 0; nextfile }
					fm && /^disable-model-invocation:[ \t]*true/ { print FILENAME }' "${fichiers[@]}"
			} | awk -F'\t' -v depot="$depot" -v perso="$perso" '
				$0 == "@@SHA" { s = 1; next } $0 == "@@TAILLE" { s = 2; i = 0; next } $0 == "@@MANUEL" { s = 3; next }
				s == 0 { n++; t[n] = $1; nm[n] = $2; f[n] = $3; next }
				s == 1 { sub(/^\\/, ""); sh[++j] = substr($0, 1, 40); next }
				s == 2 { tl[++i] = $0; next }
				s == 3 { man[$0] = 1; next }
				END {
					for (k = 1; k <= n; k++) {
						c = f[k]
						if (index(c, depot "/") == 1) c = substr(c, length(depot) + 2)
						else if (index(c, perso "/") == 1) c = "~/.claude/" substr(c, length(perso) + 2)
						print t[k] "\t" nm[k] "\t" c "\t" sh[k] "\t" tl[k] "\t" ((f[k] in man) ? "oui" : "non")
					}
				}'
		fi
	} | sort -t$'\t' -k1,1 -k2,2 -u
)"
nb="$(printf '%s\n' "$nouveau" | grep -c . || true)"

entete=$'# type\tnom\tchemin\tempreinte (sha1, ou version du plugin)\ttaille (octets)\tdisable-model-invocation'

if [ "$mode" = etat ]; then
	echo "Inventaire de cette machine : $nb éléments (manuel = disable-model-invocation: true)"
	printf '%s\n' "$nouveau" | awk -F'\t' '{ printf "  %-13s %-45s %-8s %s\n", $1, $2, ($1 == "plugin" ? "v" $4 : ($6 == "oui" ? "manuel" : "auto")), $3 }'
	exit 0
fi

enregistre() {
	[ "$mode" = sans ] && return 0
	mkdir -p "$perso"
	{ echo "$entete"; printf '%s\n' "$nouveau"; } > "$etat.tmp" && mv -f "$etat.tmp" "$etat"
}

if [ ! -f "$etat" ]; then
	enregistre
	echo "inventaire initial : $nb éléments"
	exit 0
fi

# 3. Comparaison par (type, nom) ; « modifié » = empreinte différente (contenu du fichier ou version du plugin).
changements="$(printf '%s\n' "$nouveau" | awk -F'\t' '
	FNR == NR { if ($0 !~ /^#/ && $0 != "") { k = $1 FS $2; old[k] = $0; oh[k] = $4 } next }
	$0 == "" { next }
	{ k = $1 FS $2; if (!(k in old)) print "+\t" $0; else { if (oh[k] != $4) print "~\t" $0; delete old[k] } }
	END { for (k in old) print "-\t" old[k] }
' "$etat" - | sort -t$'\t' -k1,1 -k2,2 -k3,3)"

if [ -z "$changements" ]; then
	enregistre
	exit 0
fi

n="$(printf '%s\n' "$changements" | grep -c .)"
echo "Skills, agents et plugins : $n changement(s) depuis le dernier inventaire de cette machine (à intégrer : skill integration-skills)"
printf '%s\n' "$changements" | awk -F'\t' '{
	quoi = ($1 == "+") ? "ajouté " : ($1 == "~") ? "modifié" : "retiré "
	if ($2 == "plugin") det = "version " $5
	else det = sprintf("%.1f Ko, %s", $6 / 1024, ($7 == "oui") ? "manuel" : "auto")
	printf "  %s %s  %-13s %s  (%s, %s)\n", $1, quoi, $2, $3, $4, det
}'
enregistre
exit 0
