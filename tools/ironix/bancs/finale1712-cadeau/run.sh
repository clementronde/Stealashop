#!/usr/bin/env bash
# Banc finale1712-cadeau (17/12, validation finale de la candidate 13955e75 ; Cantin : cadeau de fin du tuto v5 pour les
# anciens joueurs en plein ancien tuto, « attribué une seule fois, y compris après reconnexion ou migration ; aucun
# redémarrage forcé du tutoriel pour les joueurs l'ayant déjà terminé »).
# Jeu démarré tel qu'en PROD (monde et faux Roblox du banc prodmode, dossier des notes : faux.luau, monde.luau,
# attendus.luau, sources.pl, profils-filtre.pl ; vrais services, vrai ProfileStore sur une DataStore en mémoire),
# Config/Features de l'ARBRE TESTÉ tel quel (profils-filtre.pl « lot1 » sur ce fichier : chaque variante …Dev à false),
# sans coupe.sh. Profils d'anciens schémas (v1, v8), trois sessions chacun : détail dans tests.luau. Attentes en littéraux.
# Preuve du rouge : MUTATION=<nom> (mutants.sh) injecte un défaut dans le TutorialService du faux arbre seulement.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc finale1712-cadeau"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
P="$NOTES/prodmode-banc"
for f in faux.luau monde.luau attendus.luau sources.pl profils-filtre.pl; do
	[ -f "$P/$f" ] || { echo "$NAME : mise en place introuvable ($P/$f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
grep -qE "^\sTutorialV5 = (true|false)," "$SRC/shared/Config/Features.luau" 2>/dev/null \
	|| { echo "$NAME : arbre sans TutorialV5 : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
OUT="$T/run.luau"
(
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	echo "SCENARIO = \"profils\""
	echo "ALLUME = \"\""
	echo "LOT = \"lot1\""
	echo "MUTATION = \"\""
	echo "EXCLU = {}"
	tr -d '\r' < "$P/faux.luau"
	perl "$P/sources.pl" "$SRC" "" | perl "$P/profils-filtre.pl" "$SRC/shared/Config/Features.luau" lot1 2>/dev/null || exit 3
	cat "$P/monde.luau" "$P/attendus.luau" | tr -d '\r'
	tr -d '\r' < "$H/tests.luau"
) > "$OUT" || { echo "$NAME : assemblage raté : 0 vérification(s), 1 échec(s)"; exit 1; }

# 22/12 (L-977) : cadeau tôt coupé (TutorialGiftEarly) : ce banc garde la preuve du cadeau de la fin ; allumé : debut2212-banc.
sed -i 's/^\tTutorialGiftEarly = true,/\tTutorialGiftEarly = false,/; s/^\tTutorialGiftEarlyDev = true,/\tTutorialGiftEarlyDev = false,/' "$OUT"

# Mutants (preuve du rouge) : un motif exact, trouvé une seule fois dans le TutorialService du faux arbre.
if [ -n "${MUTATION:-}" ]; then
	MUTATION="$MUTATION" perl -0pi -e '
		my %m = (
			# les deux remparts du « une seule fois » retirés : garde EndGift et retrait de EndGiftPending
			"garde" => [ ["\tif gifted(data, GIFT_END) then\n\t\treturn false\n\tend\n\tlocal spec = Tutorial.V5.Gift\n", "\tlocal spec = Tutorial.V5.Gift -- MUTATION garde\n"],
			             ["\tmarks[GIFT_END_PENDING] = nil\n\tlist[uid] = {", "\tlist[uid] = { -- MUTATION garde"] ],
			# la garde EndGift seule retirée
			"gardeseule" => [ ["\tif gifted(data, GIFT_END) then\n\t\treturn false\n\tend\n\tlocal spec = Tutorial.V5.Gift\n", "\tlocal spec = Tutorial.V5.Gift -- MUTATION gardeseule\n"] ],
			# le cadeau attendu jamais retiré après le don
			"pending" => [ ["\tmarks[GIFT_END_PENDING] = nil\n\tlist[uid] = {", "\tlist[uid] = { -- MUTATION pending"] ],
			# un joueur au tuto fini reçoit le cadeau à chaque arrivée (sans cadeau attendu)
			"ficadeau" => [ ["\t\tif v5() and gifted(data, GIFT_END_PENDING) then\n", "\t\tif v5() then -- MUTATION ficadeau\n"] ],
			# un joueur au tuto fini est remis dans le tuto (Done remis à false à son arrivée)
			"firelance" => [ ["\tlocal step = if type(tutorial.Step) == \"number\" then math.floor(tutorial.Step) else 0\n\tif tutorial.Done then\n", "\tlocal step = if type(tutorial.Step) == \"number\" then math.floor(tutorial.Step) else 0\n\ttutorial.Done = false -- MUTATION firelance\n\tif tutorial.Done then\n"] ],
		);
		my $list = $m{$ENV{MUTATION}} or die "mutation inconnue $ENV{MUTATION}\n";
		my $key = "SOURCES[\"server/Services/TutorialService.luau\"] = [==========[\n";
		my $i = index($_, $key); die "TutorialService absent\n" if $i < 0;
		my $j = index($_, "\n]==========]\n", $i);
		my $body = substr($_, $i, $j - $i);
		for my $pair (@$list) {
			my ($from, $to) = @$pair;
			my $n = () = $body =~ /\Q$from\E/g;
			die "mutation $ENV{MUTATION} : motif trouvé $n fois\n" unless $n == 1;
			$body =~ s/\Q$from\E/$to/;
		}
		substr($_, $i, $j - $i) = $body;
	' "$OUT" || { echo "$NAME : mutation $MUTATION non appliquée : 0 vérification(s), 1 échec(s)"; exit 1; }
fi

"$LUAU" "$(cygpath -w "$OUT")" > "$T/out.txt" 2>&1
line=$(grep -E "^banc finale1712-cadeau : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$T/out.txt" | tail -1)
if [ -z "$line" ]; then
	tail -30 "$T/out.txt"
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then cat "$T/out.txt"; else grep -E "ÉCHEC|erreur serveur" "$T/out.txt" || true; fi
echo "$line${MUTATION:+ (mutation : $MUTATION)}"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
