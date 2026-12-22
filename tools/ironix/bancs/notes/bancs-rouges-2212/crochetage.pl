# Passe « dev » (LuckP3Dev) : plus de ×N tiré au hasard à l'ouverture (Cantin 18/12, Config/LuckP3) ; sans boost, la luck de départ est ×1.
# V2b et V3 du banc attendent déjà ×2 après une réussite (1 + 1).
if (s/(if MODE == "dev" then\n\tlocal base = )2\n/${1}1\n/) { open(my $o, ">>", $ENV{PATCH_OK}); }
