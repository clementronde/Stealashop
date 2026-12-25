Panneaux des magasins (L-1050 point 19), retour de Clément du 25/12 : « il manque la speed ; pas le YOU, juste tu annonces ce qu'il faut ».
On garde StoreInfoNear tel quel : même modèle `BB_StoreInfo`, mêmes noms, mêmes couleurs, 20 studs, 8 px au-dessus de la barre. Le modèle est seulement rhabillé en petit bloc (icône, puis nombre).
1. À faire, dans `build` de StoreInfoController, après l'écriture de Damage et Speed. Sans l'attribut, rien ne change :
```lua
if gui:GetAttribute("ValuesOnly") == true then -- « 320K » : l'icône dit déjà Strength ou Speed
	for _, value in { damage, speed } do
		if value then value.Text = (string.gsub(value.Text, "^%a+ ", "")) end
	end
end
```
2. Si possible, l'apparition (aujourd'hui sèche) : s de 0 à 1 en 0,20 s, Quad Out ; `Size` = taille du modèle × s et `SizeOffset.Y` = 0,5 / s, pour grossir depuis son centre (partir de s = 0,05). Sortie : fondu 0,18 s, comme la barre de PV. Un magasin en remplace un autre : l'ancien sort pendant que le nouveau entre.
`BB_StoreNeed` est abandonné : ne pas le coder. Clément pose le modèle après la ligne du point 1.
