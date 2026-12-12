---
paths:
  - "src/client/Controllers/**"
---
# Interfaces côté code (règle chargée en touchant ces fichiers)

- L'UI est à Clément : côté code, aucun visuel changé (couleurs, tailles, images, positions). Les éléments se trouvent par le contrat UI (`Contract/UI.luau` : `UI_<Nom>`, `Template` cloné, jamais un nom de propriété Roblox).
- Élément créé par le code : tailles en Scale + `UIAspectRatioConstraint`, boutons d'au moins 44 px sur téléphone. Piège : l'AspectRatio annule un `MinSize` de 44 (audit du 13/12, U3).
- Téléphone, clavier ou manette : `UserInputService.PreferredInput`, pas `TouchEnabled` (`get_best_practices`).
- Le client demande, le serveur décide (argent, raretés, prix).
- Essai téléphone : skill `rbx-device-simulator-lua` du MCP Studio ; le rendu est un test de Clément.
