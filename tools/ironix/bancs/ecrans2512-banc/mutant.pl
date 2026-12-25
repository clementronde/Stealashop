# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si la ligne visée n'existe pas exactement une fois. « parties » : liste.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $C = 'client/Controllers/PurchasedCardController.luau'; my $M = 'server/Services/MonetizationService.luau';
my $U = 'client/Controllers/UpgradesListController.luau'; my $A = 'client/Controllers/AuraShopController.luau';
my $O = 'client/Controllers/RobuxShop/ChanceView.luau'; my $S = 'client/Controllers/StoreInfoController.luau';
my %m = (
	etiquette => ['carte', $C, 'made("GAME PASS"', 'made("PASS"'],
	entrecaisses => ['carte', $C, 'local CRATE_CALM = 1.5', 'local CRATE_CALM = 0'],
	billet => ['carte', $C, 'entry.icon.Visible = offer == nil or offer.cash', 'entry.icon.Visible = true'],
	cleinconnue => ['carte', $C, 'or (offer == nil and message == "")', ''],
	image => ['carte', $C, 'packImage(purchase.key, offer.icon) or ""', 'nil'],
	effetlong => ['carte', $C, 'elseif key == "AutoCollect" then', 'elseif key == "?" then'],
	protection => ['carte', $C, 'endsIn(math.max(amount, bought))', 'endsIn(bought)'],
	opennow => ['serveur', $M, ' or sale.tier ~= nil or product.Minutes', ' or product.Minutes'],
	deuxcartes => ['serveur', $M, ' or sale.tier ~= nil or product.Minutes ~= nil then', ' or sale.tier ~= nil then'],
	revenucaisse => ['serveur', $M, 'revealIncomeOf(itemId, nil, weights[table.find(got, itemId) or 0]) or 0', '0'],
	sanscaisse => ['serveur', $M, "\t\tMonetizationService.Card.crate(player, got, weights)", "\t\tlocal _ = got"],
	essai => ['serveur', $M, "\t\t\t\t\tMonetizationService.Trials.start(player, pass, true)\n", "\t\t\t\t\tMonetizationService.Trials.start(player, pass, true)\n\t\t\t\t\tMonetizationService.Card.send(player, pass.Key, 0)\n"],
	arrivee => ['serveur', $M, "\t\telseif kind == \"Trial\" then\n\t\t\tMonetizationService.Trials.note(", "\t\t\tMonetizationService.Card.send(player, pass.Key, 0)\n\t\telseif kind == \"Trial\" then\n\t\t\tMonetizationService.Trials.note("],
	testdev => ['serveur', $M, "achat de test, jeu DEV\")\n\t\t\tMonetizationService.Card.send(player, pass.Key, 0)", "achat de test, jeu DEV\")\n\t\t\tlocal _ = nil"],
	panne => ['serveur', $M, 'warn(`[MonetizationService] carte de {key} vers', 'error(`[MonetizationService] carte de {key} vers'],
	speed => ['serveur', $M, '* finite(stats.GetTrailMultiplier(player))', '* 0'],
	coupureserveur => ['serveuroff', $M, 'and MonetizationService.Audit.on("Screens2512")', 'and true'],
	fige => ['upgrades', $U, "\t\tframe.ScrollingEnabled = true\n", ""],
	lignesgrandes => ['upgrades', $U, 'size.Y.Scale / k', 'size.Y.Scale'],
	canvaslivre => ['upgrades', $U, 'bottom > 1 then', 'bottom > 0 then'],
	hauteurcanvas => ['upgrades', $U, 'whole.Scale * k', 'whole.Scale'],
	coupureliste => ['upgrades', $U, 'if scrollOn() and bottom > 1', 'if bottom > 1'],
	nouvelecran => ['trails', $A, 'UDim2.new(made.X.Scale * share', 'UDim2.new(made.X.Scale'],
	marge => ['trails', $A, 'grid.AbsoluteContentSize.X + sides', 'grid.AbsoluteContentSize.X'],
	coupuretrails => ['trails', $A, 'if not ok or on ~= true or list == nil', 'if list == nil'],
	cartesscale => ['trails', $A, "\t\t\tgrid.CellSize = size\n", "\t\t\tlocal _ = size\n"],
	derriere => ['odds', $O, "\t\tlist.ScrollingEnabled = false\n", "\t\tlocal _ = list\n"],
	rendu => ['odds', $O, 'held.list.ScrollingEnabled = held.was', 'held.list.ScrollingEnabled = true'],
	eteint => ['odds', $O, "thaw() -- éteint par un autre code", "local _ = nil -- éteint par un autre code"],
	coupureodds => ['oddsoff', $O, 'if api.scroller and LiveFeatures.On("Screens2512") then', 'if api.scroller then'],
	loin => ['panneaux', $S, 'local bestDistance: number = OnGlass.DistHide', 'local bestDistance: number = 70'],
	orange => ['panneaux', $S, 'damageLevel = if damageLevel == "Orange" then "Red" else damageLevel', 'damageLevel = damageLevel'],
	tuto => ['panneaux', $S, 'return not (type(step) == "number" and step > 0)', 'return step ~= step or true'],
	cassee => ['panneaux', $S, 'window:GetAttribute("Broken") == true or', 'false or'],
	ecart => ['panneaux', $S, 'bar / 2 + NEAR_GAP_PX)', 'bar / 2)'],
	tete => ['panneaux', $S, 'position.Y + OnGlass.HeadLift', 'position.Y'],
	coupurepanneaux => ['panneauxoff', $S, "\tif not (Features.StoreInfoNear == true or (Features.StoreInfoNearDev == true and isDev)) then\n\t\treturn false", "\tif false then\n\t\treturn false"],
);
if ($nom eq 'liste') { print join("\n", map { "$_:$m{$_}[0]" } sort keys %m), "\n"; exit 0; }
my $e = $m{$nom} or die "mutant inconnu : $nom\n";
my (undef, $f, $a, $b) = @$e;
open(my $h, '<:raw', "$src/$f") or die "$f : $!\n"; local $/; my $s = <$h>; close $h;
$s =~ s/\r\n/\n/g;
my $n = () = $s =~ /\Q$a\E/g;
if ($n != 1) { print STDERR "$nom : $n occurrence(s) dans $f\n"; exit 1; }
$s =~ s/\Q$a\E/$b/;
open($h, '>:raw', "$src/$f") or die; print $h $s; close $h;
