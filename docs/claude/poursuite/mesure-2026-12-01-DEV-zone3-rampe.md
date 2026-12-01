# Essai de la rampe sous le panneau, zone 3 (DEV, 01/12/2026, soir)

**Comment** : 3 vrais vols de Cantin en zone 3 sur le DEV (commit 4d96f6ab chargé et vérifié dans le Play ; `ChaseRampDev` allumé, `Chase.V3.Ramp` : Gain 15, montée 1 s, zone 3, LawSlack 1,5, SpeedSlack 5). Relevé passif `tools/ironix/lab/poursuite-mesure.luau`, Speed posée par le relevé le temps de chaque portage (0,75 ×, 0,5 ×, 1 ×), rendue après chaque vol (vérifié). Relevés : `mesure-2026-12-01-DEV-zone3-rampe.csv` (vol 2 complet à 10 Hz ; vols 1 et 3 allégés en attente et en croisière stable).

| Vol | Multiple | Départ du vigile | Rampe | Fin |
| --- | --- | --- | --- | --- |
| n1 | 0,75 × (marche 49,68) | vu à 28,5 studs, parti à 1,11 s | 2,21 s, écart estimé 26,0, 245 studs avant la safe, visé 3,75 | **capture à 2,79 s, 240 studs avant la safe** |
| n2 | 0,5 × (48,75) | vu à 47,8 studs, parti à 1,09 s | 2,88 s, écart 25,8, 244 studs, visé 7,5 | **capture à 6,01 s, 101 studs avant la safe** |
| n3 | 1 × (50,35) | vu à 28,0 studs, parti à 1,09 s | pas de rampe (au panneau) | **zone safe à 7,56 s**, écart estimé tenu à ~20,4 |
| n4 (vol refait) | 0,75 × (49,68) | vu à 65,0 studs, parti à 1,13 s | 3,72 s, écart estimé 26,2, 157 studs avant la safe, visé 3,75 | **zone safe à 7,00 s**, écart estimé 17,2 au bord |

**Lecture**
- **0,5 × : la rampe fait ce qui était prévu.** Le vigile monte à 56,24 studs/s = marche 48,75 + 7,5 (exact) une seconde après le déclenchement ; l'écart estimé baisse de 25,8 à 9,7 en 2,7 s (≈ 6 studs/s), puis capture 3,1 s après le début de la rampe, à 101 studs de la safe. Simulation pour un départ comparable (247 studs, écart 26,2) : 3,6 s et 73 studs avant la safe.
- **0,75 × : capture qui ne vient pas de la rampe.** À 2,50 s, 0,3 s après son déclenchement (rapprochement ajouté ≈ 1 stud/s), le porteur ralentit (vitesse reçue 40 puis 35 studs/s) et s'écarte de la safe (240,8 → 236,4 → 240,2 studs) : virage, obstacle ou demi-tour. La loi V3 attrape alors un voleur qui ne fuit plus. Refait (n4, ligne droite) : voir plus bas.
- **1 × : option A inchangée.** Pas de rampe. Le porteur n'a démarré que vers 1,3 s après la prise (vitesse reçue nulle jusque-là) : le vigile s'est approché à ~19 studs estimés, puis a tenu cet écart (même marche que le porteur) jusqu'à la safe.

- **0,75 × refait (n4) : jouable sur une bonne ligne, comme prévu.** Le vigile monte à 53,41 studs/s = marche 49,68 + 3,73 ; l'écart estimé baisse de 26,2 à 17,2 en ~3 s (≈ 3 studs/s), le porteur arrive en safe avec ~17 studs d'avance. Simulation (croisière tardive, 182 studs) : 14,5 studs restants.
