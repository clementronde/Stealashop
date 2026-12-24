# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si le texte visé n'y est pas exactement une fois. Sans dossier : sa partie.
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $F = 'server/Services/Telemetry/Friction.luau'; my $T = 'server/Services/TelemetryService.luau'; my $Q = 'server/Services/Telemetry/Quit.luau';
my $C = 'client/Controllers/FrictionController.luau'; my $O = 'shared/Config/Telemetry.luau';
my $ligne = 'pcall(function() (require(Shared.Friction) :: any).Blocked(player, ';
# nom => [partie du banc qui doit rougir (« + » : passes coupées et comparaison comprises), fichier, avant, après]
my %m = (
	# refus : accroches
	argent => ['boutique', 'shared/CashShort.luau', '.Blocked(player, "Cash")', '.Blocked(player, "Rien")'],
	argentoffre => ['sansoffre', 'shared/CashShort.luau', "\tpcall(function() (require(script.Parent.Friction) :: any).Blocked(player, \"Cash\") end)", "\tif not CashShort.On() then return end\n\tpcall(function() (require(script.Parent.Friction) :: any).Blocked(player, \"Cash\") end)"],
	momentoffre => ['sansoffre', 'shared/MomentOffer.luau', "\tpcall(function() (require(script.Parent.Friction) :: any).Blocked(player, moment, zone) end)", "\tif not MomentOffer.On(moment) then return end\n\tpcall(function() (require(script.Parent.Friction) :: any).Blocked(player, moment, zone) end)"],
	moment => ['boutique', 'shared/MomentOffer.luau', '.Blocked(player, moment, zone)', '.Blocked(player, "Rien", zone)'],
	sacouvrir => ['couloir', 'server/Services/StoreHeistService.luau', $ligne . '"BagFull") end)', 'pcall(function() end)'],
	sacramasser => ['couloir', 'server/Services/CarryService.luau', $ligne . '"BagFull") end)', 'pcall(function() end)'],
	sacranger => ['couloir', $F, "\tif reason == \"InventoryFull\" then", "\tif false then"],
	verrou => ['verrou', 'server/Services/SkillTreeService.luau', $ligne . '"Lock") end)', 'pcall(function() end)'],
	# refus : règles
	cadence => ['boutique', $F, '(before ~= nil and t - before < d.Settings.BlockedEvery)', '(before == math.huge)'],
	cadencetrop => ['boutique', $O, 'BlockedEvery = 60,', 'BlockedEvery = 90,'],
	parraison => ['boutique', $F, 'local before = st.refusedAt[name]', 'local _, before = next(st.refusedAt)'],
	parjoueur => ['boutique', $F, 'local existing = states[player]', 'local _, existing = next(states)'],
	compte => ['boutique', $F, 'cohort(d, peek), count)', 'cohort(d, peek), 1)'],
	comptegarde => ['boutique', $F, "\tst.refused[name] = 0\n", ''],
	raisoninconnue => ['heure', $F, "\tif name == nil then\n\t\treturn\n\tend\n\tif reason == \"Weapon\"", "\tif name == nil then\n\t\tname = \"Joueur\"\n\tend\n\tif reason == \"Weapon\""],
	force => ['boutique', $F, 'if (levels(d, player, zone)) == "Green" then', 'if false then'],
	blocagepasabandon => ['boutique', $F, "\t\tst.window = nil\n\tend\n\tlocal t = os.clock()\n\tst.blocked", "\tend\n\tlocal t = os.clock()\n\tst.blocked"],
	vitesse => ['couloir', $F, "\tif speed ~= \"Green\" then", "\tif true then"],
	vitessejamais => ['couloir', $F, "\tif speed ~= \"Green\" then", "\tif false then"],
	nuit => ['regles', $F, "\tif d == nil or night then", "\tif d == nil then"],
	plafond => ['boutique', $F, 'if st.minuteCount >= d.Settings.PerMinute then', 'if false then'],
	plafondminute => ['boutique', $F, 'if t - st.minuteAt >= 60 then', 'if st.minuteAt == 0 then'],
	cohorte => ['boutique', $F, 'if peek.New then "New" else "Back"', '"New"'],
	zone => ['boutique', $F, 'd.Field("Zone", zone or peek.Zone), cohort(d, peek), count', 'd.Field("Zone", peek.Zone + 1), cohort(d, peek), count'],
	# abandons
	vitrine => ['boutique', $F, 'if window ~= nil and t - window.last >= settings.WindowIdle then', 'if false then'],
	vitrinetot => ['boutique', $O, 'WindowIdle = 10,', 'WindowIdle = 9,'],
	vitrinecassee => ['boutique', $F, "\t\tif st.window ~= nil and st.window.id == info.WindowId then", "\t\tif false then"],
	vitrineduree => ['boutique', $F, 'window.zone, window.last - window.first', 'window.zone, t - window.first'],
	tapis => ['boutique', $F, 't - since < d.Settings.TreadmillMin', 't - since < 2'],
	tapislong => ['boutique', $F, 't - since < d.Settings.TreadmillMin', 'true'],
	tapistuto => ['regles', $F, ' and not peek.Tuto then', ' then'],
	fenetre => ['boutique', $F, 'elseif value ~= nil and value < d.Settings.ScreenMin then', 'elseif value ~= nil then'],
	fenetreinconnue => ['boutique', $F, 'if screen ~= nil and screens[screen] then', 'if screen ~= nil then'],
	coup => ['couloir', $F, 'Bat = "LootBat", ', ''],
	mort => ['couloir', $F, 'Died = "LootDied"', ''],
	capture => ['couloir', $F, 'Caught = "LootCaught", ', ''],
	objetrange => ['couloir', $F, 'if result == "Consumed" or type(payload)', 'if type(payload)', "\telseif LOOT[reason] ~= nil then\n\t\tgaveUp(d, player, st, peek, LOOT[reason],", "\telse\n\t\tgaveUp(d, player, st, peek, LOOT[reason] or \"LootDied\","],
	portage => ['boutique', $F, 'payload.Zone, t - since)', 'payload.Zone, 0)'],
	# perdu
	perdutot => ['boutique', $O, 'LostAfter = 30,', 'LostAfter = 20,'],
	perdutard => ['boutique', $O, 'LostAfter = 30,', 'LostAfter = 40,'],
	perduunefois => ['boutique', $F, "\t\t\tst.lostFor = peek.ActionAt\n", ''],
	perduporte => ['boutique', $F, 'if peek.Carrying or isChased(d, player) then', 'if isChased(d, player) then'],
	perdupoursuivi => ['boutique', $F, 'if peek.Carrying or isChased(d, player) then', 'if peek.Carrying then'],
	perduchargement => ['boutique', $F, "\tif st.ready ~= nil and st.lostFor ~= peek.ActionAt then", "\tif st.lostFor ~= peek.ActionAt then", 'peek.ActionAt, st.busyAt, st.ready :: number)', 'peek.ActionAt, st.busyAt, st.ready or 0)'],
	perduutile => ['boutique', $T, "\tif Friction and not PASSIVE[key] then", "\tif false then"],
	perdupassif => ['regles', $T, "\tif Friction and not PASSIVE[key] then", "\tif Friction then"],
	perduetape => ['regles', $F, 'd.Field("Phase", peek.Phase)', 'd.Field("Phase", "PostTuto")'],
	# menu
	menureste => ['boutique', $O, 'MenuStay = 60,', 'MenuStay = 50,'],
	menuparti => ['boutique', $F, "\tif st.menuAt ~= nil then\n\t\tsend", "\tif false then\n\t\tsend"],
	menuaction => ['boutique', $F, "\t\tst.menuAction = peek.LastAction\n", ''],
	# départ
	departzone => ['boutique', $F, 'send(d, player, "LeaveSpot", d.Field("Zone", peek.Zone)', 'send(d, player, "LeaveSpot", d.Field("Zone", 0)'],
	departraison => ['boutique', $F, 't - st.blockedAt <= settings.BlockedWindow', 'true'],
	departraisonjamais => ['boutique', $F, "\tst.blocked, st.blockedAt = name, t\n", ''],
	departvols => ['verrou', $F, "\t\t\tst.robbed += 1\n", ''],
	departvolrate => ['regles', $F, "\tif result ~= \"Stolen\" then\n\t\treturn\n\tend\n\tlocal d, st, peek = live(thief)", "\tlocal d, st, peek = live(thief)"],
	departunefois => ['regles', $F, "\tst.ended = true\n", ''],
	fermeture => ['regles', $F, 'if shutdown == true or (ok and closing == true) then', 'if false then'],
	images => ['boutique', $F, "\t\tst.fps = value\n", ''],
	ping => ['boutique', $F, 'then ping * 1000 else nil', 'then ping else nil'],
	duree => ['boutique', $F, 'group, whole(t - peek.Started))', 'group, 0)'],
	# première partie
	nouveaux => ['regles', $F, 'if peek.New and not st.steps[name] then', 'if not st.steps[name] then', 'if peek.New and not st.steps[name] and tutoDone', 'if not st.steps[name] and tutoDone'],
	etapeunefois => ['regles', $F, "\t\tst.steps[name] = true\n", ''],
	aprestuto => ['regles', $F, 'and tutoDone(dataOf(d, player)) then', 'then'],
	deuxieme => ['regles', $F, 'heistsOf(d, player) >= 2 then', 'heistsOf(d, player) >= 1 then'],
	deuxiemebraquage => ['regles', $F, 'st.steps.Heist2 and heistsOf(d, player) >= 1', 'st.steps.Heist2 and heistsOf(d, player) >= 3'],
	durees => ['regles', $O, 'Minutes = { 5, 10, 20, 30 },', 'Minutes = { 5, 10, 30 },'],
	nuitvue => ['regles', $F, "\t\t\t\tif night then", "\t\t\t\tif true then"],
	# erreur d'envoi, interrupteur, mesures d'avant
	panne => ['boutique', $T, 'local ok, err = pcall(call :: any) -- :: any : sans lui', 'local ok, err = true, call() -- :: any : sans lui'],
	coupe => ['boutique+', $T, "\treturn Features.FrictionMeasures == true or (Features.FrictionMeasuresDev == true and ProductIds.IsDev == true)", "\treturn true"],
	avant => ['boutique+', $Q, "\tlocal st = states[player]\n\tif st == nil then\n\t\treturn nil\n\tend\n\treturn {", "\tlocal st = states[player]\n\tif st == nil then\n\t\treturn nil\n\tend\n\tnote(player, \"Idle\")\n\treturn {"],
	# client
	clientmenu => ['client', $C, "\t\tfire(\"Menu\")\n", ''],
	clientfenetre => ['client', $C, 'if seconds < SETTINGS.ScreenMin then', 'if true then'],
	clientouverte => ['client', $C, "\t\t\tfire(\"Open\")\n", ''],
	clientrecree => ['client', $C, "\tplayerGui.ChildAdded:Connect(watchScreen)\n", ''],
	clientchargement => ['client', $C, 'if playerGui:FindFirstChild(LOADING_SCREEN) then', 'if false then'],
	clientminute => ['client', $O, 'FpsEvery = 60,', 'FpsEvery = 30,'],
	clientpremiere => ['client', $O, 'FpsFirst = 15,', 'FpsFirst = 5,'],
	clientimage => ['client', $C, 'task.wait(SETTINGS.FpsSample)', 'task.wait()'],
	clientcoupe => ['client+', $C, 'if not LiveFeatures.On("FrictionMeasures") or Telemetry.Enabled ~= true then', 'if Telemetry.Enabled ~= true then'],
	# budget
	budget => ['heure', $O, 'PerMinute = 6,', 'PerMinute = 8,'],
);
if ($nom eq 'liste') { print join("\n", sort keys %m), "\n"; exit 0; }
my $e = $m{$nom} or die "mutant inconnu : $nom\n";
if (!defined $src) { print $e->[0], "\n"; exit 0; }
my (undef, $f, @paires) = @$e;
open(my $h, '<:raw', "$src/$f") or die "$f : $!\n"; local $/; my $s = <$h>; close $h;
$s =~ s/\r\n/\n/g;
while (my ($a, $b) = splice(@paires, 0, 2)) {
	my $n = () = $s =~ /\Q$a\E/g;
	if ($n != 1) { print STDERR "$nom : $n occurrence(s) dans $f\n"; exit 1; }
	$s =~ s/\Q$a\E/$b/;
}
open($h, '>:raw', "$src/$f") or die; print $h $s; close $h;
