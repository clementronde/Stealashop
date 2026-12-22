# Chase.V3.HoldDistance : 24 → 13 studs avec la map courte (807a9322, L-873, 13/12 ; Config/Chase, fin du fichier). Les autres nombres inchangés.
if (s/V3\.HoldDistance == 24 and V3\.HoldSeconds == 0\.5/V3.HoldDistance == 13 and V3.HoldSeconds == 0.5/) { s/0 Chase\.V3 : HoldDistance 24,/0 Chase.V3 : HoldDistance 13 (map courte, L-873),/; open(my $o, ">>", $ENV{PATCH_OK}); }
