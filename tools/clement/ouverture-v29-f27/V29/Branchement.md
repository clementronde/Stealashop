# L-953 · Branchement du film V29

**Pour Ironix, lot D.** Importer [Rendu.luau](Rendu.luau) et [PartitionArcade.luau](PartitionArcade.luau) tels quels. Le film ne lance rien au chargement. La démo appelle le même module. Garder hors du jeu [Demo](Demo.luau), [Donnees](Donnees.luau), [Tests](Tests.luau) et le script de tournage Ouverture-V29.luau. Référence historique 7d24343a. La réponse de Cantin du 17 au soir et le [plan](../../../../docs/claude/notes/2026-12-17_L-953-plan.md) remplacent les suggestions de la première transmission.

SHA-256 de Rendu.luau (UTF-8, LF) `629d347011e92dc06233d595a0b3a6dd2df8bd725bc7ae57446403692c633d45`

## Contrat de lecture

À réception du résultat, l’adaptateur prépare les ressources et le masque du propriétaire, puis fournit une vue privée. Conserver un seul propriétaire par caméra. Les observateurs reçoivent le chantier par le circuit F27 d’Ironix. Aucun changement de fonctionnalité sur le DEV de référence. Laisser UnboxV29, UnboxV29Dev, StoreSmash et StoreSmashDev éteints. Le retour reste la v22b.

```luau
-- L’hôte charge Rendu, PartitionArcade (Arcade) et Sons.
view.arcade = Arcade
view.sounds = Sons
local session = Rendu.play(view, result, false)
-- À chaque image, elapsed est en secondes depuis le départ du film.
local fini = session.step(elapsed)
-- Au dernier pas ou à toute interruption, déconnecter le pilote et appeler
session.close()
```

L’hôte protège la préparation, le démarrage, les pas et la sortie. Si une ressource manque avant lecture, employer le chemin de repli prévu avec le même résultat. Une erreur de vue rend la caméra et propage l’erreur. Ne jamais relancer le tirage. `step` exige un temps fini, positif ou nul, monotone. Le même instant ne rejoue aucun accent. `close` est idempotent. Aucun signal, horloge ou boucle interne. `session.duration` et `session.reveal` sont en secondes. `Rendu.timeline(result).sample(t)` donne notamment mass, progress, stage, phase et k sans instancier la scène.

### result

- ItemId et Weight réels, Mutation au format attendu par mutationLabel. Odds est la cote finale du serveur, à défaut Plan.Odds. Plan contient les Steps, Hits et Luck de l’ouverture. Le callback optionnel view.onPlan reçoit une copie au premier pas. Les taps et la chance restent pilotés par le jeu, la V29 filmée ne crée aucune entrée ni aucun bonus.
- Zone et Index de la zone, déjà trié par cote croissante puis identifiant. Chaque entrée contient Id, DisplayName, Rarity, Odds sans mutation, Model et éventuellement Zone. Le gagnant doit être présent une seule fois. Préparer son modèle avec l’effet de mutation si nécessaire. Les entrées d’une autre Zone explicite sont filtrées. Le rendu ne remplace jamais un résultat introuvable.
- Base est le CFrame au pied du colis, horizontal, LookVector vers l’allée comme CinemaV22Scene. Store permet à l’hôte de préparer ses masques. ShelfBox est le modèle du vrai colis capturé avant retrait, avec Body et Lid. Tous les modèles doivent être clonables, avec pivots prêts, dans les ressources locales.
- ScaleAt(kg) renvoie un multiplicateur strictement positif par rapport au modèle natif. Injecter la fonction de portage du jeu avec mutation et échelle serveur, y compris pour la masse visuelle initiale 0. À Weight elle doit retrouver exactement la taille portée. Le calcul du tournage reste dans Donnees.

### view

- parent est le dossier local dans Workspace. gui est le PlayerGui. camera est la caméra propriétaire. atmosphere est facultative. colors reçoit RevealVfx.WeightColors. Fournir formatWeight(kg), formatOdds(n) et mutationLabel(mutation). Appliquer l’échelle de cote de zone dans le formateur. L’interpolation de cote de la V29 est visuelle et se termine sur la valeur serveur.
- arcade reçoit les trois feuilles de repères. sounds associe chaque nom à un ID ou URI Roblox. Pour utiliser le mixeur du jeu, fournir plutôt onCue(nom, gain, secondePrévue, secondeCourante). Ce callback remplace la lecture locale, tient compte du volume joueur et libère ses voix en sortie. Un son sans ID ni callback reste silencieux. [Inventaire des 25 WAV](Manifest-Arcade.csv).
- Masquer les personnages, enseignes gênantes, musique et HUD depuis le contrôleur. Fournir cuts sous forme de paires {part, distance} seulement pour des pièces exclusivement gérées par le film. Pour les morceaux partagés avec F27, laisser cuts vide et composer les masques chez le propriétaire avec onDistance(distance). onPose(sample) et clear() sont facultatifs. Ne pas fournir observe au jeu, ce callback remplace le dessin dans le test CLI.
- Le troisième argument true réduit secousses, flash et impulsions. Les trois prises de référence emploient false.

### Identifiants du kit arcade

[Sons.luau](Sons.luau) contient les 25 URI du groupe RoundStone Studio (207192094), dans l’ordre du manifeste. L’import du 17 décembre ne change ni les gains ni les horodatages. Si le mixeur implémente `view.onCue`, lui faire résoudre `Sons[nom]` puisque ce chemin remplace la lecture locale. Pour la démo, passer la même table en deuxième argument. L’attribution des ID ne prouve ni le chargement dans le jeu ni la fidélité du mix.

## Référence et limites

Dans un dossier isolé de quatre ModuleScripts frères, le lanceur Studio client s’appelle avec `require(dossier.Demo).play(numero, ids)`. Il précharge les ressources puis fait avancer la même session, avec arrêt manuel par `prise.close()`. Les données sont celles du catalogue disponible. Vérifier tout avertissement de divergence avant comparaison.

| Prise | Révélation | Fin | Repères sonores |
| --- | ---: | ---: | ---: |
| 1 · Tonneau 1,6 kg | 1,49 s | 2,85 s | 7 |
| 2 · Kraken 500 kg | 2,64 s | 8,60 s | 18 |
| 3 · Kraken 10 000 kg | 2,64 s | 14,40 s | 24 |

Les paliers du grand parcours arrivent à 3,66 / 4,96 / 7,12 / 8,85 / 10,47 / 12,65 s. À 7,12 s, Final500 conclut le deuxième cas et Hit500 relance le troisième. Pour un Index réduit, seuls les crans visibles sont sonorisés. Le premier objet conserve la révélation courte à 0,38 s du script initial. Un cinquième cran commun reprend Roll3. Les poids intermédiaires utilisent les étapes du film d’origine, les sons s’arrêtent au dernier palier joué. Ces cas supplémentaires ne valent pas approbation artistique.

**Vérifications.** Luau CLI, 246 lectures de chronologie, dont six cadences sur les trois prises, erreurs et annulation. Comparaison exacte des 49 repères aux trois JSON. En Edit DEV v2697, exercice sans parent dans la place, caméra séparée, modèles Z2 et dimensions de portage injectées. 52,80 et 704,00 studs à ×12 et ×160. Vue tournée de 90° et nettoyage après erreur vérifiés. Les multiplicateurs intermédiaires de cette vérification étaient simulés. Aucune pose, aucune sauvegarde de place. Contrôle commun c9a12de0 L-953 INCOMPLET, aucune fiche. Ce relevé ne prouve ni fidélité en mouvement, ni écoute en jeu, ni raccord au serveur. Réutiliser le parcours de Cantin pour le contrôle visuel après branchement.
