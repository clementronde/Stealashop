# Pose le mutant <nom> dans la copie de src <dossier> ; code 1 si la ligne visée n'existe pas (exactement une fois).
use strict; use warnings;
my ($nom, $src) = @ARGV;
my $c = 'client/Controllers/'; my $M = "${c}UI/Motion.luau"; my $A = "${c}UI/Appear.luau"; my $F = "${c}UiFeelController.luau";
my $S = "${c}Escape/SecuredBanner.luau"; my $G = "${c}GainController.luau"; my $T = "${c}TheftAlertController.luau";
my %m = (
	sursaut => [$M, "\t\tscale.Parent = object\n\t\tcenterScale(object, scale) -- L-1025\n", "\t\tscale.Parent = object\n", 2],
	fenetre => [$M, "\tcenterScale(target, scale) -- L-1025\n", ""],
	rendu => [$M, "\t\tcurrent.scale:Destroy()\n\t\tcenterOff(object, current.scale) -- L-1025\n", "\t\tcurrent.scale:Destroy()\n", 2],
	fenetrerendue => [$M, "\t\tscale:Destroy()\n\t\tcenterOff(target, scale) -- L-1025\n", "\t\tscale:Destroy()\n"],
	texte => [$M, "return if low then half else 1 - half", "return 0.5"],
	contrainte => [$M, "measured = measured or object:FindFirstChildOfClass(class) ~= nil", "measured = false"],
	echelle => [$M, "\tlocal value = scale.Scale\n\tscale.Scale = 1\n", "\tlocal value = scale.Scale\n"],
	taille => [$M, "\t\t\tif fresh then\n", "\t\t\tif false then\n"],
	liste => [$M, "if centered(object, own) or laidOut(object) or", "if centered(object, own) or"],
	perdu => [$M, "\tif owner == nil or owner.Parent == object then\n", "\tif true then\n"],
	apparition => [$A, "\tif scale and centerOn then\n", "\tif false then\n"],
	sortie => [$A, "\tif centerOn then\n\t\tcenterOn(object, scale)", "\tif false then\n\t\tcenterOn(object, scale)"],
	run => [$F, "\tMotion.Center(object, scale) -- L-1025 : grossit et bat autour de son centre\n", ""],
	runrendu => [$F, "\t\tMotion.Uncenter(state.object, scale)\n", ""],
	banniere => [$F, "\tMotion.Center(object, scale) -- L-1025\n", ""],
	securise => [$S, "\tMotion.Center(object, made) -- L-1025 : grossit autour de son centre\n", ""],
	# 24/12 (1f8c680e, Cantin : jamais deux cartes l'une sur l'autre en haut de l'écran) : la chute va vers `target` (placeOf), plus `current.rest`.
	chute => [$S, "{ Position = Motion.Placed(banner, target) }", "{ Position = target }"],
	gain => [$G, "\t\tMotion.Center(row, scale) -- L-1025\n", "", 2],
	compteur => [$G, "\tMotion.Center(pop, scale) -- L-1025 : autour du milieu du texte (sa case est bien plus large), une fois à l'écran\n", ""],
	dessin => [$M, "\tif pivot then\n\t\treturn pivot\n\tend\n", ""],
	content => [$G, "\t\t\trow = Motion.Inner(row)", "\t\t\tlocal _ = Motion.Inner(row)"],
	icone => [$G, "Find.path(refs.row, BILL.IconPop.Name)", "(refs.row.Parent :: any):FindFirstChild(BILL.IconPop.Name)"],
	voleur => [$T, "\twant = Motion.Placed(banner, want)\n", ""],
);
if ($nom eq 'liste_des_noms') { print join("\n", sort keys %m), "\n"; exit 0 }
my $r = $m{$nom} or exit 1;
my ($file, $from, $to, $times) = @$r; $times ||= 1;
open(my $in, '<:raw', "$src/$file") or exit 1; local $/; my $t = <$in>; close $in; $t =~ s/\r//g;
my $n = () = $t =~ /\Q$from\E/g; exit 1 if $n != $times;
$t =~ s/\Q$from\E/$to/g;
open(my $out, '>:raw', "$src/$file") or exit 1; print $out $t; close $out;
