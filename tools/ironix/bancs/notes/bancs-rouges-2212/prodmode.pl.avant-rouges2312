my $n = 0;
# 1. TopItemsService (c3a49bea, 22/12) demande UserService : une réponse vide, comme pour des joueurs inconnus.
$n++ if s/\nSERVICES_EXTRA\.PolicyService = \{/\nSERVICES_EXTRA.UserService = {\n\tGetUserInfosByUserIdsAsync = function()\n\t\treturn {}\n\tend,\n}\nSERVICES_EXTRA.PolicyService = {/;
# 2. HudDevice vérifie que la liste des joueurs est cachée : le faux StarterGui rend la dernière valeur posée (true sinon, comme Roblox).
$n++ if s/\nMethods\.GetCoreGuiEnabled = function\(\)\n\treturn true\n/\nMethods.GetCoreGuiEnabled = function(_, kind)\n\tfor i = #CORE_CALLS, 1, -1 do\n\t\tif CORE_CALLS[i].kind == "SetCoreGuiEnabled" and CORE_CALLS[i].what == kind then\n\t\t\treturn CORE_CALLS[i].value\n\t\tend\n\tend\n\treturn true\n/;
# 3. Panneau de la zone 4 : 60 M de Speed (9eefa173, Cantin 22/12), comme les zones 2 et 3 écrit à la main ; la table garde sa valeur.
$n++ if s/(\n(\t+)elseif i == 3 then\n\t+speed = 300000[^\n]*\n)/$1$2elseif i == 4 then\n$2\tspeed = 60000000\n/;
if ($n == 3) { open(my $o, ">>", $ENV{PATCH_OK}); } else { print STDERR "prodmode.pl : $n changement(s) sur 3\n"; }
