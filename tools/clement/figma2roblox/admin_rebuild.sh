#!/bin/bash
# Reconstruit l'admin complet (coque + 9 sections + rail à 10 onglets, deux états partout) depuis data/rep_admin_*.json
# À lancer depuis tools/clement/figma2roblox. Puis f2r_convert.py ... --drop-previews (voir PLAN-001.md).
set -e
P="python -I -X utf8 f2r_prep.py"
$P admin_give data/adm_give_844_raw.json data/rep_admin_give.json
$P admin_abuse data/adm_abuse_boosts_844_raw.json data/adm_abuse_events_844_raw.json data/rep_admin_abuse.json data/rep_admin_abuse2.json
cp data/rep_admin_give.json data/rep_admin_all.json
for s in "titles TitlesSection" "teleport TeleportSection" "polls PollsSection" "stats StatsSection" "stats BaseSection" "abuse AdminAbuseSection" "log LogSection" "mail MailSection"; do
  set -- $s; $P admin_merge data/rep_admin_all.json data/rep_admin_$1.json $2 data/rep_admin_all.json >/dev/null
done
$P strip_code_images data/rep_admin_all.json
$P admin_rail data/rep_admin_all.json
$P two_states data/rep_admin_all.json Tabs --rays --sel GiveTab
$P admin_choice_states data/rep_admin_all.json
$P admin_rail_colors data/rep_admin_all.json
$P admin_header_fit data/rep_admin_all.json
# 14/12 : boîtes de texte élargies (f2r_fit_boxes) sur une vue par section, puis contrôle
$P admin_fit_views data/rep_admin_all.json
