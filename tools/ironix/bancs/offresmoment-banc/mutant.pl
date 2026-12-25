# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si le texte visé n'y est pas exactement une fois.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $M = 'client/Controllers/MomentOfferController.luau'; my $U = 'client/Controllers/UnlockBannerController.luau'; my $H = 'client/Controllers/HelpInviteController.luau';
my $R = 'shared/UnlockBannerRules.luau'; my $S = 'shared/MomentOffer.luau'; my $A = 'shared/AutoOffer.luau'; my $G = 'client/Controllers/UI/OfferGate.luau';
my $C = 'client/Controllers/CashShortController.luau'; my $W = 'server/Services/WindowService.luau'; my $I = 'server/Services/InventoryService.luau'; my $D = 'shared/Config/MomentOffers.luau';
# nom => [partie du banc qui doit rougir, fichier, avant, après]
my %m = (
	# Speed, toutes les zones
	speedzones => ['dev', $H, 'zone ~= SPEED.Zone and not gate.Switch("SpeedOfferAllZones")', 'zone ~= SPEED.Zone'],
	speedcoupe => ['prod', $H, 'zone ~= SPEED.Zone and not gate.Switch("SpeedOfferAllZones")', 'false'],
	speedseuil => ['dev', $H, 'return speed ~= "Green" and HelpInviteController.SpeedPass() ~= nil', 'return HelpInviteController.SpeedPass() ~= nil'],
	speednuit => ['dev', $H, 'or speedOffered or night then', 'or speedOffered then'],
	# Speed, petite boutique (L-977 point 7, 25/12)
	packcoupe => ['prod', $H, 'gate == nil or not gate.Switch("SpeedPackOffer") or', 'gate == nil or'],
	packmanque => ['dev', $H, 'local missing = Zones[zone].SpeedRequired - (if type(shown) == "number" then shown else 0)', 'local missing = Zones[zone].SpeedRequired'],
	packconseil => ['dev', $H, 'return speed ~= "Green" and speedPacks(api, zone :: number) ~= nil', 'return speed ~= "Green"'],
	packzone => ['dev', $H, 'string.format(SPEED.PackTarget, zone)', 'string.format(SPEED.PackTarget, zone - 1)'],
	packplace => ['dev', $H, "\t\tgate.HideWhenClosed(SPEED_KEY, api.Screen(\"Speed\"))\n", "\t\tlocal _ = gate\n"],
	packlibre => ['dev', $H, 'return (cash ~= nil and cash.PlayerBusy() == true)', 'return cash == nil'],
	packfenetre => ['dev', $H, 'or windows.OtherWindow(localPlayer:FindFirstChildOfClass("PlayerGui"), api.Screen("Speed")) == true', 'or windows == nil'],
	packecran => ['dev', 'client/Controllers/UI/PackShop.luau', 'return gui ~= nil and #layoutsOf(gui) == LAYOUTS', 'return gui ~= nil'],
	speedunefois => ['dev', $H, "\t\t\t\tspeedOffered = true", "\t\t\t\tspeedOffered = false"],
	# serveur
	vitresansenvoi => ['serveur', $W, 'MomentOffer.Send(hitter, "Weapon", window.Zone)', 'local _ = hitter'],
	vitrezone => ['serveur', $W, 'MomentOffer.Send(hitter, "Weapon", window.Zone)', 'MomentOffer.Send(hitter, "Weapon", 1)'],
	vitreavant => ['serveur', $W, 'Net.Server.Notify:Fire(hitter, BREAK_TOO_SLOW, "Alert")', 'local _ = BREAK_TOO_SLOW'],
	pleinsansenvoi => ['serveur', $I, 'MomentOffer.Send(player, "Displays")', 'local _ = player'],
	coupeserveur => ['serveurprod', $S, "\tif not MomentOffer.On(moment) then\n\t\treturn\n\tend\n", ''],
	coupeclient => ['prod', $M, 'if waiting or not MomentOffer.On(moment) then', 'if waiting then'],
	interrupteurs => ['dev', $S, 'Weapon = "WeaponOfferOnFail", Displays = "DisplayOfferOnFull"', 'Weapon = "DisplayOfferOnFull", Displays = "WeaponOfferOnFail"'],
	# arme
	force => ['dev', $M, 'if strength ~= "Green" then UnlockBannerController.WeaponOffer() else nil', 'UnlockBannerController.WeaponOffer()'],
	meilleure => ['dev', $R, "\tif best == nil or best.Id ~= equipped then", "\tif best == nil then"],
	payable => ['dev', $R, 'return Rules.BestAffordable(list, owned, cash) or after', 'return after'],
	suivante => ['dev', $R, 'return Rules.BestAffordable(list, owned, cash) or after', 'return Rules.BestAffordable(list, owned, cash)'],
	ordre => ['dev', $R, 'entry.Price > 0 and entry.Order > best.Order then', 'entry.Price > 0 then'],
	tropcher => ['dev', $U, "\t\tnet.Client.BuyItem:Fire(c.id) -- 24/12", "\t\tlocal _ = c.id -- 24/12"],
	attendrefus => ['dev', $U, 'if immediate and moment ~= nil and number(CASH) < c.price then', 'if false then'],
	achatdirect => ['dev', $U, "\tmoment = asked\n\tshow(c)\n", "\tmoment = asked\n\tshow(c)\n\tnet.Client.BuyItem:Fire(c.id)\n"],
	# moments interdits
	tuto => ['dev', $M, 'if not CashShortController.PlayerBusy() then', 'if true then'],
	pendant => ['dev', $M, 'return not CashShortController.PlayerBusy() and ready()', 'return ready()'],
	chrono => ['dev', $C, 'if endsAt > now then', 'if false then'],
	chronocache => ['dev', $C, 'if heist.InHeist() == true then', 'if false then'],
	memeimage => ['dev', $C, "\t\tfor _, endsAt in heist.GetTimers() do\n\t\t\tif endsAt > now then\n\t\t\t\treturn true\n\t\t\tend\n\t\tend", "\t\tlocal _ = now\n\t\tif sibling(\"HudController\").IsHeistTimerShown() then\n\t\t\treturn true\n\t\tend"],
	# relecture du 24/12
	uneimage => ['dev', $M, "\ttask.wait() -- la fin du chrono", "\t-- la fin du chrono"],
	speedchrono => ['dev', $H, 'not gate.WaitTurn(SPEED_KEY, screen, free)', 'not gate.WaitTurn(SPEED_KEY, screen)'],
	speedreferme => ['dev', $H, 'or (shownKind == "SpeedOffer" and playerBusy())', ''],
	speedboutique => ['dev', $H, "\t\t\t\t\t(shop :: any).Leave()\n", ''],
	speedchronocoupe => ['prod', $H, 'if gate ~= nil and gate.Switch("SpeedOfferAllZones") then sibling("CashShortController")', 'if gate ~= nil then sibling("CashShortController")'],
	perimeclic => ['dev', $U, "\tif outdated(c) then\n", "\tif false then\n"],
	perimeecran => ['dev', $U, 'or gateBusy or outdated(current) or', 'or gateBusy or'],
	perimeniveau => ['dev', $U, "\tif level ~= shownLevel then\n\t\treturn true\n\telseif c.id == UPGRADE_ID then\n\t\treturn Formulas.UpgradeCost(c.id, level) ~= c.price\n\tend", "\tif c.id == UPGRADE_ID then\n\t\treturn false\n\tend"],
	perimeprix => ['dev', $U, 'return ShopFloor.StandCost(level, number(FLOOR_STANDS)) ~= c.price', 'return ShopFloor == nil'],
	perimeachete => ['dev', $U, 'if (not on or isBlocked) and not busy then', 'if not on or isBlocked then'],
	remonte => ['dev', $U, 'or (asked ~= nil and asked.Blocked())', ''],
	fenetre => ['dev', $G, 'if not OfferGate.Busy(if screen then screen() else nil) and', 'if'],
	carteduhaut => ['dev', $U, 'return not (b.onTreadmill or b.chased or b.carrying or b.tutorial) and not taken(v, b.carrying)', 'return not (b.onTreadmill or b.chased or b.carrying or b.tutorial)'],
	tour => ['dev', $G, 'and (ready == nil or ready()) and OfferGate.Turn(key) then', 'and (ready == nil or ready()) then'],
	troismin => ['dev', $A, 'ExtraStands = true, StarterPack = true', 'StarterPack = true'],
	abandon => ['dev', $A, 'AutoOffer.ContextWait = 20', 'AutoOffer.ContextWait = 60'],
	place => ['dev', $U, "\t\t\tOfferGate.Hide(if moment then moment.Key else OFFER_KEY)\n\t\tend\n\tend\n\tcurrent = nil\n\tmoment = nil\n\tif v == nil", "\t\t\tOfferGate.Hide(OFFER_KEY)\n\t\tend\n\tend\n\tcurrent = nil\n\tmoment = nil\n\tif v == nil"],
	delai => ['dev', $D, 'Delay = 1,', 'Delay = 0,'],
	# répétition
	unefois => ['dev', $M, 'offered[now.Item] = (offered[now.Item] or 0) + 1', 'offered[now.Item] = 0'],
	pararticle => ['dev', $M, 'Item = candidate.key,', 'Item = BANNER_KEY,'],
	pasvue => ['dev', $U, "\t\t\t\tasked.Missed()\n", "\t\t\t\tlocal _ = asked\n"],
	toujourspasvue => ['dev', $U, 'local missed = os.clock() < shownAt + ENTER + MISSED', 'local missed = true'],
	relu => ['dev', $M, 'if now ~= nil and now.Key == offer.Key and now.Show() then', 'if offer.Show() then now = offer'],
	# présentoirs
	horsboutique => ['dev', $M, 'elseif not UnlockBannerController.OnOwnPlot() then', 'elseif false then'],
	etage => ['dev', $M, 'if ShopFloor.IsFloorStep(level, stands) then MomentOffers.FloorName else MomentOffers.DisplayName', 'MomentOffers.DisplayName'],
	places => ['dev', $M, 'local cost = ShopFloor.StandCost(level, stands)', 'local cost = ShopFloor.StandCost(level, 0)'],
	titre => ['dev', $U, 'setText("Title", c.title or TITLES[c.kind] or "")', 'setText("Title", TITLES[c.kind] or "")'],
	imagetapis => ['dev', $U, 'return decalOf(c.icon) or "" -- jamais', 'return decalOf(c.icon) -- jamais'],
	valeurstapis => ['dev', $U, 'elseif c.kind == "Upgrade" and c.id == UPGRADE_ID then', 'elseif c.kind == "Upgrade" then'],
	niveau => ['dev', $U, 'local levelName = c.id .. LEVEL_SUFFIX', 'local levelName = LEVEL'],
	argentdabord => ['dev', $M, "\tif cost == nil then\n\t\treturn shopOffer()", "\tif shopOffer() ~= nil then\n\t\treturn shopOffer()\n\telseif cost == nil then\n\t\treturn shopOffer()"],
	# carte +4 Displays
	possedee => ['dev', $M, "\t\tand localPlayer:GetAttribute(\"Pass\" .. key) ~= true\n", ''],
	inconnue => ['dev', $M, "\t\tand localPlayer:GetAttribute(\"PassKnown\" .. key) == true\n", ''],
	utilisable => ['dev', $M, 'and (not gate.Gate or localPlayer:GetAttribute(gate.Attribute) == true)', ''],
	fermes => ['dev', $M, "\t\tand not Monetization.PurchasesBlocked()\n", ''],
	boutiquecoupee => ['dev', $M, 'return features.RobuxShop == true', 'return true'],
	sanscarte => ['dev', $M, 'and shop.Models.tab({ key = key, pass = pass, tab = MomentOffers.ShopTab }) ~= nil', ''],
	sanscible => ['boutique', $M, 'shop.OpenOnOffer(MomentOffers.ShopTab, MomentOffers.Pass)', 'shop.OpenOnOffer(MomentOffers.ShopTab)'],
	sansclic => ['boutique', $M, "\t\t\tlocal playerGui = localPlayer", "\t\t\tshop.BuyOffer(MomentOffers.Pass)\n\t\t\tlocal playerGui = localPlayer"],
	garde => ['dev', $M, 'OfferGate.HideWhenClosed(SHOP_KEY, gui)', 'OfferGate.Hide(SHOP_KEY)'],
	# bouton Robux facultatif
	robuxordinaire => ['dev', $U, 'if c ~= nil and moment ~= nil and c.kind == "Weapon" then', 'if c ~= nil and c.kind == "Weapon" then'],
	robuxferme => ['dev', $U, 'shown = button.Visible and label ~= nil and tonumber(label.Text) ~= nil', 'shown = button.Visible'],
	robuxcache => ['dev', $U, "\tbutton.Visible = shown\nend", "\tbutton.Visible = true\nend"],
	robuxsansclic => ['dev', $U, "\t\t\tapi.Apply(v.banner,", "\t\t\tapi.Prompt(c.id, false)\n\t\t\tapi.Apply(v.banner,"],
	robuxprix => ['dev', $U, 'api.OnPrice(refreshRobux)', 'local _ = refreshRobux'],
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
