---
paths:
  - "src/server/Services/GuardService.luau"
  - "src/server/Services/Guard/**"
---
# Vigiles et poursuites (règle chargée en touchant ces fichiers)

- GuardService est à 0 locale de marge : tout ajout passe par un champ `GuardService._X` ou un module de `Guard/`.
- Avant un correctif de poursuite : skill `debugging` (règle des trois tentatives, revue de complexité : 55 interrupteurs de poursuite au 22/12) ; chercher quel interrupteur retirer avant d'en ajouter un.
- Un banc qui scripte ragdoll, projection ou réseau prouve le mécanisme, pas le symptôme vu : le dire dans le commit ; le ressenti se demande à Cantin dans la conversation (ligne T- seulement pour un risque des catégories obligatoires, règle du 17/12 tard).
- Notes d'enquête : `docs/claude/notes/2026-12-10_poursuite-bugs.md`, `2026-12-06_vigile-*.md`, `2026-12-11_vigile-teleportation.md`.
