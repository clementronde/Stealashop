#!/bin/bash
# upg_chain.sh <def_raw> <atk_raw> <mon_raw> <sortie rep_upg_all.json> : préparation complète des améliorations
T=C:/Users/Charment/AppData/Local/Temp/idx
python -I -X utf8 f2r_prep.py upgrades $1 $T/u_def.json >/dev/null && python -I -X utf8 f2r_prep.py upgrades $2 $T/u_atk.json >/dev/null && python -I -X utf8 f2r_prep.py upgrades $3 $T/u_mon.json >/dev/null && \
python -I -X utf8 f2r_prep.py upgrades_pages $T/u_def.json $T/u_atk.json $T/u_mon.json $4 && \
python -I -X utf8 f2r_prep.py two_states $4 Tabs && python -I -X utf8 f2r_prep.py tabs_rim_v2 $4 && python -I -X utf8 f2r_fit_boxes.py $4 $4 >/dev/null
python -I -X utf8 - $4 <<'P'
import json,sys
p=sys.argv[1]; d=json.load(open(p,encoding='utf-8')); fix=json.load(open('data/upg_w_fix.json'))
def w(n):
    if n['id'] in fix: n['w']=fix[n['id']]
    for c in n.get('children',[]) or []: w(c)
w(d['tree']); json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
P
