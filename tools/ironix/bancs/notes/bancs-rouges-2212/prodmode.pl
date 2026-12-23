my $n = 0;
# 1. TopItemsService (c3a49bea, 22/12) demande UserService : une réponse vide, comme pour des joueurs inconnus.
$n++ if s/\nSERVICES_EXTRA\.PolicyService = \{/\nSERVICES_EXTRA.UserService = {\n\tGetUserInfosByUserIdsAsync = function()\n\t\treturn {}\n\tend,\n}\nSERVICES_EXTRA.PolicyService = {/;
# 2. HudDevice vérifie que la liste des joueurs est cachée : le faux StarterGui rend la dernière valeur posée (true sinon, comme Roblox).
$n++ if s/\nMethods\.GetCoreGuiEnabled = function\(\)\n\treturn true\n/\nMethods.GetCoreGuiEnabled = function(_, kind)\n\tfor i = #CORE_CALLS, 1, -1 do\n\t\tif CORE_CALLS[i].kind == "SetCoreGuiEnabled" and CORE_CALLS[i].what == kind then\n\t\t\treturn CORE_CALLS[i].value\n\t\tend\n\tend\n\treturn true\n/;
# 3. Panneau de la zone 4 : 60 M de Speed (9eefa173, Cantin 22/12), comme les zones 2 et 3 écrit à la main ; la table garde sa valeur.
$n++ if s/(\n(\t+)elseif i == 3 then\n\t+speed = 300000[^\n]*\n)/$1$2elseif i == 4 then\n$2\tspeed = 60000000\n/;
# 4. Marges télé (HudDevice, TvPositionController, objectif du tapis : d7f5a945, 61448a43, 23/12) : l'écran entier (GetInsetArea, dont le haut est
#    au-dessus de la barre de 58 px, écran de 1920 × 1080) et Vector2.zero, que Roblox a et que le faux n'avait pas.
$n++ if s/(\nSERVICES_EXTRA\.GuiService = function\(side\)\n)(\treturn \{\n)/\nVector2.zero = Vector2.zero or Vector2.new(0, 0)$1$2\t\tGetInsetArea = function()\n\t\t\treturn { Min = Vector2.new(0, -58), Max = Vector2.new(1920, 1022), Width = 1920, Height = 1080 }\n\t\tend,\n/;
if ($n == 4) { open(my $o, ">>", $ENV{PATCH_OK}); } else { print STDERR "prodmode.pl : $n changement(s) sur 4\n"; }
