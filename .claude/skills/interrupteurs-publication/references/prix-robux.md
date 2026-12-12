# Prix Robux : le code fait foi (Cantin, 11/12)

Le 11/12, des joueurs payaient chez Roblox plus que le prix affiché par le jeu (×2 Speed affiché 49, payé 149). Décision de Cantin : les prix de `src/shared/Config/Monetization` font foi, Roblox doit avoir les mêmes, et la tarification gérée ou régionale est coupée partout (« on garde le prix de même de partout »).

## À chaque nouveau produit ou gamepass

- Le créer chez Roblox au prix du code, **hors vente** tant que son interrupteur est éteint, sans tarification régionale.
- Le mettre en vente quand son interrupteur s'allume dans le jeu visé.
- Ne rien créer ni changer sur un jeu sans la demande de Cantin (PROD : son accord explicite). Skill Roblox utile : `rbx-open-cloud-usage` (MCP Studio, `open_cloud_invoke`).

## Avant une publication : comparer les prix

Open Cloud, univers `{u}` du jeu visé (Id dans CLAUDE.md) :

- gamepasses : `GET /game-passes/v1/universes/{u}/game-passes/creator`
- produits : `GET /developer-products/v2/universes/{u}/developer-products/creator`

Chaque prix doit égaler celui de `Config/Monetization`. Un écart se signale à Cantin avant de publier.

## Couper la tarification d'un gamepass

`PATCH` du gamepass en multipart :

```
{"isManagedPricingEnabled":"false","isRegionalPricingEnabled":"false","price":"N"}
```

Fait le 11/12 sur les 10 gamepasses PROD ; les 10 produits PROD ont été remis au prix du code le même jour.
