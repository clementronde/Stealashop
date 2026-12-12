---
name: check-prod
description: État de la PROD en lecture seule (interrupteurs, profil V1 candidate, bancs prodmode, v1cand et sortiecand, offres Robux de la PROD) et résumé en 10 lignes. Seulement par /check-prod.
disable-model-invocation: true
---

# État de la PROD (lecture seule)

Un constat, rien d'autre : **jamais** de publication, de Play, d'écriture sur Roblox (Open Cloud en `GET` seulement), de changement dans le dépôt (`Features`, `LaunchProfile`, bancs) ni de commit. Un écart se signale à Cantin ; le corriger est une autre tâche (skill `interrupteurs-publication`).

Depuis la racine du dépôt principal : `git fetch`, puis noter `git rev-parse --short HEAD` et son écart avec `origin/main`.

## 1. Interrupteurs

- `bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh` : fonctions allumées dans le DEV seulement (règle DEV = PROD) ; sortie 1 = liste non vide.
- `perl tools/ironix/profil-lancement.pl --verifier` : sortie 1 = `LaunchProfile` pas à jour. Toujours avec `--verifier` (sans, il réécrit le fichier), sans pipe derrière (il masquerait la sortie).

Sens de ces listes et suite à donner : skill `interrupteurs-publication`.

## 2. Bancs

`prodmode`, `v1cand` et `sortiecand`, lancés et lus selon le skill `bancs` (un seul `bancs.sh lancer` pour les trois, verdict par la ligne « Validation »). DESACTIVE ou SAUTÉ n'est pas un vert : le dire, avec sa raison.

## 3. Offres Robux de la PROD

- Il faut une instance Studio sur la place PROD (121215476173365, univers 10774998269) : `list_roblox_studios` du MCP Roblox Studio. Sinon, la demander à Cantin, ou écrire « non vérifié : place PROD pas ouverte » ; ne pas l'ouvrir soi-même.
- Les deux `GET` de `.claude/skills/interrupteurs-publication/references/prix-robux.md` (« Avant une publication »), par `open_cloud_invoke` (skill Roblox `rbx-open-cloud-usage`). Aucun `PATCH`, `POST` ni `DELETE`.
- Pour chaque offre de `src/shared/Config/Monetization.luau` (Ids de la PROD) : prix Roblox = prix du code ; en vente seulement si son interrupteur est allumé en PROD, hors vente sinon ; Id à 0 = pas encore créée.

## 4. Résumé (10 lignes au plus)

1. Commit vérifié, écart avec `origin/main`.
2. Fonctions du DEV seulement : nombre et noms.
3. `LaunchProfile` : à jour ou non.
4. `prodmode` : verdict, dossier du lancement.
5. `v1cand` : idem.
6. `sortiecand` : idem.
7. Gamepasses de la PROD : écarts de prix et de mise en vente, ou « aucun ».
8. Produits de la PROD : idem.
9. Non vérifié, et pourquoi.
10. À trancher par Cantin.
