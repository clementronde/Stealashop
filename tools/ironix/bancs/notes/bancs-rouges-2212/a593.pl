# Les étiquettes de BB_UnboxOdds à l'éclatement sont sorties de burst dans burstBoard (6bddc46d, L-941) : la vraie fonction est lue avec burst.
if (s/(local chunkText = body\(U, "local function flat\("\)\n)/$1\t.. body(U, "local function burstBoard(")\n/) { open(my $o, ">>", $ENV{PATCH_OK}); }
