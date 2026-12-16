--!strict
-- Version du jeu, lisible par le serveur et le client (ReplicatedStorage/Shared/Version).
-- F-057 (chantier de fidélité, 16/12) : Revision = la révision git des scripts publiés. Dans le dépôt, elle vaut toujours
-- « ? » (jamais commitée autrement) ; juste avant une publication, tools/ironix/bancs/publication-paires-banc/
-- inscrire-revision.sh l'écrit dans la copie de travail que Script Sync envoie à la place (commit court, « +modifs » si src
-- a des changements non commités), puis « --remettre » la remet à « ? » après la publication. Donnée seule : aucun effet
-- au require ; la lire : require(ReplicatedStorage.Shared.Version).Revision (barre de commande, sortie, panneau Admin).
return {
	Game = "Steal a Shop",
	Build = "0.0.1",
	Revision = "?",
}
