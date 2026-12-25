# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si le texte visé n'y est pas exactement une fois.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $R = 'shared/CashShort.luau'; my $C = 'client/Controllers/CashShortController.luau'; my $B = 'client/Controllers/RobuxShopController.luau';
my $S = 'server/Services/ShopService.luau'; my $T = 'server/Services/SkillTreeService.luau'; my $G = 'server/Services/GearService.luau'; my $K = 'client/Controllers/UI/PackShop.luau';
# nom => [partie du banc qui doit rougir, fichier, avant, après]
# Pas de mutant « jeu TEST » : la partie « ferme » tient par deux gardes (purchasesOff, et tous les Ids à 0), une seule retirée reste verte.
my %m = (
	envoiboutique => ['serveur', $S, "\tCashShort.Refuse(player, price, itemName, nil, icon)\n", ""],
	envoicompetence => ['serveur', $T, "\t\tCashShort.Refuse(player, price, skill.DisplayName, nil, skill.Icon)\n", ""],
	envoiequipement => ['serveur', $G, "\t\tCashShort.Refuse(player, gear.Price, gear.DisplayName, nil, gear.Model)\n", ""],
	nom => ['serveur', $S, 'notEnoughCash(player, cost, upgrade.DisplayName, upgrade.Id)', 'notEnoughCash(player, cost, upgrade.Id, upgrade.Id)'],
	reussi => ['serveur', $S, "\temitPurchase(player, \"Upgrade\", upgrade.Id, cost, newLevel)", "\tCashShort.Refuse(player, cost * 2, upgrade.DisplayName)\n\temitPurchase(player, \"Upgrade\", upgrade.Id, cost, newLevel)"],
	autrerefus => ['serveur', $S, "\t\tnotify(player, MESSAGES.FarFromWeaponShop, \"Warning\")", "\t\tnotEnoughCash(player, toolPrice(tool), tool.DisplayName, tool.Id)"],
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
	aucun => ['regle', $R, "\t\tif #enough == 0 then\n\t\t\treturn { Mode = \"None\", Why = \"NoPack\" }\n\t\tend\n", ""],
	suffit => ['regle', $R, "\t\tif pack.Amount >= missing then\n\t\t\ttable.insert(enough", "\t\tif pack.Amount > missing then\n\t\t\ttable.insert(enough"],
	ordre => ['regle', $R, 'return a.Amount < b.Amount', 'return a.Amount > b.Amount'],
	image => ['regle', $R, 'Fire(player, missing, itemName, icon)', 'Fire(player, missing, itemName)'],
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
	montantpack => ['client', $B, 'Amount = amount,', 'Amount = 6000,'],
	cartedirecte => ['carte', $C, 'context(), PackShop.Has("Cash"))', 'context(), false)'],
	carteincomplete => ['carte', $K, 'return gui ~= nil and #layoutsOf(gui) == LAYOUTS', 'return gui ~= nil'],
	croix => ['carte', $K, ' and buttonOf(frame, "CloseButton") ~= nil then', ' then'],
	troppetit => ['carte', $K, 'fits = fits and packOf(packs, key) ~= nil', 'fits = true or #packs > 0'],
	acheteautre => ['carte', $K, 'shop.BuyOffer(key, buy)', 'shop.BuyOffer("Cash10", buy)'],
	achetesansclic => ['carte', $K, "\tMotion.Show(frame)\n", "\tMotion.Show(frame)\n\trobuxShop().BuyOffer(layout.keys[1], nil)\n"],
	deuxclics => ['carte', $K, "\t\t\t\tif open == nil or open.layout.frame ~= frame then\n\t\t\t\t\treturn -- déjà fermée : un second clic n'achète rien\n\t\t\t\tend\n", ""],
	ferme => ['carte', $K, ':: GuiButton):Connect(closeNow)', ':: GuiButton):Connect(function() end)'],
	textes => ['carte', $C, 'string.format(TEXT.Need, Format.money(missing))', 'string.format(TEXT.Need, Format.money(missing * 2))'],
	imageavant => ['carte', $K, '(image :: ImageLabel).Image = offer.Image', 'if offer.Image ~= "" then (image :: ImageLabel).Image = offer.Image end'],
	centre => ['carte', $K, "\t\t\t\t\tcenterHeader(frame)\n", ""],
	occupe => ['carte', $K, 'elseif offer.Busy() or not', 'elseif not'],
	uneseule => ['carte', $K, 'if open ~= nil and open.gui ~= gui then', 'if false then'],
	prixconfig => ['carte', $B, 'or (if PRICE_STRICT then nil else product.Price),', 'or product.Price,'],
	prixarrive => ['carte', $K, 'offer.Busy() or not writePacks(kind, layout, cards, offer.Missing) then', 'offer.Busy() then'],
	suffitplus => ['carte', $K, 'if pack == nil or pack.Amount < missing then', 'if pack == nil then'],
	fenetre => ['carte', 'shared/Config/UiMotion.luau', "\t\t\t\"UI_CashShop\", -- L-1039", "\t\t\t-- L-1039"],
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
