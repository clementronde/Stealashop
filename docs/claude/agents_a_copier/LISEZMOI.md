# Agents à copier dans `.claude/agents/`

Les 7 agents de domaine de l'organisation du 05/12 : `map-zones`, `modeles-objets`, `vfx-son`, `animateur`, `ui-figma`, `executant-studio`, `da-benchmark`. Un hook interdit aux sessions de Claude d'écrire dans `.claude/` : c'est donc toi, Clément, qui les copies, une seule fois.

## La commande (PowerShell, à coller telle quelle)
Elle ne remplace aucun agent qui existe déjà : elle le signale et passe au suivant.

```powershell
$src = "C:\Users\Charment\Documents\Stealashop\docs\claude\agents_a_copier"
$dst = "C:\Users\Charment\Documents\Stealashop\.claude\agents"
foreach ($f in "map-zones.md","modeles-objets.md","vfx-son.md","animateur.md","ui-figma.md","executant-studio.md","da-benchmark.md") {
  $cible = Join-Path $dst $f
  if (Test-Path $cible) { Write-Host "Déjà là, pas copié : $f" }
  else { Copy-Item -Path (Join-Path $src $f) -Destination $cible; Write-Host "Copié : $f" }
}
```

## Ensuite
- Les agents sont lus au démarrage d'une session : dans la conversation du Chef de projet, tape `/agents` pour vérifier qu'ils sont là (sinon, rouvre la conversation).
- Pour mettre à jour un agent déjà copié, le Chef modifie le fichier ici, puis tu le recopies à la main en remplaçant l'ancien (`Copy-Item … -Force`, un seul fichier à la fois).

## À savoir
- Chaque agent a une liste d'outils fermée, sans l'outil Agent : il ne peut pas lancer de sous-agent.
- Les noms des outils Figma de `ui-figma` (`mcp__26c2c088-…`) sont ceux du connecteur Figma de ce poste. Si `/agents` signale un outil inconnu, ou si l'agent ne voit pas Figma, remplace-les par les noms affichés dans `/mcp`.
- Modèle : Sonnet pour tous. Le Chef peut lancer un agent en Opus pour juger un rendu, ou en Haiku pour un travail mécanique.
