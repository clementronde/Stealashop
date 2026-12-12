---
paths:
  - "tools/ironix/bancs/**"
---
# Bancs (règle chargée en touchant ces fichiers)

- Choisir, lancer, lire, arrêter, inscrire : skill `bancs` ; jamais `run-all-bancs.sh` à la main.
- Attentes en littéraux, jamais recalculées avec la formule testée. Une attente changée exprès : copie `.avant-<id>`, jamais affaiblie ni retirée.
- Un banc affiche son nombre de vérifications réelles ; « 0 vérification » n'est pas un succès.
- Interrupteur : une passe allumée et une passe coupée ; la coupée suit le modèle `tools/ironix/bancs/vitreferme-banc/coupe.sh` (copie de `src`, interrupteur à false, banc d'avant).
- Banc neuf : inscrit au lanceur, puis `bash tools/ironix/bancs/lanceur/bancs.sh planifier <id>` doit dire `[OK]`.
