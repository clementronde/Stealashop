# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si la ligne visée n'existe pas (exactement une fois).
use strict; use warnings;
my ($nom, $src) = @ARGV;
my %m = (
	mauvaisvol => ['RevengeBuy:Fire(card.Id)', 'RevengeBuy:Fire(current.Cards[1].Id)'], # toujours le vol du panneau
	place => ['connect(Find.path(row, "Hit_GetBack") :: GuiButton, index + 1)', 'connect(Find.path(row, "Hit_GetBack") :: GuiButton, 1)'],
	achatunique => ['or card.Gone or pending(current) ~= nil then', 'or card.Gone then'], # deux achats à la fois
	fini => ['or card.Gone or pending(current)', 'or pending(current)'], # une offre finie se redemande
	sourd => ['if os.clock() < (current.ReadyAt[place] or 0) then', 'if false then'],
	doigt => ['if now - current.TouchedAt < STILL then', 'if false then'],
	appui => ['button.GuiState == Enum.GuiState.Press', 'false'],
	pendant => ["	if card then\n		if now - card.PhaseAt", "	if card then\n		arrange(current, now)\n		if now - card.PhaseAt"],
	voleur => ['(thief ~= nil and each.UserId == thief)', 'false'],
	expire => ['if state ~= "Expired" and panel', 'if panel'],
	annule => ['	current.TouchedAt = os.clock()
', ''], # une ligne change juste après une annulation
	tropvite => ['if os.clock() - askedAt < BUY_GAP then', 'if false then'], # demande jetée par le serveur, boutons muets
	detruit => ['putBack(current, math.max(current.Left, MIN_LEFT), card or current.Cards[1])', ''],
	allumee => ['		band.Visible = false -- livrée', '		-- livrée'],
	duree => ['local LIST_TIME = 18', 'local LIST_TIME = 12'],
	noms => ['if not found:IsDescendantOf(band) then', 'if true then'],
	tri => ['cards[place - 1].Income < card.Income do', 'false do'],
	bande => ['if band and band:IsA("GuiObject") and band.Visible then', 'if false then'],
	largeur => ['if alone then UDim2.fromScale(1, 1) else rows[2].Size', 'rows[2].Size'],
	coupe => ['local band = if listOn then panel:FindFirstChild("Others") else nil
	if band == nil or', 'local band = panel:FindFirstChild("Others")
	if band == nil or'],
	gris => ['buying ~= nil and current.Cards[place] ~= buying', 'false'],
	rendu => ['(object :: any).Color = own', '(object :: any).Color = object.Color'],
	incomplete => ['not row:IsA("GuiObject") or button == nil or not button:IsA("GuiButton") then', 'not row:IsA("GuiObject") then'],
);
if ($nom eq 'liste') { print join(' ', sort keys %m), "\n"; exit 0; }
my $c = $m{$nom} or die "mutant inconnu : $nom\n";
my ($from, $to) = @$c; my $p = "$src/client/Controllers/TheftScreensController.luau";
open(my $h, '<:raw', $p) or die "$p : $!\n"; local $/; my $t = <$h>; close $h; $t =~ s/\r\n/\n/g;
$_ =~ s/\r\n/\n/g for $from, $to;
my $n = () = $t =~ /\Q$from\E/g; exit 1 if $n != 1;
$t =~ s/\Q$from\E/$to/; open($h, '>:raw', $p) or die; print $h $t; close $h;
