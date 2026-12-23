# Zones 8 à 12 préparées, éteintes (Cantin 22/12, c9b30175) : leurs modèles sont tolérés par le ContractChecker comme ceux des zones 3 à 7 ;
# tout autre nom ajouté, ou celui d'un objet du catalogue actif, reste refusé.
if (s/string\.match\(name, "\^ITM_Z\[3-7\]_"\) ([~=]=) nil/(string.match(name, "^ITM_Z[3-9]_") or string.match(name, "^ITM_Z1[0-2]_")) $1 nil/g) { open(my $o, ">>", $ENV{PATCH_OK}); }
# L-1027 (Clément, 23/12) : l'ambre au moustique devient « Stone Phone » ; même Id, rareté et rang.
s/"Z4_AmbreMoustique", "Amber Mosquito"/"Z4_AmbreMoustique", "Stone Phone"/;
