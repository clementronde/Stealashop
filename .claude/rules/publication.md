---
paths:
  - "src/shared/Config/Features.luau"
  - "src/shared/Config/LiveFeatures.luau"
---
# Interrupteurs et publication (règle chargée en touchant ces fichiers)

- Procédure (ajout, Réserve, publication) : skill `interrupteurs-publication`.
- Interrupteur neuf : un bloc `X` puis `XDev`, commenté (L-NNN), en fin de table ; `Features.luau` est en CRLF : outil Edit, jamais `sed -i`, `awk` ni `grep -v`. Agent d'un lot : son bloc seulement.
- Valeur à la fusion : `X = true` et `XDev = true` (Cantin, 17/12 tard) ; argent, achats, sauvegardes, première minute : `X = false`, `XDev = true` jusqu'au test joué (C2) ; pas prêt : `false` partout et une ligne dans la Réserve. La PROD ne change qu'à la publication (`xdev-sans-prod.sh` avant).
- Coupé = exactement comme avant ; éteint = inerte (ni minuteur, ni écriture de profil, ni achat ouvert).
- PROD : jamais sans l'oui explicite de Cantin, pour cette publication-là.
