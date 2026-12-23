# Distance tenue par le vigile : 13 studs sur la map courte (L-873, Clément 13/12, ShortCorridor), 24 avant. Tout le reste du banc est joué à 13.
if (s/check\(V3\.HoldDistance == 24 and V3\.HoldSeconds == 0\.5 and V3\.ReturnGain == 1\.5 and V3\.ReturnSurplusFactor == 2\.5,(\s*)"0 Chase\.V3 : HoldDistance 24/check(V3.HoldDistance == 13 and V3.HoldSeconds == 0.5 and V3.ReturnGain == 1.5 and V3.ReturnSurplusFactor == 2.5,$1"0 Chase.V3 : HoldDistance 13/) { open(my $o, ">>", $ENV{PATCH_OK}); }
# Calculs à cette distance : portée à 32 studs/s de marche = 1,25 × max(13 ; 0,5 × 32) = 20 studs (30 avant) ; le vrai vigile de O1 part de
# 15 studs et non 25, pour être à portée.
if (/"K2 loi V3, portée de contact/) {
	s/check\(V3\.HoldDistance == 24 and (V3\.HoldSeconds == 0\.5 and V3\.ReturnGain == 1\.5 and V3\.AimLeadSeconds)/check(V3.HoldDistance == 13 and $1/ or die "close.pl : K2";
	s/inchangées \(HoldDistance 24,/inchangées (HoldDistance 13,/ or die "close.pl : K2 texte";
	s/near\(CloseS\.Range\(CCFG, 32\), 30, 1e-9\)/near(CloseS.Range(CCFG, 32), 20, 1e-9)/ or die "close.pl : R1";
	s/croisière : 30 studs à 32/croisière : 20 studs à 32/ or die "close.pl : R1 texte";
	s/anchor = function\(t\) return 25 \+ 30 \* t, 0 end/anchor = function(t) return 15 + 30 * t, 0 end/ or die "close.pl : O1";
}
