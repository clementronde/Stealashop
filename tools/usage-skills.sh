#!/usr/bin/env bash
# Résumé de l'usage des skills, agents et règles sur cette machine (Cantin, 13/12), d'après le journal écrit par le
# hook .claude/hooks/mesure-usage.sh : ~/.claude/stealashop-usage-AAAA-MM.jsonl (hors dépôt).
#   bash tools/usage-skills.sh            mois en cours
#   bash tools/usage-skills.sh 2026-12    mois donné
# Affiche les comptes par skill, par agent et par règle, puis les skills installés jamais utilisés dans le mois
# (inventaire : bash tools/inventaire-skills.sh --etat). Un skill lancé à la main par « /nom » ne passe pas par
# l'outil Skill : il n'est pas compté.
set -eu

mois="${1:-$(date +%Y-%m)}"
case "$mois" in
	[0-9][0-9][0-9][0-9]-[0-9][0-9]) ;;
	*) echo "usage : bash tools/usage-skills.sh [AAAA-MM]" >&2; exit 2 ;;
esac
journal="$HOME/.claude/stealashop-usage-$mois.jsonl"
if [ ! -s "$journal" ]; then
	echo "Aucun usage noté pour $mois ($journal absent ou vide)."
	exit 0
fi
case "$0" in */*) ici="${0%/*}" ;; *) ici=. ;; esac

# Skills installés (type skill-…), pour la liste des jamais utilisés.
installes="$(bash "$ici/inventaire-skills.sh" --etat 2>/dev/null | awk '$1 ~ /^skill-/ { print $1 "\t" $2 }')" || installes=""

printf '%s\n' "$installes" | awk -F'\t' -v mois="$mois" -v journal="$journal" '
	function champ(l, k,    m) { return match(l, "\"" k "\":\"([^\"\\\\]|\\\\.)*\"", m) ? substr(m[0], length(k) + 5, length(m[0]) - length(k) - 5) : "" }
	function liste(titre, tab,    k, n, cles, i) {
		n = 0; for (k in tab) cles[++n] = sprintf("%6d  %s", tab[k], k)
		printf "\n%s :\n", titre
		if (n == 0) { print "  (aucun)"; return }
		asort(cles, cles, "@val_str_desc")
		for (i = 1; i <= n; i++) print cles[i]
	}
	ARGIND == 1 { if ($2 != "") inst[$2] = $1; next }
	{
		total++
		ev = champ($0, "evenement"); nom = champ($0, "nom"); qui = champ($0, "utilisateur")
		if (ev == "Skill") { skills[nom]++; utilise[nom] = 1 }
		else if (ev == "SubagentStart") lances[nom]++
		else if (ev == "Agent") appels[nom]++
		else if (ev == "InstructionsLoaded") regles[nom]++
		if (qui == "") qui = "(inconnu)"
		par_qui[qui]++
	}
	END {
		printf "Usage de %s : %d événements (%s)\n", mois, total, journal
		s = ""; for (q in par_qui) s = s sprintf("%s%s %d", (s == "" ? "" : ", "), q, par_qui[q]); print "Par utilisateur git : " s
		liste("Skills (appels de l outil Skill)", skills)
		liste("Agents lancés (SubagentStart)", lances)
		liste("Appels de l outil Agent (type demandé)", appels)
		liste("Règles chargées (InstructionsLoaded, nom du fichier et portée)", regles)
		n = 0; nk = 0
		for (k in inst) ks[++nk] = k
		asort(ks)
		for (x = 1; x <= nk; x++) {
			k = ks[x]; c = k; sub(/^[^:]*:/, "", c)
			if ((k in utilise) || (inst[k] == "skill-plugin" && (c in utilise))) continue
			src = (inst[k] == "skill-plugin") ? "plugin " substr(k, 1, index(k, ":") - 1) : (inst[k] == "skill-projet" ? "projet" : "perso")
			jamais[src] = jamais[src] (jamais[src] == "" ? "" : ", ") (inst[k] == "skill-plugin" ? c : k); nb[src]++; n++
		}
		printf "\nSkills installés jamais utilisés en %s : %d\n", mois, n
		m = 0; for (src in jamais) ordre[++m] = src
		asort(ordre)
		for (i = 1; i <= m; i++) printf "  %s (%d) : %s\n", ordre[i], nb[ordre[i]], jamais[ordre[i]]
	}
' - "$journal"
