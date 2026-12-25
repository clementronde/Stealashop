# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si la ligne visée n'existe pas (exactement une fois).
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $U = 'shared/Config/UiMotion.luau'; my $B = 'client/Controllers/Escape/SecuredBanner.luau'; my $F = 'client/Controllers/UiFeelController.luau';
my $C = 'client/Controllers/PurchasedCardController.luau'; my $M = 'server/Services/MonetizationService.luau';
my %m = (
	arrivee => [$U, 'In = { Delay = 0.1, Time = 0.25', 'In = { Delay = 0.1, Time = 0.45'],
	delai => [$U, 'In = { Delay = 0.1,', 'In = { Delay = 0,'],
	hauteur => [$U, 'Drop = 0.23', 'Drop = 0.1'],
	courbe => [$U, 'From = 0.8, Style = Enum.EasingStyle.Back', 'From = 0.8, Style = Enum.EasingStyle.Quad'],
	pop => [$U, 'Peak = 1.16', 'Peak = 1'],
	reste => [$U, 'Hold = 1.8', 'Hold = 2.3'],
	sortie => [$U, 'Out = { Time = 0.2', 'Out = { Time = 0.15'],
	divin => [$U, 'StyleOf = { Divine = "Secret" }', 'StyleOf = {}'],
	tour => [$U, 'Legendary = 16', 'Legendary = 12'],
	fond => [$B, 'child.Name == style)', 'child.Name == style or child.Visible)'],
	glow => [$B, '"Visible", period ~= nil)', '"Visible", true)'],
	nomteint => [$B, 'setText(current, "ItemName", def.DisplayName)', 'RarityFx.Apply(setText(current, "ItemName", def.DisplayName) :: any, def.Rarity)'],
	revenu => [$B, 'info.Income or Formulas', 'Formulas'],
	exemple => [$B, 'write(current, icon, "Visible", false)', 'local _ = nil'],
	remise => [$B, 'write(current, banner, "Position", above(current))', 'banner.Position = above(current)'],
	cache => [$U, 'Hide = { "Card", "Banner", "Veil", "SecuredFx" }', 'Hide = { "Card", "Banner", "SecuredFx" }'],
	origineclient => [$F, 'secured.From ~= "Store"', 'secured.From == ""'],
	carteremontre => [$F, "\t\tlocal shown = state.visibles[object]\n", "\t\tlocal shown = true\n"],
	arret => [$F, "\t\tsecured.Stop()", "\t\tlocal _ = secured"],
	interrupteur => [$F, 'or not switchOn("SecuredBanner")', 'or false'],
	second => [$F, "task.delay(UiMotion.SecuredBanner.Hold, function()\n\t\t\tif escape == state then", "task.delay(UiMotion.SecuredBanner.Hold, function()\n\t\t\tif true then"],
	flashs => [$F, 'if Settings.Flag(localPlayer, "Flash") then', 'if true then'],
	originemagasin => ['server/Services/UnboxService.luau', ', "Store")', ')'],
	originejoueur => ['server/Services/PvPService.luau', 'nil, "Player")', 'nil, "Store")'],
	montant => [$C, 'Format.money(purchase.amount)', 'Format.money(purchase.amount * 2)'],
	file => [$C, "table.insert(queue, { key = key", "table.clear(queue)\n\t\t\ttable.insert(queue, { key = key"],
	perdue => [$C, 'table.insert(queue, 1, purchase)', 'local _ = purchase'],
	poursuite => [$C, 'chase.IsChased()', 'false'],
	vol => [$C, 'localPlayer:GetAttribute("Carrying") ~= nil or', 'false or'],
	magasin => [$C, 'or localPlayer:GetAttribute("StealthStore") ~= nil', ''],
	capture => [$C, 'if HudMask.IsActive(key) then', 'if false then'],
	arriveecarte => [$C, 'feel.GetEscapeState().Active == true', 'false'],
	masque => [$C, "\tHudMask.Pop(MASK_KEY)", "\tlocal _ = MASK_KEY"],
	resteui => [$C, 'KeepScreens = { SPEC.Screen }', 'HideScreens = {}'],
	dim => [$C, 'if not insideCard(gui, input.Position.X, input.Position.Y) then', 'if true then'],
	bouton => [$C, ':Connect(PurchasedCardController.Close)', ':Connect(function() end)'],
	icone => [$C, "\t\t\tplaceIcon(entry)", "\t\t\tlocal _ = entry"],
	eteinte => [$C, 'and not HudMask.IsShown(current)', 'and false'],
	recopie => [$C, 'findScreen(StarterGui) ~= nil', 'false'],
	incomplet => [$C, 'or not complete(gui)', 'or false'],
	fenetre => [$U, '"UI_Obtained", -- L-999 (22/12) : la carte', '-- L-999 (22/12) : la carte'],
	cadeau => [$M, 'sale.product, sale.gift == nil)', 'sale.product, true)'],
	cadeausale => [$M, '{ product = product, gift = offer }', '{ product = product }'],
	montantserveur => [$M, 'product.Key, amount, message)', 'product.Key, amount + 1, message)'],
	doublon => [$M, "\t\tif ok then\n\t\t\treturn\n\t\tend\n\t\twarn(`[MonetizationService] PurchaseShown", "\t\twarn(`[MonetizationService] PurchaseShown"],
	coupureserveur => [$M, 'bought and MonetizationService.Audit.on("PurchasedCard")', 'bought'],
);
if ($nom eq 'liste') { print join("\n", sort keys %m), "\n"; exit 0; }
my $e = $m{$nom} or die "mutant inconnu : $nom\n";
my ($f, $a, $b) = @$e;
open(my $h, '<:raw', "$src/$f") or die "$f : $!\n"; local $/; my $s = <$h>; close $h;
$s =~ s/\r\n/\n/g;
my $n = () = $s =~ /\Q$a\E/g;
if ($n != 1) { print STDERR "$nom : $n occurrence(s) dans $f\n"; exit 1; }
$s =~ s/\Q$a\E/$b/;
open($h, '>:raw', "$src/$f") or die; print $h $s; close $h;
