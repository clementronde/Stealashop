#!/usr/bin/env bash
# Rejoue les défauts des outils de vérification corrigés le 13/12, sur des bancs factices et un dépôt jetable (rien du
# vrai dépôt, des vrais jetons ni de .lancements-bancs n'est touché). Chaque cas affiche « OK » ou « ÉCART ».
#   bash rejouer.sh              outils de ce dossier (lanceur/ et notes/typecheck*.sh)
#   OUTILS=<dossier> TC=<dossier> bash rejouer.sh
#                                mêmes cas avec d'autres outils (ex. ceux d'avant le 13/12, extraits par git show) : les
#                                ÉCART montrent ce que l'ancien outil validait à tort
# Code de sortie : nombre d'écarts (0 = tous les cas donnent le verdict attendu).
set -u
T="$(cd "$(dirname "$0")" && pwd)"
O="${OUTILS:-$(cd "$T/.." && pwd)}"
TC="${TC:-$(cd "$T/../../notes" && pwd)}"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
export BANCS_LANCEUR="$T/lanceur-factice.sh" BANCS_LANCEMENTS="$W/lancements" R1_JETONS_DIR="$W/jetons" R1_JETONS=4
ecarts=0
cas() { # <nom> <attendu> <obtenu>
	if [ "$2" = "$3" ]; then printf 'OK     %-46s %s\n' "$1" "$3"; else printf 'ÉCART  %-46s attendu %s, obtenu %s\n' "$1" "$2" "$3"; ecarts=$((ecarts + 1)); fi
}
verdict() { sed -n 's/^verdict: //p' "$1/recus/$2.recu" 2>/dev/null | head -1; } # <lancement> <clé>
dernier() { ls -1d "$BANCS_LANCEMENTS"/*/ 2>/dev/null | sort | tail -1 | sed 's#/$##'; }
git_() { git -c user.name=rejouer -c user.email=rejouer@local -c core.autocrlf=false "$@"; }

# Dépôt jetable : origine nue + copie de travail (origin/main pour la garde de suite.sh).
mkdir -p "$W/origine.git" "$W/depot/src"
git_ init -q --bare "$W/origine.git"
git_ -C "$W/depot" init -q -b main
echo "return 1" > "$W/depot/src/x.luau"
git_ -C "$W/depot" add src && git_ -C "$W/depot" commit -qm init
git_ -C "$W/depot" remote add origin "$W/origine.git" && git_ -C "$W/depot" push -q origin main
D="$W/depot"

echo "== 1. Verdicts des reçus (bancs factices, délai 4 s)"
F104_DELAI=4 bash "$O/bancs.sh" lancer --repo "$D" ok echec vide saute dort require crashsaute jeucrash infra arret oksansnombre changesrc > "$W/l1.txt" 2>&1
rc=$?
L="$(dernier)"
cas "ok : 3 vérifications" SUCCES "$(verdict "$L" ok)"
cas "echec : 1 assertion fausse" ECHEC_JEU "$(verdict "$L" echec)"
cas "vide : 0 vérification sans raison" INCOMPLET "$(verdict "$L" vide)"
cas "saute : SAUTÉ avec sa raison" DESACTIVE "$(verdict "$L" saute)"
cas "dort : dépasse le délai (code 124)" DELAI "$(verdict "$L" dort)"
cas "require : module du banc absent" ERREUR_BANC "$(verdict "$L" require)"
cas "crashsaute : plante puis SAUTÉ, code 0 (a31)" ERREUR_BANC "$(verdict "$L" crashsaute)"
cas "jeucrash : erreur Luau dans src" ECHEC_JEU "$(verdict "$L" jeucrash)"
cas "infra : commande introuvable (127)" ERREUR_INFRA "$(verdict "$L" infra)"
cas "arret : arrêté avant la fin" INCOMPLET "$(verdict "$L" arret)"
cas "oksansnombre : « X OK » compté pour 1" SUCCES "$(verdict "$L" oksansnombre)"
cas "changesrc : src changé pendant (meta)" oui "$(grep -q '^src_change_pendant:' "$L/meta.txt" && echo oui || echo non)"
cas "reçu : arbre src noté" oui "$(grep -q '^arbre_src: [0-9a-f]\{40\}$' "$L/recus/ok.recu" && echo oui || echo non)"
cas "lancement mixte : code de sortie non nul" non-nul "$([ "$rc" != 0 ] && echo non-nul || echo 0)"

echo "== 2. Lancement propre puis src modifié hors commit"
git_ -C "$D" checkout -q -- src
bash "$O/bancs.sh" lancer --repo "$D" ok > "$W/l2.txt" 2>&1
cas "ok seul, src propre : code 0" 0 "$?"
cas "résumé : code testé = commit" oui "$(grep -q '^Validation : OUI .* = commit' "$W/l2.txt" && echo oui || echo non)"
echo "-- modifié" >> "$D/src/x.luau"
bash "$O/bancs.sh" lancer --repo "$D" ok > "$W/l3.txt" 2>&1
L="$(dernier)"
cas "src modifié : arbre réel différent du commit" oui "$([ "$(sed -n 's/^arbre_src: //p' "$L/meta.txt")" != "$(sed -n 's/^arbre_commit: //p' "$L/meta.txt")" ] && echo oui || echo non)"
cas "résumé : « N'EST PAS le commit »" oui "$(grep -q "N'EST PAS le commit" "$W/l3.txt" && echo oui || echo non)"
cas "saute seul (rien vérifié) : code non nul" non-nul "$(bash "$O/bancs.sh" lancer --repo "$D" saute > /dev/null 2>&1 && echo 0 || echo non-nul)"
git_ -C "$D" checkout -q -- src

echo "== 3. Historique : rouge (délai) puis vert sur le même code"
F104_DELAI=2 bash "$O/bancs.sh" lancer --repo "$D" dort > /dev/null 2>&1
DORT_S=1 F104_DELAI=20 bash "$O/bancs.sh" lancer --repo "$D" dort > /dev/null 2>&1
bash "$O/bancs.sh" historique dort > "$W/h.txt" 2>&1
cas "historique dort : INSTABLE" oui "$(grep -q '^INSTABLE sur 1 code' "$W/h.txt" && echo oui || echo non)"

echo "== 4. Typecheck avec un luau-lsp qui plante ou est coupé"
for s in typecheck2 typecheck; do
	for code in 139 124; do
		FAUX_LSP_CODE=$code LUAU_LSP="$T/faux-luau-lsp.sh" TC_NOCACHE=1 TYPECHECK_DIR="$W/tc" bash "$TC/$s.sh" "$D" "$D" > "$W/tc.txt" 2>&1
		cas "$s.sh, analyse en code $code : arrêt (3)" 3 "$?"
	done
done

echo "== 5. suite.sh : garde de départ, puis arreter"
echo "-- pas poussé" >> "$D/src/x.luau"; git_ -C "$D" commit -qam "pas poussé"
SUITE_IDS=ok bash "$O/suite.sh" lancer --repo "$D" > "$W/s1.txt" 2>&1
cas "src pas poussé : suite refusée (2)" 2 "$?"
git_ -C "$D" push -q origin main
cp /usr/bin/sleep.exe "$W/luau-rejouer.exe" && ( "$W/luau-rejouer.exe" 30 & echo $! > "$W/orphelin.pid" )
SUITE_IMAGE_LUAU=luau-rejouer.exe SUITE_IDS=ok bash "$O/suite.sh" lancer --repo "$D" > "$W/s2.txt" 2>&1
cas "luau.exe hors jetons : suite refusée (2)" 2 "$?"
kill "$(cat "$W/orphelin.pid")" 2>/dev/null
SUITE_IMAGE_LUAU=luau-rejouer.exe SUITE_IDS=long bash "$O/suite.sh" lancer --repo "$D" > "$W/s3.txt" 2>&1 &
sp=$!
disown "$sp"
for _ in $(seq 1 60); do L="$(dernier)"; [ -n "$L" ] && grep -q '^selection: long$' "$L/meta.txt" 2>/dev/null && [ -d "$R1_JETONS_DIR/1" ] && break; sleep 1; done
bash "$O/suite.sh" arreter "$L" > "$W/s4.txt" 2>&1
sleep 2
cas "garde passée (src poussé, pas d'orphelin)" oui "$(grep -q '^phase 1 :' "$W/s3.txt" && echo oui || echo non)"
cas "arreter : suite.sh arrêté" non "$(kill -0 "$sp" 2>/dev/null && echo oui || echo non)"
cas "arreter : fin écrite, lancement non validé" 1 "$(grep -q '^arrêté par' "$L/fin.txt" 2>/dev/null; perl "$O/resume.pl" "$L" > /dev/null 2>&1; echo $?)"
cas "arreter : jetons rendus" 0 "$(ls "$R1_JETONS_DIR" 2>/dev/null | wc -l | tr -d ' ')"
cas "arreter : plus de banc long en cours" 0 "$(ps -ef | grep -c '[b]ancs/long.sh')"

echo "== $ecarts écart(s)"
exit "$ecarts"
