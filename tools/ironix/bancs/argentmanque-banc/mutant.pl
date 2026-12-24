# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si le texte visé n'y est pas exactement une fois.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $R = 'shared/CashShort.luau'; my $C = 'client/Controllers/CashShortController.luau'; my $B = 'client/Controllers/RobuxShopController.luau';
my $S = 'server/Services/ShopService.luau'; my $T = 'server/Services/SkillTreeService.luau'; my $G = 'server/Services/GearService.luau';
# nom => [partie du banc qui doit rougir, fichier, avant, après]
# Pas de mutant « jeu TEST » : la partie « ferme » tient par deux gardes (purchasesOff, et tous les Ids à 0), une seule retirée reste verte.
my %m = (
	envoiboutique => ['serveur', $S, "\tCashShort.Refuse(player, price, itemName)\n", ""],
	envoicompetence => ['serveur', $T, "\t\tCashShort.Refuse(player, price, skill.DisplayName)\n", ""],
	envoiequipement => ['serveur', $G, "\t\tCashShort.Refuse(player, gear.Price, gear.DisplayName)\n", ""],
	nom => ['serveur', $S, 'notEnoughCash(player, cost, upgrade.DisplayName)', 'notEnoughCash(player, cost, upgrade.Id)'],
	reussi => ['serveur', $S, "\temitPurchase(player, \"Upgrade\", upgrade.Id, cost, newLevel)", "\tCashShort.Refuse(player, cost * 2, upgrade.DisplayName)\n\temitPurchase(player, \"Upgrade\", upgrade.Id, cost, newLevel)"],
	autrerefus => ['serveur', $S, "\t\tnotify(player, MESSAGES.FarFromWeaponShop, \"Warning\")", "\t\tnotEnoughCash(player, toolPrice(tool), tool.DisplayName)"],
	coupureserveur => ['serveuroff', $R, "\tif not CashShort.On() then\n\t\treturn\n\tend\n", ""],
	coupureclient => ['clientoff', $C, "\tif not CashShort.On() then\n\t\treturn\n\tend\n", ""],
	manque => ['serveur', $R, 'math.ceil(price - have)', 'math.ceil(price)'],
	pluspetit => ['regle', $R, 'pack.Amount < best.Amount', 'pack.Amount > best.Amount'],
	couvre => ['regle', $R, 'if pack.Amount >= missing and', 'if'],
	passage => ['regle', $R, "\tif previous ~= nil and now - previous <= CashShort.PadGap then\n\t\treturn false -- même passage sur la plaque\n\tend\n", ""],
	trente => ['regle', $R, 'CashShort.PadInterval = 30', 'CashShort.PadInterval = 20'],
	boutonattend => ['regle', $R, "\tif pad ~= nil then\n\t\tlocal state", "\tif true then\n\t\tpad = pad or \"\"\n\t\tlocal state"],
	tuto => ['regle', $R, "\tif context.Tutorial then\n\t\treturn \"Tutorial\"\n\telseif context.Carrying then", "\tif context.Carrying then"],
	porte => ['regle', $R, "\telseif context.Carrying then\n\t\treturn \"Carrying\"\n", ""],
	poursuite => ['regle', $R, "\telseif context.Chased then\n\t\treturn \"Chased\"\n", ""],
	magasin => ['regle', $R, "\telseif context.InStore then\n\t\treturn \"InStore\"\n", ""],
	scene => ['regle', $R, "\telseif context.Scene then\n\t\treturn \"Scene\"\n", ""],
	fermes => ['regle', $R, 'or packs == nil or #packs == 0 then', 'or packs == nil then'],
	cartesanspack => ['regle', $R, 'if card and pack ~= nil then "Card"', 'if card then "Card"'],
	carteabsente => ['regle', $R, 'if card and pack ~= nil then "Card"', 'if pack ~= nil then "Card"'],
	tutoclient => ['client', $C, 'Tutorial = type(step) == "number" and step > 0,', 'Tutorial = false,'],
	porteclient => ['client', $C, 'Carrying = localPlayer:GetAttribute("Carrying") ~= nil,', 'Carrying = false,'],
	poursuiteclient => ['client', $C, 'Chased = chased,', 'Chased = false,'],
	magasinclient => ['client', $C, 'InStore = localPlayer:GetAttribute("StealthStore") ~= nil,', 'InStore = false,'],
	ouvertureclient => ['client', $C, 'localPlayer:GetAttribute("RevealProtected") == true or', 'false or'],
	masqueclient => ['client', $C, '(target ~= nil and HudMask.IsMasked(target))', 'false'],
	section => ['client', $B, "\t\t\t\t\t\tscrollTo(current, card.frame)\n\t\t\t\t\t\treturn\n", ""],
	mauvaisecarte => ['client', $B, 'if card.offer.key == key and card.frame.Visible and card.frame.Parent ~= nil then', 'if card.frame.Visible and card.frame.Parent ~= nil then'],
	sansclic => ['client', $C, "\t\tshop.OpenOnOffer(CashShort.Tab, plan.Key)\n\telseif", "\t\tshop.OpenOnOffer(CashShort.Tab, plan.Key)\n\t\tshop.BuyOffer(plan.Key or \"\")\n\telseif"],
	achatsbloques => ['bloque', $B, 'if not started or not LIVE or purchasesOff() then', 'if not started or not LIVE or PURCHASES_OFF then'],
	montantpack => ['client', $B, 'Amount = Monetization.CashPackAmount(income or 0, product.Minutes),', 'Amount = Monetization.CashPackAmount(0, product.Minutes),'],
	cartedirecte => ['carte', $C, 'local plan = CashShort.Plan(missing, packs, context(), card ~= nil)', 'local plan = CashShort.Plan(missing, packs, context(), false)'],
	carteincomplete => ['carte', $C, 'or button(gui, "Card.MoreButton") == nil', ''],
	acheteautre => ['carte', $C, 'shop.BuyOffer(fresh.key, buy)', 'shop.BuyOffer("Cash10", buy)'],
	achetesansclic => ['carte', $C, "\t\tMotion.Open(card)", "\t\tMotion.Open(card)\n\t\tshop.BuyOffer(plan.Key, nil)"],
	plus => ['carte', $C, "shop.OpenOnOffer(CashShort.Tab, if fresh.key ~= \"\" then fresh.key else nil)", "shop.BuyOffer(fresh.key, buy)"],
	ferme => ['carte', $C, "\tMotion.Activated(button(gui, \"Card.CloseButton\") :: GuiButton):Connect(function()\n\t\tcloseCard(gui)\n\tend)", "\tMotion.Activated(button(gui, \"Card.CloseButton\") :: GuiButton):Connect(function() end)"],
	textes => ['carte', $C, 'string.format(TEXT.Missing, Format.money(missing))', 'string.format(TEXT.Missing, Format.money(missing * 2))'],
	prixconfig => ['carte', $B, 'or (if PRICE_STRICT then nil else product.Price),', 'or product.Price,'],
	prixarrive => ['carte', $C, "\t\t\tsetText(card, \"Card.BuyButton.Price\", priceText(shop, key))\n\t\tend)", "\t\tend)"],
	cartereste => ['carte', $C, "\t\t\tcloseCard(card) -- carte encore ouverte", "\t\t\tlocal _ = card -- carte encore ouverte"],
	fenetre => ['carte', 'shared/Config/UiMotion.luau', "\t\t\t\"UI_CashOffer\", -- Cantin 24/12", "\t\t\t-- Cantin 24/12"],
);
if ($nom eq 'liste') { print join("\n", sort keys %m), "\n"; exit 0; }
my $e = $m{$nom} or die "mutant inconnu : $nom\n";
if (!defined $src) { print $e->[0], "\n"; exit 0; }
my (undef, $f, $a, $b) = @$e;
open(my $h, '<:raw', "$src/$f") or die "$f : $!\n"; local $/; my $s = <$h>; close $h;
$s =~ s/\r\n/\n/g;
my $n = () = $s =~ /\Q$a\E/g;
if ($n != 1) { print STDERR "$nom : $n occurrence(s) dans $f\n"; exit 1; }
$s =~ s/\Q$a\E/$b/;
open($h, '>:raw', "$src/$f") or die; print $h $s; close $h;
