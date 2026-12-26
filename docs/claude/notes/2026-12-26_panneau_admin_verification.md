**Panneau admin v16 : ce qui est à corriger dans le code** (Clément, 26/12 : « il y a des trucs dans le panel qui ne marchent pas, notamment la nuit »)

Relu dans le code du 26/12, rien n'a été joué. Classé par importance.

**Prouvé dans le code**

1. **Night et Day se cumulent, et le choix reste après Start.** Choisis ensemble, Night part, puis Day 0,25 s après : on finit en jour. Day choisi une fois repart à chaque Start. `PanelV16`, lignes 813 à 821 et 916 à 959. À faire : vider le choix après l'envoi, et rendre Night et Day exclusifs.
2. **Night et Day sont refusés dans le jeu DEV publié** (« Studio only for now. »), alors que `SkipTo` y est maintenant permis avec `NightQuests`. `AdminService` ligne 1406, `Admin.OnlineEvents` ligne 215. À faire : les accepter là où `SkipTo` les accepte.
3. **Des cartes sont montrées alors que le serveur les refuse** : Night et Day avec « All servers », même en Studio ; Fortune, FortuneOpen et FortuneSeal hors de Studio. `allowsEvent` ne filtre qu'en PROD (`AdminController` ligne 2146). À faire : cacher ces cartes selon le jeu et la portée.
4. **Give donne deux fois** : l'appui sur la carte donne déjà (`AdminController` ligne 1003), puis « Give to » redonne (ligne 2280). L'écran dit de choisir, puis de donner. À faire : dans le v16, la carte choisit seulement. « My next box » ne donnera plus l'objet au passage.
5. **« Stop all » n'arrête que les thèmes et les boosts** (`AdminController` ligne 1437). L'événement live, Truck, Van et Fortune continuent, alors que l'écran dit « Ends every event ». À faire : les arrêter aussi.
6. **Night relancé pendant la nuit** affiche « Dawn », puis « Night has fallen », et repart à 4 min (`NightCycleService` lignes 1141 à 1143). À faire : ne pas passer par l'aube si c'est déjà la nuit.
7. **La nuit n'est jamais « Live »** et Stop répond « Nothing selected is running. » (`PanelV16` lignes 778 à 798). À faire : la montrer, et Stop lance Day.
8. **« My next box » ne s'annule plus** : `ForceSection.ClearButton` n'existe pas dans le v16. Proposition : un second appui sur le bouton annule.
9. **« Select all »** prend aussi Night, Day, les trois Fortune et les sept événements live, dont un seul peut passer. Proposition : thèmes et boosts seulement.
10. **Log, filtre Events** : il manque `StartEventAll` (`PanelV6` ligne 220).
11. **Deux onglets ouverts en moins d'une seconde** : le second répond « Too fast, wait a second. » (`AdminPanelService` ligne 372). Proposition : un délai par onglet.
12. **Les lignes « introuvable »** écrivent toujours `UI_Admin`, même pour le v16 (`AdminController` ligne 309). Elles ne bloquent pas le v16 ; écrire le vrai nom de l'écran aiderait.

**À essayer en jeu : une nuit de 22 s au lieu de 4 min**

Vu le 26/12 à 12 h 55, dans Studio, à deux, après une nuit tombée normalement. La cause n'est pas prouvée. Un seul envoi du panneau ne peut pas l'expliquer : il dure 6 s au plus. C'est donc une action séparée. **Question : as-tu tapé `/dawn`, ou appuyé sur Start avec Day encore choisi ?**

Sinon, refaire une nuit sans toucher au panneau. Si l'aube vient trop tôt, ouvrir Log avant de quitter :
- `StartEvent text="Day"` : le nom dit qui l'a lancé ;
- `StartEvent text="Night"` : la nuit a été relancée ;
- aucune ligne : `/dawn` ou `NightSkipTo`.

**De notre côté** : `StatusLabel` à remonter dans le panneau (les refus s'écrivent sur la barre d'objets), images et couleurs manquantes, deux textes faux.
