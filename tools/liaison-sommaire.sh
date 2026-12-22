#!/usr/bin/env bash
# Sommaire de la liaison (docs/Liaison-Code-Visuel.md) : une ligne par demande ouverte, sans le détail.
# À lancer en début de session au lieu de lire tout le fichier (2 Mo), puis lire seulement les lignes utiles :
# grep '^| L-0NN ' docs/Liaison-Code-Visuel.md
#   bash tools/liaison-sommaire.sh Ironix     ce qui attend Ironix, tests de Cantin compris (ou Clément)
#   bash tools/liaison-sommaire.sh            pour les deux
#   ... --tout                                avec les lignes sans action (Fait, Pour info, Codé, Répondu, Livré...)
# D'abord les tests à faire (lignes « - T-0NN | Qui, comment | Sujet : … »), puis les demandes, la plus récente en premier.
# Colonnes : ID, Pour, Statut (trois mots au plus), Quoi (coupé à 55 caractères). La fin dit combien de lignes sont cachées.
set -eu
export LC_ALL=C.UTF-8 # couper au caractère, pas à l'octet
who=""; tout=0
for a in "$@"; do if [ "$a" = "--tout" ]; then tout=1; else who="$a"; fi; done
cd "$(dirname "$0")/.."
tr -d '\r' < docs/Liaison-Code-Visuel.md | awk -F' [|] ' -v who="$who" -v tout="$tout" '
/^\| L-[0-9]+ / {
	id = substr($1, 3); pour = $2; quoi = $3; st = $NF; sub(/ \|$/, "", st)
	if (who != "" && index(pour, who) == 0) next
	statut = st; sub(/ *([;(:,]|[*][*]).*/, "", statut)
	nw = split(statut, w, " "); statut = w[1]; for (k = 2; k <= nw && k <= 3; k++) statut = statut " " w[k]
	urgent = (index($0, "URGENT") > 0) ? "URGENT " : ""
	if (!tout && urgent == "" && statut ~ /^(Fait|Pour info|Codé|codé|Répondu|répondu|Clos|clos|Abandonné|abandonné|Réglé|réglé)/) { caches++; next }
	gsub(/[*][*]/, "", quoi)
	if (length(quoi) > 55) quoi = substr(quoi, 1, 52) "..."
	lignes[++nl] = sprintf("%s | %s | %s%s | %s", id, pour, urgent, statut, quoi)
}
/^- T-[0-9]+ [|] / {
	qui = $2; sujet = $3; for (k = 4; k <= NF; k++) sujet = sujet " | " $k
	if (who != "" && index(qui, who) == 0 && !(who == "Ironix" && index(qui, "Cantin") > 0)) next
	if (length(sujet) > 100) sujet = substr(sujet, 1, 97) "..."
	tests[++nt] = sprintf("%s | %-17s | %s", substr($1, 3), qui, sujet)
}
END {
	if (nt > 0) {
		printf "Tests à faire (%d), section « Tests à faire » de la liaison ; un test passé est retiré tout de suite :\n", nt
		for (k = 1; k <= nt; k++) print tests[k]
		print ""
	}
	printf "Demandes ouvertes (%d) :\n", nl
	for (k = nl; k >= 1; k--) print lignes[k]
	if (caches > 0) printf "%d lignes sans action cachées (--tout pour les voir)\n", caches
}'
