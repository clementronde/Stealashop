# Mutants du banc caisse5, sur une copie de src : perl mutant.pl <n> <src copié>. Sortie 1 si le remplacement est introuvable.
use strict; use warnings;
my ($n, $src) = @ARGV;
my $mon = "shared/Config/Monetization.luau";
my $itm = "shared/Config/Items.luau";
my %m = (
	1 => [$mon, 'then { 60, 25, 10, 4, 1 }', 'then { 60, 10, 25, 4, 1 }'],                     # chance décalée d'une case
	2 => [$mon, qq(\t\t\tthen {\n\t\t\t\t"Exclusive_DiscoBall",\n\t\t\t\t"Exclusive_GoldenGramophone",), qq(\t\t\tthen {\n\t\t\t\t"Exclusive_DiscoBall",\n\t\t\t\t"Exclusive_GoldenRocket",)], # fusée encore tirable
	3 => [$mon, 'then { 60, 25, 10, 4, 1 }', 'then { 60, 25, 10, 4, 0.5, 0.5 }'],               # listes de longueurs différentes
	4 => [$itm, 'if CRATE_FIVE then "Legendary" else "Epic"', '"Epic"'],                       # Gramophone resté Épique
	5 => [$itm, qq(\t{ Id = "Exclusive_GoldenRocket", Name = "Golden Rocket", Rarity = "Legendary" },\n), ''], # ligne de la fusée supprimée
	6 => ["client/Controllers/RobuxShopController.luau", 'for index = #odds + 1, 6 do', 'for index = #odds + 1, 0 do'], # Odd_6 laissée à la boutique
	7 => ["client/Controllers/ExclusiveShowcaseController.luau", 'if #CRATE.Odds < 6 then', 'if #CRATE.Odds < 0 then'], # Odd_6 laissée au hub
	8 => [$mon, 'else { 30, 30, 25, 10, 4, 1 }', 'else { 60, 25, 10, 4, 1, 0 }'],               # coupé : plus la caisse d'avant
	9 => [$mon, 'ExclusiveCrateFiveDev == true and ProductIds.IsDev == true)', 'ExclusiveCrateFiveDev == true)'], # …Dev allumé en PROD
	10 => [$itm, 'ExclusiveCrateFiveDev == true and ProductIds.IsDev == true)', 'ExclusiveCrateFiveDev == true)'],
	11 => [$itm, 'if CRATE_FIVE then "Legendary" else "Epic"', '"Legendary"'],                 # coupé : Gramophone déjà Légendaire
	12 => ["server/Services/MonetizationService.luau", 'table.insert(got, drawCrate(luckOdds))', 'table.insert(got, drawCrate(nil))'], # tirage qui ignore les chances montrées
	13 => ["server/Services/MonetizationService.luau", 'crateOdds(table.find(CRATE.Items, id) or 0)', 'crateOdds(1)'], # cote gardée d'une autre case
);
my $spec = $m{$n} or die "mutant $n inconnu\n";
my ($file, $from, $to) = @$spec;
open(my $in, '<:raw', "$src/$file") or die "$file : $!\n";
local $/; my $text = <$in>; close $in;
$text =~ s/\r\n/\n/g;
my $at = index($text, $from);
if ($at < 0) { print STDERR "mutant $n : introuvable dans $file\n"; exit 1 }
substr($text, $at, length $from) = $to;
open(my $out, '>:raw', "$src/$file") or die "$file : $!\n";
print $out $text; close $out;
