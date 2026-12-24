#!/usr/bin/env perl
# Pose un mutant du banc luckpaliers dans une copie de src.  perl mutant.pl <n> <src>   |   perl mutant.pl liste
use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($M, $O, $P, $D, $C, $S, $V, $H, $W) = ("shared/Config/Monetization.luau", "shared/OpenLuck.luau", "shared/Config/ProductIds.luau", "shared/ChanceDetails.luau",
	"client/Controllers/RobuxShop/ChanceView.luau", "client/Controllers/RobuxShopController.luau", "server/Services/MonetizationService.luau", "server/Services/StoreHeistService.luau", "client/Controllers/WheelController.luau");
# nom de la règle cassée, partie:passe qui doit rougir, fichier, texte, remplacement
my @mutants = (
	["paliers additionnés au lieu du plus haut", "chances:dev", $M, "result = math.max(result, step.Multiplier)\n\t\tend\n\tend\n\treturn result\nend\n\n-- L-1035 : clé", "result += step.Multiplier\n\t\tend\n\tend\n\treturn result\nend\n\n-- L-1035 : clé"],
	["Luck plafonnée à ×16", "chances:dev", $M, "	return result\nend\n\n-- L-1035 : clé", "	return math.min(result, 16)\nend\n\n-- L-1035 : clé"],
	["palier payé perdu, vente coupée", "chances:coupe", $M, "(LUCK_TIERS or PAID_EFFECT_KEPT or step.Key", "(LUCK_TIERS or step.Key"],
	["Luck donnée à un compte restreint", "chances:dev", $O, "if monetization.LuckMultiplier == nil or player:GetAttribute(\"PaidRandomItems\") ~= \"allowed\" then", "if monetization.LuckMultiplier == nil then"],
	["Ids DEV inversés", "chances:dev", $P, "LuckTier8 = 2132982867,\n\tLuckTier16 = 2133316304,", "LuckTier8 = 2133316304,\n\tLuckTier16 = 2132982867,"],
	["un Id DEV posé en PROD", "chances:prod", $M, "{ Key = \"LuckTier4\", Id = 0,", "{ Key = \"LuckTier4\", Id = 2129664133,"],
	["paliers en vente interrupteur éteint", "chances:prod", $M, "Price = 49, Ready = LUCK_TIERS, CardColor", "Price = 49, Ready = true, CardColor"],
	["×2 à 19 R\$ interrupteur éteint", "chances:prod", $M, "if LUCK_TIERS then 19 else 199", "19"],
	["Luck offrable en cadeau", "chances:dev", $M, "	CashTier4 = 0,\n	CashTier8 = 0,", "	LuckTier4 = 0,\n	CashTier4 = 0,\n	CashTier8 = 0,"],
	["ODDS : « sans » ignore les paliers possédés", "chances:dev", $D, "return best(false), best(true)", "return 1, best(true)"],
	["ODDS : « avec » reste à ×2", "chances:dev", $D, "return best(false), best(true)", "return best(false), valid(parts.PassBuy)"],
	["ODDS : un palier n'a pas de vue", "boutique:deals", $D, "(Monetization.IsLuckPass(key) and ChanceDetails.ConformOn())", "(key == \"DoubleLuck\" and ChanceDetails.ConformOn())"],
	["caisse payante tirée sans la Luck", "chances:dev", $V, "table.insert(got, drawCrate(luckOdds))", "table.insert(got, drawCrate(nil))"],
	["caisse payante montrée avec un plafond", "chances:dev", $D, "return if boost == boost and boost > 1 and boost < math.huge then boost else 1", "return if boost == boost and boost > 1 and boost < math.huge then math.min(boost, 32) else 1"],
	["caisse : plus d'Épique, jamais dit", "boutique:deals", $C, "first = if gone and lowest then", "first = if false and lowest then"],
	["colis : tiré sans le gamepass", "chances:dev", $O, "		Pass = OpenLuck.PassFactorOf(player),", "		Pass = 1,"],
	["roue : chances écrites sans le gamepass", "chances:dev", $W, "return OpenLuck.WheelLuck(localPlayer)", "return math.min(2, OpenLuck.WheelLuck(localPlayer))"],
	["toutes les cartes Luck à la fois", "boutique:deals", $S, "not Monetization.IsLuckTier(offer.key) or offer.key == Monetization.LuckCardKey(passOwned)", "true"],
	["palier déjà possédé revendu", "boutique:deals", $M, "return LUCK_LADDER[math.min(highest + 1, #LUCK_LADDER)].Key", "return LUCK_LADDER[math.max(math.min(highest, #LUCK_LADDER), 1)].Key"],
	["la carte ne suit pas l'achat", "boutique:deals", $S, "local out = Monetization.LuckCardKey(passOwned) or \"\"", "local out = \"\""],
	["carte Luck cherchée dans GamepassesSection d'abord", "boutique:deals", $S, "elseif Monetization.IsLuckTier(offer.key) then \"Luck\" else nil", "else nil"],
	["carte absente sans modèle du palier", "boutique:famille", $S, "Luck = \"DoubleLuck\" } ::", "Luck = \"\" } ::"],
	["petite carte : « ×2 LUCK » vend un autre palier", "boutique:secours", $S, "		setText(frame, \"ItemName\", offer.displayName)\n	end\n	if common then", "	end\n	if common then"],
	["« ×2 » au lieu de DOUBLE", "boutique:deals", $S, "if gain == 2 and not max and not plain then", "if gain == 2 and not max and card.model == nil then"],
	["MAX : « 64x » pas montré", "boutique:deals", $S, "		setVisible(maxGain, max)\n", ""],
	["MAX vendu", "boutique:deals", $S, "if id == nil or owns(offer) then", "if id == nil then"],
	["essai gratuit pris pour un achat", "boutique:deals", $S, " and localPlayer:GetAttribute(PASS_TRIAL_PREFIX .. key) ~= true", ""],
	["palier vendu à un compte restreint", "boutique:deals", $S, "or Monetization.IsLuckPass(offer.key) then\n\t\tlocal policy", "or offer.key == \"DoubleLuck\" then\n\t\tlocal policy"],
	["écran d'aujourd'hui : paliers hors de la carte de Clément", "boutique:actuel", $S, "offer.pass ~= nil and Monetization.IsLuckPass(offer.key) then", "offer.key == \"DoubleLuck\" then"],
	["note du téléphone : trois lignes", "boutique:deals", $C, "RoundedEnd = \"%s · rounded", "RoundedEnd = \"%s\\nRounded"],
	["gamepass donné sur le seul signal du client", "serveur:dev", $V, "MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)", "true or MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)"],
	["achat confirmé pris pour un essai", "serveur:dev", $V, "return if info.Owned == true then \"Owned\" elseif", "return if false then \"Owned\" elseif"],
	["essai pris pour un achat", "serveur:dev", $V, "elseif info.Active == true then \"Trial\" else \"None\"", "elseif info.Active == true then \"Owned\" else \"None\""],
	["essai fini, Luck gardée", "serveur:dev", $V, "			setOwned(player, pass, false, \"essai gratuit fini\")\n", ""],
	["panne de Roblox : l'acheteur n'a rien", "serveur:dev", $V, "					MonetizationService.Trials.start(player, pass, false)\n", ""],
	["interrupteur recoupé : la ×2 vendue à qui a mieux", "boutique:prod", $S, "return owns(offer) or Monetization.LuckMultiplier(passOwned) <= (offer.pass.LuckFactor or 1)", "return true"],
	["texte : les paliers ont l'air de s'additionner", "chances:dev", $M, "replaces lower passes, adds up", "adds up"],
);
if ($ARGV[0] eq "liste") { my $n = 0; printf "%d|%s|%s\n", ++$n, $_->[1], $_->[0] for @mutants; exit 0; }
my ($n, $src) = @ARGV;
my $m = $mutants[$n - 1] or die "mutant $n inconnu\n";
open my $in, "<:raw:encoding(UTF-8)", "$src/$m->[2]" or die "$m->[2] : $!\n"; local $/; my $text = <$in>; close $in;
$text =~ s/\r\n/\n/g;
my $found = () = $text =~ /\Q$m->[3]\E/g;
die "mutant $n ($m->[0]) : texte trouvé $found fois\n" unless $found >= 1;
$text =~ s/\Q$m->[3]\E/$m->[4]/g;
open my $out, ">:raw:encoding(UTF-8)", "$src/$m->[2]" or die $!; print $out $text; close $out;
