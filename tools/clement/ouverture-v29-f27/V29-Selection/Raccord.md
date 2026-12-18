# L-953 · Départ à la sélection et premier tic

Décision du 18 décembre. Cette livraison remplace V29-Chute. Une seule chute au moment du choix, avant la croissance du QTE. Garder les fondus de l’hôte et le travail séparé de PoseV29. Les deux fichiers à importer ensemble sont Rendu et PartitionArcade. Leurs consommateurs ont besoin des champs ci-dessous. Conserver Sons et les calculs du tirage et de casse.

## Raccord dans CinemaV29Scene et le ciblage

1. Au premier ciblage du rayon, résoudre le vrai modèle de zone avec BoxModel.Pick comme dans PickStart. Préparer le clone dans le monde local avant le chronomètre. Le dossier local doit vivre jusqu’à la prise en charge. Utiliser un seul ticket par joueur sur la cible courante. Anticiper aussi la première ouverture du tutoriel sans QTE dès que son rayon est identifié. Le chargement de la zone peut se faire une fois avec les entrées de l’Index déjà résolues, sans connaître le gagnant. Avec le cache de zone de l’hôte, passer une liste vide pour les ciblages suivants. Ne pas attendre le réseau dans RenderStepped.

```luau
local ticket = Rendu.prime(game:GetService("ContentProvider"), box, index, {
    parent = localFolder, position = base.Position,
})
```

Le ticket garde le modèle graphique ancré hors champ, sous le sol, sans collision ni script. Il est consommé si le modèle catalogue correspond, ou nettoyé après douze secondes. Appeler ticket.close() au changement de cible ou à l’annulation. Si le joueur reste plus de douze secondes sur la cible, renouveler avant la sélection. Repli immédiat sur le clone standard si le ticket manque. Conserver le préchargement du kit audio.

2. Avant de masquer le colis d’origine, mémoriser `local from = Rendu.capture(input.ShelfBox)` sur le vrai Model du rayon, pas le modèle catalogue. Conserver cette valeur avant sa disparition. Pour un colis déjà retiré ou hors zone, le repli part au-dessus du sol. Le colis visible est déplacé vers le pied donné par Base. Transmettre à PickStart puis à Rendu.pick les champs suivants.

```luau
local scene = Rendu.pick(view, {
    ShelfBox = box, Base = input.Base, PickFrom = from, Warm = ticket,
}, input.Reduced == true)
```

Garder l’appel protégé de l’hôte. Après session.step, utiliser `session.center() or crateAt` comme cible de dégagement des murs pendant Pick. Une fois la caisse sortie du rayon à 0,22 s, descente amortie de 0,32 s, contact à 0,54 s, amortissement terminé à 0,634 s. Le QTE et les bonus gardent leurs temps serveur.

3. Dans Options, au moment où le résultat reçoit PickScale, utiliser le même test que le champ handed. **Grounded est indispensable**, y compris après un QTE sans réussite. Le tuto a une taille de 1 lui aussi et doit garder sa chute.

```luau
local handed = qte and input.Crate ~= nil
result.Grounded = handed
if not handed then
    result.PickFrom = from
    result.Warm = ticket
end
```

Ne pas transmettre le ticket deux fois. Sans Pick, la chute directe reste à 0,32 s. Les silhouettes sont préparées hors champ dès le début du film et apparaissent aux mêmes instants. Le couvercle est entendu à 0,414 s, gain 0,44. Premier tic à 0,680 s, révélation à 2,64 s, durée minimale inchangée de 4 s après le QTE. Les 25 URI sont inchangées.

## Contrôle

Copie Studio locale de la carte. Hauteur de rayon de démonstration 2,4 studs, colis pirate réel, confirmations simulées, sans le contrôleur réseau ni le fondu de l’hôte. À la première lecture directe, le préchargement des contenus seul laissait sept poses de boutique vide à 20 i/s. Avec le clone préparé 550 ms avant la lecture, la caisse est visible au premier plan intérieur, les quatre silhouettes apparaissent. Première ouverture d’un Play relancé, cache disque non purgé. Aucun délai fixe à ajouter au jeu. Départ direct filmé en 4,002 s. Après quatre réussites, écart initial nul, erreur du pied sous 0,000002 stud une fois stabilisé, aucun saut de caméra, film de 4,007 s. Dix transitions à 0–4 réussites avec et sans mouvement réduit, annulation et 246 lectures de chronologie vérifiées. Sept voix mesurées et prise écoutée. Sur le mix isolé, marge du premier tic sur le couvercle de −4,87 à +14,51 dB pendant ses 60 premières ms.

DEV ouvert en Edit pendant le relevé, ancien Rendu et ancien Lid. Aucun changement de src/ ou de place. Contrôle L-953 INCOMPLET sans fiche. Reprendre le premier ciblage réel après connexion avec la caméra et le son du parcours commun. Les mesures locales ne valident pas la latence réseau ni le rendu du téléphone.
