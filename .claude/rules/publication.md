---
paths:
  - "src/shared/Config/Features.luau"
  - "src/shared/Config/LiveFeatures.luau"
---
# Interrupteurs et publication (règle chargée en touchant ces fichiers)

- Procédure (ajout, Réserve, publication) : skill `interrupteurs-publication`.
- Interrupteur neuf : un bloc `X` puis `XDev`, commenté (L-NNN), en fin de table ; `Features.luau` est en CRLF : outil Edit, jamais `sed -i`, `awk` ni `grep -v`. Agent d'un lot : son bloc seulement.
- Décision C2 : `X` reste éteint en PROD tant que son test humain n'est pas passé ; DEV = PROD (11/12) : `XDev = true` seulement le temps du test, puis validé ou rangé dans la Réserve (`xdev-sans-prod.sh` avant de publier).
- Coupé = exactement comme avant ; éteint = inerte (ni minuteur, ni écriture de profil, ni achat ouvert).
- PROD : jamais sans l'oui explicite de Cantin, pour cette publication-là.
