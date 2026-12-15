#!/bin/bash
# odds_chain.sh <844|667> <raw.json> <sortie rep.json> : préparation complète des odds (voir PLAN-001)
s=$1; raw=$2; out=$3
python -I -X utf8 f2r_prep.py odds $raw $out >/dev/null && python -I -X utf8 f2r_prep.py two_states $out BoxTabs --rim && python -I -X utf8 f2r_prep.py odds_fit $out >/dev/null && python -I -X utf8 f2r_fit_boxes.py $out $out >/dev/null
