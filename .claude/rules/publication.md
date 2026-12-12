---
paths:
  - "src/shared/Config/Features.luau"
  - "src/shared/Config/LiveFeatures.luau"
  - "src/shared/Config/LaunchProfile.luau"
  - "tools/ironix/profil-lancement.pl"
  - "tools/ironix/profil-lancement.exceptions.tsv"
---
# Interrupteurs et publication (règle chargée en touchant ces fichiers)

- Procédure (ajout, LaunchProfile, Réserve, publication) : skill `interrupteurs-publication`.
- Interrupteur neuf : un bloc `X` puis `XDev`, commenté (L-NNN), en fin de table ; `Features.luau` est en CRLF : outil Edit, jamais `sed -i`, `awk` ni `grep -v`. Agent d'un lot : son bloc seulement.
- Décision C2 : `X` reste éteint en PROD tant que son test humain n'est pas passé ; DEV = PROD (11/12) : `XDev = true` seulement le temps du test, puis validé ou rangé dans la Réserve (`xdev-sans-prod.sh` avant de publier).
- Coupé = exactement comme avant ; éteint = inerte (ni minuteur, ni écriture de profil, ni achat ouvert).
- `LaunchProfile.luau` jamais à la main : `perl tools/ironix/profil-lancement.pl`, puis `--verifier` sans pipe derrière ; dans un lot, le chef le régénère à la fusion.
- PROD : jamais sans l'oui explicite de Cantin, pour cette publication-là.
