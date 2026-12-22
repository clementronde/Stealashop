---
name: retours-testeurs
description: À utiliser quand Cantin envoie une liste « Points à tester » de retours de testeurs (avec un numéro et un pseudo) : méthode de test en jeu sur la place DEV, règles de sécurité et format du rapport.
context: fork
background: false
---

# Tests des retours testeurs (Cantin, 05/12)

Quand Cantin envoie une liste « Points à tester » (retours des testeurs, avec un numéro et un pseudo), Claude cherche chaque point sans Play (code, bancs, lecture de la place, logs), puis prépare un court parcours sur la place **DEV** pour ce qui doit se voir en jeu. Cantin lance les Play (17/12) ; Claude n'en joue un que s'il le demande.

## Quand ne pas s'en servir

- Diagnostiquer un point déjà reproduit : skill `debugging`.
- Un test de la liste « Tests à faire » de la liaison (`T-0NN`) : règles dans CLAUDE.md (« Chaque session, et les tests en jeu »).

## Les 4 jeux

Rôles et ids : CLAUDE.md, « Les 4 jeux ». Ces tests se font sur le DEV.

Dans le code, TEST est traité comme DEV (`Config/GameEnv.luau`, `TEST_GAME_ID`, depuis le 26/11, a500) : même économie (table 2), mêmes interrupteurs `…Dev`, mais achats Robux et badges coupés (`ProductIds.PurchasesDisabled`). Les testeurs ont donc les mêmes valeurs que DEV, tant que la version publiée sur TEST est récente. Un point qui ne se reproduit pas sur DEV : vérifier si la version publiée sur TEST est plus ancienne que DEV, et penser aux achats coupés ; le dire dans le rapport.

## Règles

1. Si Cantin demande un Play : Play Solo ou Start Server dans Studio, sur DEV seulement. Ne rien publier, ne toucher ni à LAB, ni à TEST, ni à PROD.
2. Ne modifier aucun script ni aucune donnée pendant les tests. Un `print` ou un point d'arrêt ajouté pour lire le code est retiré à la fin. Aucune fusion d'agent ni aucun push de `src/` pendant la session de tests (Script Sync changerait le code en cours de test).
3. Ne pas écrire dans les DataStores réels : jouer en mode mock de ProfileStore (« Enable Studio Access to API Services » décoché, réglage que Cantin change lui-même) ou avec un profil de test, et le dire.
4. Points « Téléphone » : simulateur d'appareil de Studio, un Android et un iPhone, en portrait et en paysage.
5. Un point bloqué (il manque une info, il faut de vrais joueurs) est « Non testable », avec la raison. Ne jamais inventer un résultat.

## Pour chaque point

1. Le reproduire avec les étapes données : au banc ou par lecture du code ; en jeu, par le parcours joué, au moins 2 fois.
2. Résultat : « Reproduit », « Non reproduit » ou « Non testable ».
3. Reproduit : cause probable dans le code (fichier + fonction ou ligne), gravité (Bloquant, Gênant, Cosmétique) et correctif proposé, **sans l'appliquer**. Le diagnostic suit le skill `debugging`.
4. Non reproduit : dire si cela peut venir de la différence DEV / TEST (économie, produits, version publiée).
5. Captures dans Studio quand c'est utile.

## Rapport

Un tableau à coller dans l'onglet « À tester » de Cantin :

```
| N° retour | Quoi vérifier | Résultat | Gravité | Cause probable | Correctif proposé |
```

Puis 3 lignes au plus sur le plus urgent à corriger.
