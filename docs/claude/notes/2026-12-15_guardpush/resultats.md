| N° | Cas | Commande (outil) | user.name | Attendu (O et A / B) | O : hook Claude actuel | A : hook Claude corrigé seul | B : pre-push + petit hook Claude |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | push simple, src/ changé | `git push` (Bash) | Clement | R | R | R | R (pre-push) |
| 1 | push simple, src/ changé | `git push` (Bash) | Ironix | A | A | A | A |
| 2 | push simple, docs/ seulement | `git push` (Bash) | Clement | A | A | A | A |
| 2 | push simple, docs/ seulement | `git push` (Bash) | Ironix | A | A | A | A |
| 3 | git -C worktree (src/), principal propre | `git -C "<worktree>" push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 3 | git -C worktree (src/), principal propre | `git -C "<worktree>" push` (Bash) | Ironix | A | A | A | A |
| 4 | git -C worktree (docs/), principal avec src/ | `git -C "<worktree>" push` (Bash) | Clement | A | A | A | A |
| 4 | git -C worktree (docs/), principal avec src/ | `git -C "<worktree>" push` (Bash) | Ironix | A | A | A | A |
| 5 | cd worktree && git push (src/) | `cd "<worktree>" && git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 5 | cd worktree && git push (src/) | `cd "<worktree>" && git push` (Bash) | Ironix | A | A | A | A |
| 6 | session ouverte dans le worktree (src/) | `git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 6 | session ouverte dans le worktree (src/) | `git push` (Bash) | Ironix | A | A | A | A |
| 7 | PowerShell : Set-Location worktree ; git push | `Set-Location "<worktree>"; git push` (PowerShell) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 7 | PowerShell : Set-Location worktree ; git push | `Set-Location "<worktree>"; git push` (PowerShell) | Ironix | A | A | A | A |
| 8 | git push origin feature (src/, non extraite) | `git push origin feature` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 8 | git push origin feature (src/, non extraite) | `git push origin feature` (Bash) | Ironix | A | A | A | A |
| 9 | git push origin HEAD:main depuis le worktree | `git push origin HEAD:main` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 9 | git push origin HEAD:main depuis le worktree | `git push origin HEAD:main` (Bash) | Ironix | A | A | A | A |
| 10 | git push origin feature:main (src/) | `git push origin feature:main` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 10 | git push origin feature:main (src/) | `git push origin feature:main` (Bash) | Ironix | A | A | A | A |
| 11 | feature:main (docs/), main local avec src/ | `git push origin feature:main` (Bash) | Clement | A | **R ÉCART** | A | A |
| 11 | feature:main (docs/), main local avec src/ | `git push origin feature:main` (Bash) | Ironix | A | A | A | A |
| 12 | premier push -u nouvelle branche (docs/) | `git push -u origin nouvelle` (Bash) | Clement | A | A | A | A |
| 12 | premier push -u nouvelle branche (docs/) | `git push -u origin nouvelle` (Bash) | Ironix | A | A | A | A |
| 13 | premier push -u nouvelle branche (src/) | `git push -u origin nouvelle` (Bash) | Clement | R | R | R | R (pre-push) |
| 13 | premier push -u nouvelle branche (src/) | `git push -u origin nouvelle` (Bash) | Ironix | A | A | A | A |
| 14 | git push origin --all (feature avec src/) | `git push origin --all` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 14 | git push origin --all (feature avec src/) | `git push origin --all` (Bash) | Ironix | A | A | A | A |
| 15 | refspec à étoile refs/heads/* | `git push origin 'refs/heads/*:refs/heads/*'` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 15 | refspec à étoile refs/heads/* | `git push origin 'refs/heads/*:refs/heads/*'` (Bash) | Ironix | A | A | A | A |
| 16 | plusieurs refspecs : main feature | `git push origin main feature` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 16 | plusieurs refspecs : main feature | `git push origin main feature` (Bash) | Ironix | A | A | A | A |
| 17 | merge d'origin/main avec le src/ d'Ironix | `git push` (Bash) | Clement | A | A | A | A |
| 17 | merge d'origin/main avec le src/ d'Ironix | `git push` (Bash) | Ironix | A | A | A | A |
| 18 | src/ changé puis annulé par un commit | `git push` (Bash) | Clement | A | A | A | A |
| 18 | src/ changé puis annulé par un commit | `git push` (Bash) | Ironix | A | A | A | A |
| 19 | git push --no-verify (src/) | `git push --no-verify` (Bash) | Clement | R | R | R | R (Claude) |
| 19 | git push --no-verify (src/) | `git push --no-verify` (Bash) | Ironix | A | A | A | A |
| 20 | git -c core.hooksPath=... push (src/) | `git -c core.hooksPath=nulle-part push` (Bash) | Clement | R | **A ÉCART** | R | R (Claude) |
| 20 | git -c core.hooksPath=... push (src/) | `git -c core.hooksPath=nulle-part push` (Bash) | Ironix | A | A | A | A |
| 21 | hook Git non installé, push docs/ | `git push` (Bash) | Clement | A/R | A | A | R (Claude) |
| 21 | hook Git non installé, push docs/ | `git push` (Bash) | Ironix | A | A | A | A |
| 22 | dossier dans une variable (src/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 22 | dossier dans une variable (src/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Ironix | A | A | A | A |
| 23 | dossier dans une variable (docs/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Clement | A | A | **R ÉCART** | A |
| 23 | dossier dans une variable (docs/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Ironix | A | A | A | A |
| 24 | tag sur un commit qui change src/ | `git push origin v1` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 24 | tag sur un commit qui change src/ | `git push origin v1` (Bash) | Ironix | A | A | A | A |
| 25 | push vers une URL au lieu d'origin (src/) | `git push "<distant>" HEAD:main` (Bash) | Clement | R | R | R | R (pre-push) |
| 25 | push vers une URL au lieu d'origin (src/) | `git push "<distant>" HEAD:main` (Bash) | Ironix | A | A | A | A |
| 26 | suppression d'une branche distante | `git push origin --delete vieille` (Bash) | Clement | A | A | A | A |
| 26 | suppression d'une branche distante | `git push origin --delete vieille` (Bash) | Ironix | A | A | A | A |
| 27 | push à la main dans un terminal (src/) | `git push` (terminal) | Clement | R | **- ÉCART** | **- ÉCART** | R |
| 27 | push à la main dans un terminal (src/) | `git push` (terminal) | Ironix | A | - | - | A |
| 28 | push -f après réécriture (src/) | `git push -f` (Bash) | Clement | R | R | R | R (pre-push) |
| 28 | push -f après réécriture (src/) | `git push -f` (Bash) | Ironix | A | A | A | A |
| 29 | hooksPath relatif, worktree sans .githooks | `git push` (Bash) | Clement | R | **A ÉCART** | R | **A ÉCART** |
| 29 | hooksPath relatif, worktree sans .githooks | `git push` (Bash) | Ironix | A | A | A | A |
| 30 | hooksPath absolu, worktree sans .githooks | `git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 30 | hooksPath absolu, worktree sans .githooks | `git push` (Bash) | Ironix | A | A | A | A |
