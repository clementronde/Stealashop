# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si la ligne visée n'existe pas (exactement une fois).
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $C = 'client/Controllers/TheftScreensController.luau'; my $V = 'client/Controllers/UI/PlayerView.luau'; my $W = 'client/Controllers/WantedController.luau';
my $T = 'shared/TheftScreens.luau'; my $U = 'client/Controllers/UiFeelController.luau'; my $R = 'server/Services/RevengeService.luau'; my $S = 'server/Services/WantedService.luau';
my %m = (
	duree => [$C, 'local REVENGE_TIME = 12', 'local REVENGE_TIME = 9'],
	attente => [$C, 'local CALM = 1', 'local CALM = 0'],
	achatferme => [$C, "	if isClosed(card) then\n		local notify", "	if false then\n		local notify"],
	bouton => [$C, 'if isClosed(card) then CLOSED_TEXT else', 'if false then CLOSED_TEXT else'],
	ombre => [$C, '{ name, `F2R_Shadow_{name}` }', '{ name }'],
	ordre => [$C, 'card.Income > offers[best].Income', 'card.Income < offers[best].Income'],
	tuto => [$C, 'if inTutorial() or Items.ById', 'if Items.ById'],
	range => [$C, '(#wins > 0 or busy(current.Gui))', 'false'],
	comptearrete => [$C, '	if card then
		if now - card.PhaseAt', '	if card and false then
		if now - card.PhaseAt'],
	doubledemande => [$C, 'or card.Gone or pending(current) ~= nil then', 'or card.Gone then'],
	barre => [$C, 'if left < inset.Min.X + gap or', 'if'],
	message => [$C, 'setHold(true)', 'setHold(false)'],
	carte => [$C, 'part.Visible = false', 'part.Visible = true'],
	carterendue => [$C, 'part.Visible = visible', 'part.Visible = false'],
	masque => [$C, 'HudMask.Pop(MASK_KEY)
		TopSlot', 'TopSlot'],
	wantedcache => [$C, 'then { "UI_Wanted" } else {}', 'then {} else {}'],
	crochet => [$U, '(win ~= nil and win.CoverEscape(screen, itemId, secured)) or playBanner', 'playBanner'],
	scripts => [$V, '"LuaSourceContainer", ', ''],
	portrait => [$V, 'if not shown then
			task.spawn', 'if false then
			task.spawn'],
	large => [$W, 'if entry.Holding then "Wide" else "Normal"', '"Normal"'],
	plus => [$W, 'more.Visible = hidden > 0', 'more.Visible = false'],
	porteur => [$W, 'return a.Holding
', 'return b.Holding
'],
	envoi => [$R, '		TheftScreens.SendClosedOffer(thief, victim, entry, income)', '		--'],
	exclusif => [$T, 'if (def :: any).Exclusive == true or table.find(Monetization.Crate.Items, entry.Id) ~= nil then', 'if false then'],
	prix => [$T, 'offer.Price,', 'offer.Price + 1,'],
	objetporte => [$S, 'holding, TheftScreens.Carried(PvPService.GetTheft(intruder), owner))', 'holding)'],
	dessous => [$W, 'bottom - gui.AbsolutePosition.Y + ALERT_GAP', '0'],
	milieu => [$W, 'waiting = y + list.AbsoluteSize.Y > height / 2', 'waiting = y + list.AbsoluteSize.Y > height'],
	ouverture => [$W, 'if factor < 0.5 then -1 else', 'if false then -1 else'],
	prod => [$T, 'ProductIds.IsDev ~= true or ', ''],
);
if ($nom eq 'liste') { print join(' ', sort keys %m), "\n"; exit 0; }
my $c = $m{$nom} or die "mutant inconnu : $nom\n";
my ($f, $from, $to) = @$c; my $p = "$src/$f";
open(my $h, '<:raw', $p) or die "$p : $!\n"; local $/; my $t = <$h>; close $h; $t =~ s/\r\n/\n/g;
my $n = () = $t =~ /\Q$from\E/g; exit 1 if $n != 1;
$t =~ s/\Q$from\E/$to/; open($h, '>:raw', $p) or die; print $h $t; close $h;
