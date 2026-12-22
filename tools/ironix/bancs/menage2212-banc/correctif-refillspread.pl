#!/usr/bin/env perl
# Lot menage-2212, point 1 : retrait de NightRefillSpread dans StoreHeistService.luau (entrée standard → sortie standard).
# Chaque texte « avant » doit se trouver une seule fois, sinon arrêt sans rien écrire. Fins de ligne gardées.
use strict; use warnings;
binmode STDIN; binmode STDOUT;
local $/; my $t = <STDIN>; my $crlf = $t =~ s/\r\n/\n/g;
my @c = (
["--   - Features.NightRefillSpread / NightRefillSpreadDev : à la tombée de la nuit (RefillAll étalé), les magasins sont
--     remplis sur A595.RefillSpreadTime s au lieu d'un par image : environ 7 000 instances retirées et créées sur une
--     quarantaine d'images au lieu d'une douzaine (pire image du jeu, L-563 point 2).
", ""],
["-- Motion (Shared/ClientMotion ou nil),
-- RefillSpread, et RefillSpreadTime (V0 proposé : moins que Config/Unbox.NightBoxGroupDelay, 1 s, pour garder une seule
-- annonce des colis de nuit).
StoreHeistService.A595 = (function(): { Motion: any, RefillSpread: boolean, RefillSpreadTime: number }
", "-- Motion (Shared/ClientMotion ou nil).
StoreHeistService.A595 = (function(): { Motion: any }
"],
["		RefillSpread = f.NightRefillSpread == true or (f.NightRefillSpreadDev == true and isDev),
		RefillSpreadTime = 0.75,
", ""],
[" ; renvoie alors le nombre de magasins à remplir. a595 (NightRefillSpread) : étalés sur A595.RefillSpreadTime s.
", " ; renvoie alors le nombre de magasins à remplir.
"],
["		-- a595 (NightRefillSpread) : magasins étalés sur A595.RefillSpreadTime s (au moins une image entre deux).
		local gap = if StoreHeistService.A595.RefillSpread and #list > 1 then StoreHeistService.A595.RefillSpreadTime / (#list - 1) else 0
		-- T-506 : n° i à (i − ½) cases de window / n ; l'annonce de nuit tenue jusqu'à la fin (noteNightBoxes).
		local offset = 0
", "		-- T-506 : n° i à (i − ½) cases de window / n ; l'annonce de nuit tenue jusqu'à la fin (noteNightBoxes).
		local gap, offset = 0, 0
"],
);
for my $p (@c) { s/\r//g for @$p } # copie de travail en CRLF
my $n = 0;
for my $p (@c) { $n++; my @m = $t =~ /\Q$p->[0]\E/g; die "bloc $n : trouvé ".scalar(@m)." fois (attendu 1)\n" unless @m == 1; $t =~ s/\Q$p->[0]\E/$p->[1]/; }
$t =~ s/\n/\r\n/g if $crlf; print $t;
