# Steal a Shop : rapport stats et pubs (21/12/2026)

Sources : Creator Dashboard de la PROD (lu le 21/12), diagnostic du code par un agent (lecture seule et simulateur d'économie du dépôt), analyse de ChatGPT (GPT-6.3 Astra, réflexion Pro). Les détails sont dans le même dossier : `donnees_dashboard_2026-12-21.md`, `diagnostic_jeu.md` et `chatgpt_analyse_et_prompts.md`.

## 1. Où on en est (moyenne sur 7 jours, comparée aux jeux du même genre)

| Stat | Nous | Médiane (50e) | Notre rang |
|---|---|---|---|
| Rétention jour 1 | 3,4 % | 8,2 % | **10e centile** |
| Taux d'engagement (accueil) | 0,0 à 0,4 % | 2,4 % | **2e** |
| Temps de jeu moyen | 10,2 min | 12,4 min | 37e |
| Revenu par payeur | 61,5 R$ | 62,8 R$ | 33e |
| Conversion payeurs | 0,76 % | 0,35 % | 51e (au-dessus) |
| Rétention jour 7 | 6,2 % | 0,7 % | 97e (échantillon trop petit) |

85 % des nouveaux joueurs viennent des pubs. La page d'accueil de Roblox nous montre à 153 joueurs par jour, et environ 1 seul y joue.

## 2. Pourquoi : où les joueurs partent

1. **Juste après le tuto, il n'y a plus de but.** 70 % des joueurs encaissent leur premier argent vers 2 min 30, mais 36 % seulement jouent encore à 5 min. La zone 2 demande 15 000 Speed, soit environ 15 min de jeu (17 min avant le premier braquage, d'après le simulateur), et l'objectif de vitesse ne s'affiche que sur le tapis. 44 % ne dépassent jamais la zone 1.
2. **Le cadeau de fin de tuto se débloque trop tard.** Il est donné vers 5 à 8 min, puis verrouillé 15 min : pendant ce temps il ne rapporte rien et peut être volé. 64 % des joueurs ne le voient jamais débloqué.
3. **Rien ne pousse à revenir le lendemain.** Le cadeau du jour 2 (un objet de zone 3) n'est pas annoncé avant le départ. L'accord pour les notifications est demandé à 4 min, quand la plupart sont déjà partis. Aucune notification « objet débloqué » ni « cadeau prêt ».
4. **Les pubs Kids et Select amenaient des joueurs qui partent vite.** La meilleure, à 3,9 % de CTR, donne 1,3 min de session. Elle est suspendue depuis le passage en tous âges.
5. **Boutique Robux :** 405 ouvertures, 22 achats lancés, 6 réussis. Le Starter Pack arrive 3 min après la fin du tuto, et les essais gratuits des passes ne sont pas activés.

## 3. Plan pour passer au-dessus de la médiane (pour Cantin, après ton accord)

| # | Correctif | Stat visée | Coût |
|---|---|---|---|
| 1 | **Cadeau de fin plus tôt** (dès le premier vol) et **verrouillé 3 min au lieu de 15**, avec un compte à rebours au-dessus de l'objet. Objet à choisir par Cantin : le Hoverboard plutôt que le Galaxy Projector, qui casse la suite de l'économie | J1, temps de jeu | Config + petit code |
| 2 | **Barre « Speed → ZONE 2 » toujours visible** sur le HUD, pas seulement sur le tapis (L-810). Simulateur : zone 2 ouverte à 8 min au lieu de 12 | Temps de jeu, J1 | Code moyen, petite UI |
| 3 | **Prix du début revus** (variante 6b de L-802, déjà calculée). Simulateur : revenu à 10 min doublé | Temps de jeu, J1 | Config seul |
| 4 | **Annoncer le cadeau du lendemain avant le départ** (« Tomorrow: Zone 3 item! ») et demander l'accord pour les notifications au moment du cadeau | J1, J7 | Config + petit code |
| 5 | **Deux notifications** : « ton objet est débloqué » et « ton cadeau du jour est prêt » | J1 | Petit code |
| 6 | **Starter Pack 30 à 60 s après le premier encaissement**, et **essais gratuits des passes** ×2 Cash et ×2 Speed | Conversion, revenu par payeur | Config + Creator Hub |
| 7 | Offre ×2 Speed (19 R$) quand on se fait attraper en zone 2 faute de vitesse | Conversion | Petit code |
| 8 | Lire les événements déjà envoyés (moment du départ, dernière action) pour les étapes où le tuto perd 10 à 15 % | Pilotage | Aucun |

Ordre conseillé : 1, 2 et 3 dans une seule version à tester, puis 4 et 5. Côté marketing, en parallèle : nouvelle campagne et nouvelle icône.

ChatGPT arrive à la même conclusion : le trou est entre le vol et la première amélioration. Il ajoute un premier achat immédiat et la pose automatique. Il rappelle aussi que le 50e centile ne suffit pas à lui seul pour être recommandé sur l'accueil.

## 4. Pubs : ce qui marche

| Miniature | CTR | Ce qu'elle montre |
|---|---|---|
| Poursuite de jour (diamant, vigile qui court, boutique rose) | **4,2 %** | Le vigile est sur le point de l'attraper : tension immédiate, objet brillant, décor Roblox coloré |
| Diamant de nuit (n° 10) | 4,0 % | Objet qui éclaire le visage, vigile qui dort, vitrine cassée |
| Couronne de nuit avec texte « CROWN +$653.27B/s », trône doré | 3,9 % | Objet de valeur énorme et chiffre de gain |
| « Don't wake him » (n° 14), E STEAL, vue à la première personne | 3,2 à 3,3 % | Bonnes, mais l'objet ou l'action est moins lisible |
| Passage par la vitrine (n° 11) | 1,6 % | Couronne trop petite, voleur qui pose |
| Rendus pastel sans texte (test du 13/12) | 0,9 à 2,0 % | Aucune tension, dragon pastel peu désirable |

- **La nuit n'est pas la clé :** le trône de jour fait 3,9 %, comme la couronne de nuit. Ce qui compte, c'est la tension (vigile proche) et un objet très désirable.
- **Le point faible est après le clic :** seul un clic sur deux devient une partie, et les sessions durent 1,3 à 3,1 min. Il faut juger une pub aussi sur le temps de jeu qu'elle amène, pas seulement sur son CTR.
- Pour savoir si une image fait 5 % plutôt que 4,2 %, il faut environ 11 000 impressions par image.

## 5. Nouvelle campagne (prête à créer, en pause, pour ton choix)

- **Budget : 10 € par jour pendant 10 jours.** Le gestionnaire compte en dollars : environ 11-12 $ par jour, je confirme le taux au moment de créer.
- **Cible : tous les utilisateurs, objectif « Lectures »** (comme VAGUE2, notre meilleur coût par partie : 0,024 $). Plus de Kids et Select.
- **5 miniatures** au plus, pour atteindre environ 11 000 impressions chacune. Candidates :
  1. la poursuite de jour (4,2 %), notre référence ;
  2. la même poursuite de nuit (Gemini v2) ;
  3. le diamant de nuit v2 (vigile plus grand) ;
  4. « Don't wake him » v2 (pull rayé), de nuit ou de jour ;
  5. une nouvelle image tirée des prompts de ChatGPT (« ONE HAND AWAY » ou « CAUGHT AT THE SHELF »), en cours de génération.

## 6. Ce qui n'est pas fait

- Aucun Play, aucun test humain. Les gains du simulateur sont des estimations.
- ChatGPT n'a pas « testé le jeu » : il faudrait un Play dans le DEV avec ton accord.
- Les correctifs du jeu ne sont pas encore envoyés à Cantin : j'attends ton accord pour les écrire dans la liaison.
- Gemini n'a pas obtenu trois corrections : la couronne touche encore la bulle sur la n° 14, et les vigiles ne sont agrandis que d'environ 25 %.
