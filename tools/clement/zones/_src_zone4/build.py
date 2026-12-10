# Assemble les scripts zone4_*.luau a partir des fragments : python build.py
# head.lua (+ shop.lua, mesh.lua selon le script) + body_NN.lua. Ne pas editer les .luau generes.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
def rd(n):
    return open(os.path.join(HERE, n), encoding='utf-8').read()
SCRIPTS = [
    ('00', 'sol_et_rue', 'Zone 4 Prehistoire : sol, jonction avec la neige, marques, reperes', []),
    ('01', 'vitrines', 'Zone 4 Prehistoire : les deux magasins (contrat, facades, enseignes) MAMMOTH MART et REX & CO.', ['shop']),
    ('02', 'coque_salle_toit', 'Zone 4 Prehistoire : coque, salle garnie, toits, defenses et crane de mammouth', ['shop', 'mesh']),
    ('03', 'falaises_volcan', 'Zone 4 Prehistoire : volcan et falaises (maillages Blender)', ['mesh', 'mesh2']),
    ('04', 'grappes', 'Zone 4 Prehistoire : les 4 grappes (fougeres, squelette, mare et geyser, nid)', ['mesh', 'mesh2']),
    ('05', 'trajets_figurants', 'Zone 4 Prehistoire : trajets de passants et reperes de figurants', []),
    ('06', 'ambiance', 'Zone 4 Prehistoire : ambiance (particules natives, Lighting intact)', ['mesh']),
    ('07', 'repasse', 'Zone 4 Prehistoire : repasse complete (lecture seule)', []),
    ('12', 'chevauchements', 'Zone 4 Prehistoire : les 2 chevauchements laisses par la repasse 07 (cycas A, module de devant nord)', ['mesh']),
    ('15', 'decor_autour_mammouth', 'Zone 4 Prehistoire : salle et decor autour du Mammouth v11 pose (bouchons des pots, marges du decor, rien devant la vitre)', ['mesh']),
]
for sid, name, title, frags in SCRIPTS:
    head = rd('head.lua').replace('@@TITLE@@', title).replace('@@ID@@', sid).replace('@@NAME@@', name)
    txt = head + ''.join(rd(f + '.lua') for f in frags) + rd('body_%s.lua' % sid)
    txt = txt.replace('tricératops', 'triceratops')
    path = os.path.join(OUT, 'zone4_%s_%s.luau' % (sid, name))
    open(path, 'w', encoding='utf-8', newline='\n').write(txt)
    print(path, len(txt.splitlines()), 'lignes')
