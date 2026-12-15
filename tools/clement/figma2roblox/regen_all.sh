#!/bin/bash
# Régénère tous les scripts *_F2R depuis les JSON préparés (data/), puis les _pret (f2r_pret.py). À lancer dans ce dossier.
# Chaque ligne = la commande validée de l'écran ; la règle Studio (cadre de texte >= 13 px réels à 844 x 390) est dans f2r_convert.py.
set -e
PY="python -I -X utf8"
C="--images images_daily.json --image-dir data/images --calib calib.json --classes classes.json --anims anims.json --date 2026-12-14"
run() { echo "== $1"; $PY f2r_convert.py "${@:2}" 2>&1 | grep -E "^écrit|CONTRÔLES|RÈGLE STUDIO|CONTACTS|ÉCART 3 px|  contact :|RÉDUCTION|^  ERREUR"; }
run boutique    data/boutique_v9_390.json --screen UI_RobuxShop_v2_F2R --backup UI_F2R_Boutique $C --fit window --canvas-parent --out ../f2r_ui_boutique_v9.luau
run boutique_code data/boutique_v9_390.json --screen UI_RobuxShop_v2_F2R --backup UI_F2R_Boutique $C --fit window --canvas-parent --drop-previews --out ../f2r_ui_boutique_v9_code.luau
run rewards     data/rewards844_v26.json --screen UI_Rewards_F2R --backup UI_F2R_Daily $C --fit window --out ../f2r_ui015_rewards.luau
run admin       data/rep_admin_all_v9.json --screen UI_Admin_F2R --backup UI_F2R_Admin $C --drop-previews --fit window --win-w 0.65 --no-wrap2 --canvas-parent --textbox-scaled --out ../f2r_ui_admin.luau
run odds        data/rep_odds_844.json --screen UI_ChanceDetails_F2R $C --fit window --win-cy 0.465 --ls-fit --out ../f2r_ui_odds.luau
run odds667     data/rep_odds_667.json --screen UI_ChanceDetails_F2R --backup UI_F2R_ChanceDetails_667 $C --fit window --win-cy 0.465 --ls-fit --out ../f2r_ui_odds_667.luau
run ameliorations data/rep_upg_all.json --screen UI_Upgrades_F2R $C --fit window --out ../f2r_ui_ameliorations.luau
run unlocked    data/rep_unlocked_844.json --screen UI_NextPurchase_F2R $C --fit banner --banner-k 1.1 --banner-top 0.0103 --insets none --out ../f2r_ui_unlocked.luau
CE="--calib calib.json --anims anims.json --date 2026-12-14"
run events      data/events844_v2.json --screen UI_EventPills_F2R --images data/images_events.json --image-dir data/images_events --classes data/classes_events.json $CE --fit banner --banner-top 0.0105 --insets none --corner-k 0.5 --corner-y 0.89 --fit-lock Catalogue --out ../f2r_ui_events.luau
run alerte      data/rep_alertB.json --screen UI_TheftAlert_F2R $C --fit banner --banner-k 0.7 --banner-top 0.0103 --insets none --out ../f2r_ui_alerte.luau
run feedback    data/rep_feedback.json --screen UI_Feedback_F2R $C --fit window --win-w 0.65 --fit-node Window --out ../f2r_ui_feedback.luau
run index       data/idx_ready.json --screen UI_Index_F2R $C --fit window --canvas-parent --win-cy 0.465 --max-pc 1250 --out ../f2r_ui_index.luau
$PY f2r_garde_positions.py
$PY f2r_pret.py
