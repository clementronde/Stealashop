#!/usr/bin/env bash
# Mutants du banc preuves1-eco (lot PREUVES-1, 17/12) : chaque critère P0 doit rougir quand le code qu'il prouve est cassé.
# Une copie temporaire de src par mutant (une seule substitution perl, vérifiée), le banc lancé dessus (passe coupee),
# verdict ROUGE attendu avec au moins un échec qui nomme le T- du mutant. Le dépôt n'est jamais modifié.
#   bash mutants.sh [racine du dépôt] > mutants.out
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
bad=0
# id | T- | fichier sous src | motif perl (s///) | ce que le mutant casse
MUTANTS=(
	"m071a|T-071|server/Services/HubService.luau|s/return baseBonus\(player\) \+ HubService\.GetFriendBonus\(player\)/return baseBonus(player)/|bonus d'amis pas ajouté au revenu"
	"m071b|T-071|shared/HubZone.luau|s/return math\.min\(math\.floor\(count\), Hub\.FriendBonus\.MaxFriends\) \* Hub\.FriendBonus\.PerFriend/return math.floor(count) * Hub.FriendBonus.PerFriend/|plafond de 4 amis oublié"
	"m092a|T-092|shared/Config/LiveEvents.luau|s/return if t >= summerFrom and t < summerTo then 7200 else 3600/return if t >= summerFrom and t < summerTo then 3600 else 7200/|heure d'été de Paris inversée"
	"m092b|T-092|server/Services/EventService.luau|s/if not launched\[slot\.Key\] and slot\.StartsAt <= t and t < slot\.EndsAt then/if not launched[slot.Key] and slot.StartsAt - 1 <= t and t < slot.EndsAt then/|lancé une seconde avant 16:00"
	"m092c|T-092|shared/Config/LiveEvents.luau|s/\{ Event = \"AdminAbuse\", Weekday = 6, Time = \"16:00\", Zone = \"Paris\", Duration = 30 \* 60 \}/{ Event = \"AdminAbuse\", Weekday = 6, Time = \"16:00\", Zone = \"Paris\", Duration = 60 * 60 }/|rendez-vous d'une heure au lieu de 30 min"
	"m214a|T-214|server/Services/MonetizationService.luau|s/table\.insert\(luckQueue, \{ multiplier = multiplier, remaining = minutes \* 60, by/table.insert(luckQueue, { multiplier = multiplier, remaining = minutes * 60 - 60, by/|chance du serveur de 29 min"
	"m214b|T-214|shared/Announce.luau|s/(\tlocal remotes = net\(\)\r?\n\tfor _, player in )Players:GetPlayers\(\)( do)/\${1}{ Players:GetPlayers()[1] }\${2}/|annonce envoyée au seul premier joueur"
	"m498a|T-498|shared/Config/Training.luau|s/TapBonus = 0,/TapBonus = 0.5,/|un clic au tapis rapporte +50 %"
	"m498b|T-498|client/Controllers/TrainingController.luau|s/if kind == \"Treadmill\" and tapUseless\(\) then/if false then/|client qui renvoie TrainTap à chaque clic"
	"m756a|T-756|server/Services/BubbleService.luau|s/if now - state\.lastPromptAt < Bubbles\.PaidPromptGap then/if false then/|2e fenêtre d'achat au 2e clic immédiat"
)
echo "mutants preuves1-eco, $(date '+%Y-%m-%d %H:%M'), src de $(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null)"
for m in "${MUTANTS[@]}"; do
	IFS='|' read -r id crit file expr what <<< "$m"
	rm -rf "$TMP/src"
	cp -r "$ROOT/src" "$TMP/src"
	perl -0pi -e "$expr" "$TMP/src/$file"
	if cmp -s "$ROOT/src/$file" "$TMP/src/$file"; then
		echo "$id $crit : SUBSTITUTION INTROUVABLE ($file) : mutant non appliqué"
		bad=$((bad + 1))
		continue
	fi
	out=$(PREUVES_SRC="$TMP/src" PASSES=coupee bash "$ME/run.sh" "$ROOT" 2>&1)
	code=$?
	named=$(printf '%s\n' "$out" | grep -c "ÉCHEC.*$crit\|ÉCHEC $crit")
	total=$(printf '%s\n' "$out" | tail -1)
	if [ "$code" -ne 0 ] && [ "$named" -gt 0 ]; then
		echo "$id $crit ($what) : ROUGE, $named échec(s) nommant $crit ; $total"
	else
		echo "$id $crit ($what) : RESTÉ VERT ou rouge sans $crit (code $code, $named) ; $total"
		bad=$((bad + 1))
	fi
	printf '%s\n' "$out" | grep "ÉCHEC" | head -6 | sed 's/^/    /'
done
echo "mutants restés verts ou non appliqués : $bad"
exit $((bad > 0))
