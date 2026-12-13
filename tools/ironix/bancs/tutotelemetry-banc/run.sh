#!/usr/bin/env bash
# Banc tutotelemetry (14/12 ; Features.TutorialTelemetry / TutorialTelemetryDev, Services/TutorialTelemetry) : vrai module sur un
# faux LogEvent / faux joueur / fausse horloge (tests.luau, attentes en littéraux), allumé puis coupé :
#   allumé  champs et valeurs de TutoAction / TutoDelay, tranches, route, joueur hors tuto, fin récente, entrées invalides,
#           variante de vitre jamais envoyée, SecondHit (Fast, Slow, OtherGlass, Unknown), SecondSteal (In5min, Late), délais
#           depuis la prise de contrôle, limites (par action, par joueur, serveur), erreur de LogEvent sans effet chez l'appelant ;
#   coupé   interrupteur coupé : aucun envoi, et rallumé à chaud sans republier ; PROD (IsDev faux) : seul TutorialTelemetry compte.
# Entrée du lanceur à ajouter par le chef :  "tutotelemetry:$REPO/tools/ironix/bancs/tutotelemetry-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc tutotelemetry (mesures du tuto : TutoAction, TutoDelay)"
if [ ! -f "$SRC/server/Services/TutorialTelemetry.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de TutorialTelemetry dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	printf 'MODULE = [==========[\n'
	tr -d '\r' < "$SRC/server/Services/TutorialTelemetry.luau"
	printf '\n]==========]\n'
	printf 'EVENTS_SRC = [==========[\n'
	tr -d '\r' < "$SRC/shared/Config/Telemetry.luau"
	printf '\n]==========]\n'
	tr -d '\r' < "$ME/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -20; fi
line=$(printf '%s\n' "$out" | grep -E "^scénario tutotelemetry : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "$LABEL : 0 vérification(s), 1 échec(s)"; exit 1; fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$LABEL : $c vérification(s), $f échec(s)"
exit $((f > 0))
