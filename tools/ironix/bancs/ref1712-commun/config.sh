#!/usr/bin/env bash
# Lot REF-1712 (17/12 soir, décisions D4 et D5 de Cantin) : copie de src dans la configuration du DEV de référence.
#   bash config.sh <src> <copie> <dev|prod>
# Profil du DEV actuel (chaque « XDev = true » de Config/Features), avec la Réserve prévue pour la sortie :
#   UnboxCamera et UnboxCameraDev à false (repli de la clé Configs Feature_UnboxCamera = false de la PROD) ;
#   E2, anciennes ouvertures : RevealOnCrate, UnboxChestV5, UnboxCinemaV2 (et leurs …Dev) à false ;
#   D2, offres automatiques : StarterPackAuto, AutoOfferQueue (et leurs …Dev) à false.
# Vues :
#   dev   le fichier tel quel hors Réserve ; le banc joue le jeu DEV (Config/ProductIds.IsDev) : X or (XDev and IsDev) ;
#   prod  vue de la future PROD (comme preuves1-commun/passe.sh) : chaque X prend « X or XDev », puis chaque XDev la valeur
#         de son X ; le banc joue le jeu hors DEV et lit la même chose.
# Code 1 si un interrupteur de la Réserve manque, si une variante Dev n'est pas réécrite (prod) ou si la forme change.
# D1 (boutique v26) et D7 (sondages et titres) ne sont pas appliqués ici : hors du périmètre des preuves D4 et D5.
set -u
SRC="$1"; DST="$2"; VUE="$3"
RESERVE="UnboxCamera RevealOnCrate UnboxChestV5 UnboxCinemaV2 StarterPackAuto AutoOfferQueue"
rm -rf "$DST"; mkdir -p "$(dirname "$DST")"
cp -r "$SRC" "$DST" || exit 1
F="$DST/shared/Config/Features.luau"
[ -f "$F" ] || { echo "config.sh : $F absent"; exit 1; }
if [ "$VUE" = "prod" ]; then
	n=$(perl -0pi -e 'my %d; while (/^\s(\w+)Dev = (true|false),/mg) { $d{$1} = $2 } s/^(\s)(\w+) = (true|false),/(exists $d{$2} && $d{$2} eq "true") ? "$1$2 = true," : $&/mge; my %v; while (/^\s(\w+) = (true|false),/mg) { $v{$1} = $2 } my $n = 0; s/^(\s)(\w+)Dev = (true|false),/exists $v{$2} ? do { $n++; "$1$2Dev = $v{$2}," } : $&/mge; print STDERR "$n\n"' "$F" 2>&1 >/dev/null)
	[ "${n:-0}" -gt 50 ] || { echo "config.sh : variantes Dev réécrites : ${n:-0} (forme du fichier changée ?)"; exit 1; }
elif [ "$VUE" != "dev" ]; then
	echo "config.sh : vue inconnue $VUE"; exit 1
fi
for x in $RESERVE; do
	for y in "$x" "${x}Dev"; do
		grep -qE "^	$y = (true|false)," "$F" || { echo "config.sh : interrupteur de la Réserve introuvable : $y"; exit 1; }
		perl -pi -e "s/^(\\t)$y = (true|false),/\${1}$y = false,/" "$F"
	done
done
exit 0
