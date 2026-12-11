#!/usr/bin/env bash
# 11/12 (bug Cantin : « Target: You » restait en haut du panneau admin) : étiquette = cible envoyée = cible appliquée.
# Contrôles de texte sur AdminController (client) et AdminService (serveur) ; aucun luau. Usage : run.sh [racine du dépôt]
R="${1:-$(cd "$(dirname "$0")/../../../.." && pwd)}"
C="$R/src/client/Controllers/AdminController.luau"
S="$R/src/server/Services/AdminService.luau"
A="$R/src/shared/Config/Admin.luau"
n=0; t=0
chk() { t=$((t+1)); if grep -q -- "$2" "$3"; then echo "ok   $1"; else echo "FAIL $1"; n=$((n+1)); fi; }
chk "texte unique : soi = Target: You" 'return "Target: You"' "$C"
chk "texte unique : autre = DisplayName (@Name)" 'Target: {chosen.DisplayName} (@{chosen.Name})' "$C"
chk "TargetLabel écrit par refreshPlayers via targetText" 'current.targetLabel.Text = text' "$C"
chk "pastille d'en-tête TargetChipLabel écrite par la même fonction" 'current.chipLabel.Text = text' "$C"
chk "pastille d'en-tête lue dans bind" 'Find.path(gui, "TargetChipLabel")' "$C"
chk "bandeau (ContextBar) : même texte" 'shown.target.Text = targetText(chosen)' "$C"
chk "ouverture du panneau : refreshPlayers" '^	refreshPlayers(current)' "$C"
chk "changement de cible : chooseTarget -> refreshPlayers" '^	refreshPlayers(current)' "$C"
chk "joueur parti : retour à soi + message" 'left the server. Target is back to You' "$C"
chk "send : cible partie = pas d'envoi, pas de repli silencieux sur soi" 'Target left the server. Back to You' "$C"
chk "send : la cible envoyée est celle de l'étiquette (targetOrNil)" 'local who = if command and command.Target then targetOrNil() else nil' "$C"
chk "send : Fire(commandId, who, …)" 'AdminCommand:Fire(commandId, who, value, text, text2)' "$C"
chk "serveur : cible = joueur présent, sinon refus" 'That player is not on this server' "$S"
chk "serveur : cible appliquée = chosen" 'target = chosen' "$S"
# Toute commande à cible passe par send(...) du client (aucun Fire direct ailleurs) et par Call.target côté serveur.
t=$((t+1)); if [ "$(grep -c 'AdminCommand:Fire' "$C")" = "1" ]; then echo "ok   un seul point d'envoi"; else echo "FAIL un seul point d'envoi"; n=$((n+1)); fi
t=$((t+1)); if grep -n 'call\.admin' "$S" | grep -v 'journal\|Name' | grep -qi 'AddCash\|Grant\|Give\|Refresh'; then echo "FAIL un handler agit sur call.admin au lieu de call.target"; n=$((n+1)); else echo "ok   aucun handler d'action sur call.admin"; fi
if [ $n -eq 0 ]; then echo "admin-cible : $t vérifications, 0 échec"; else echo "admin-cible : $t vérifications, $n échec(s)"; exit 1; fi
