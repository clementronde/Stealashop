my $n = 0;
# 1. Exclusions levées par Cantin : LockpickOnOpen (f0cd3ef2, 17/12 : « plus aucune différence entre dev et prod »), RobuxCrate (18/12).
$n++ if s/\n\tLockpickOnOpen = true,(?=\n(?:\t\w+ = (?:true|false),\n)*\})//;
$n++ if s/\n\tRobuxCrate = true,(?=\n(?:\t\w+ = (?:true|false),\n)*\})//;
# 2. PassTrials (Cantin 22/12, e99d73f3) : le jeu demande si le gamepass est acheté ou en essai. DoubleCash de P4 : acheté.
$n++ if s/(\ts\.UserOwnsGamePassAsync = function\(_, userId, passId\)\n)(.*?\n\tend\n)/$1$2\ts.GetPassOwnershipAsync = function(_, player, passId)\n\t\tlocal owned = s:UserOwnsGamePassAsync(player.UserId, passId)\n\t\treturn { Owned = owned, Active = owned }\n\tend\n/s;
# 3. Cadeau tôt (L-977, Cantin 22/12) : TutoV8 a fini son premier vol (étape 9) ; au premier chargement du jeu d'aujourd'hui (lot1), il
#    reçoit un Hoverboard, un seul. Sauvegardes déjà passées par lot1 : rien de plus.
$n++ if s/(\n)(\tlocal extra = \{\}\n\tfor uid, item in L\.Items do\n\t\tif O\.Items\[uid\] == nil then\n\t\t\tif \(wantIds\[item\.Id\] or 0\) > 0 then\n\t\t\t\twantIds\[item\.Id\] -= 1\n)/$1\tlocal giftDue = if p.name == "TutoV8" and LOT == "lot1" then 1 else 0\n\tlocal gifts = 0\n$2\t\t\telseif gifts < giftDue and item.Id == "Z3_Hoverboard" then\n\t\t\t\tgifts += 1\n/;
$n++ if s/check\(count\(L\.Items\) == count\(O\.Items\) \+ boxCount, `U \{count\(O\.Items\)\} objets/check(gifts == giftDue, `U cadeau tôt du tuto reçu une fois ({gifts} sur {giftDue})`)\n\tcheck(count(L.Items) == count(O.Items) + boxCount + giftDue, `U {giftDue} cadeau + {count(O.Items)} objets/;
# 4. Rechargé : ce cadeau est rangé sans poids et reçoit le poids de référence, 10 kg (ItemWeight : même revenu) ; TomorrowTold est la note
#    « Tomorrow: Zone 3 item! » montrée une fois (TomorrowGift, Cantin 22/12). Rien d'autre n'est admis.
$n++ if s/(\n\t\tfor _, d in diff\(S, R\) do\n\t\t\tlocal ok = )false\n/${1}p.name == "TutoV8" and LOT == "lot1" and ((d.a == nil and type(d.b) == "number" and d.path == ".TomorrowTold") or (d.a == nil and d.b == 10 and S.Items[string.match(d.path, "^%.Items%.(.+)%.Weight\$") or ""] ~= nil and S.Items[string.match(d.path, "^%.Items%.(.+)%.Weight\$")].Id == "Z3_Hoverboard"))\n/;
$n++ if s/(string\.find\(line\.text, )"poids \(vague 62\)", 1, true\)/(string.find(line.text, "poids (vague 62)", 1, true) and not (p.name == "TutoV8" and LOT == "lot1" and string.find(line.text, "poids (vague 62) : 1 objet(s)", 1, true)))/;
# 5. TopItemsService (c3a49bea, Cantin 21/12) demande UserService au chargement : le faux Roblox en a un, réponse vide (comme prodmode.pl).
$n++ if s/\nSERVICES_EXTRA\.PolicyService = \{/\nSERVICES_EXTRA.UserService = {\n\tGetUserInfosByUserIdsAsync = function()\n\t\treturn {}\n\tend,\n}\nSERVICES_EXTRA.PolicyService = {/;
# 6. Gifts.GiftWatch (6d5f942d, TutoGiftMeasures, 22/12) : repère d'une mesure, posé avec le cadeau tôt, retiré dès que l'objet offert n'est plus trouvé.
#    Au retour à l'ancien catalogue, l'objet change d'Id : le repère s'en va, l'objet reste (contrôlé en U). Admis pour TutoV8, au retour seulement.
$n++ if s/(\n\t\telseif path == "\.Boosts\.Cash" then\n)/\n\t\telseif path == ".Tutorial.Gifts.GiftWatch" and RETOUR and p.name == "TutoV8" and a == true and b == nil then\n\t\t\twhy = "TutorialService : repère de mesure de l'objet offert retiré (GiftWatch)"$1/;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); print $o "$n\n"; }
