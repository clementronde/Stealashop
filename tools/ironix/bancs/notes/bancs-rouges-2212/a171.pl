# Attentes d'a171 remises à jour, scénario par scénario ; chaque bloc doit trouver ce qu'il change.
my $n = 0;
# a74/use : méthode réelle absente du faux Roblox, lue par Motion.cardIn depuis l'audit copie conforme (15/12).
if (/scénario use/ or /touche 3 : l'objet en main/) {
	s/^(function Methods\.FindFirstAncestorWhichIsA\(self, class\)\n)/function Methods.FindFirstAncestor(self, name)\n\tlocal current = self.Parent\n\twhile current and current.Name ~= name do\n\t\tcurrent = current.Parent\n\tend\n\treturn current\nend\n$1/m
		or die "a171.pl : FindFirstAncestorWhichIsA introuvable\n" unless /^function Methods\.FindFirstAncestor\(/m;
	$n++;
}
# a38/offers : Open Now retrouve ses paliers 3 et 4, 59 et 99 R$ (Cantin 21/12, b09cd17e).
if (/"jusqu'à 8 min : 39 \(a485/) {
	my $k = 0;
	$k += s/tierPrice\(181\) == 39 and tierPrice\(480\) == 39, "jusqu'à 8 min : 39 \([^)]*\)"/tierPrice(181) == 59 and tierPrice(480) == 59, "jusqu'à 8 min : 59"/;
	$k += s/tierPrice\(481\) == 39 and tierPrice\(900\) == 39 and tierPrice\(5000\) == 39, "au-delà : 39 \([^)]*\)"/tierPrice(481) == 99 and tierPrice(900) == 99 and tierPrice(5000) == 99, "au-delà : 99"/;
	die "a171.pl : paliers Open Now, $k remplacements au lieu de 2\n" if $k != 2;
	$n++;
}
# a38/effects : GetPassOwnershipAsync (essais des gamepasses, PassTrials, Cantin 22/12), aussi lent et en panne que
# UserOwnsGamePassAsync ; et, avant le retour avec Roblox lent, le même retour avec Roblox en panne : un achat confirmé garde tout.
# Achat jamais confirmé puis Roblox lent ou en panne : défaut connu, laissé à Cantin (agents-rapport/rouges-c-2312.md).
if (/restent exposés pendant que Roblox répond/) {
	s/(\nfunction MarketplaceStub\.UserOwnsGamePassAsync\(.*?\nend\n)/$1function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)\n\ttaskLib.wait(MARKET.ownsDelay)\n\tif (MARKET.ownsFails[passId] or 0) > 0 then\n\t\terror("HTTP 500 (Internal Server Error)", 0)\n\tend\n\tlocal list = MARKET.owns[player.UserId]\n\tlocal owned = list ~= nil and list[passId] == true\n\treturn { Owned = owned, Active = owned }\nend\n/s
		or die "a171.pl : UserOwnsGamePassAsync introuvable\n";
	my $panne = <<'LUAU';
section("+4 présentoirs : achat confirmé, retour avec Roblox en panne")
check(dataOf(ada).Monetization.Passes.ExtraStands == true, "achat confirmé par Roblox : noté dans le profil")
leave(ada)
MARKET.ownsFails[PASS_IDS.ExtraStands] = 1000
ada = join("Ada", nil, 1)
check(bonusCount(dataOf(ada)) == 4 and dataOf(ada).Display["21"] == bonusUid and ada:GetAttribute("DisplaySlotsUnlocked") == 8 and ada:GetAttribute("Income") > 0, "panne : 8 présentoirs, objets bonus et revenus tout de suite")
local panneIncome = ada:GetAttribute("Income")
advance(120)
check(bonusCount(dataOf(ada)) == 4 and ada:GetAttribute("DisplaySlotsUnlocked") == 8 and ada:GetAttribute("Income") == panneIncome, "panne, 2 min après : rien de perdu")
MARKET.ownsFails[PASS_IDS.ExtraStands] = nil
advance(120)
check(bonusCount(dataOf(ada)) == 4 and ada:GetAttribute("PassExtraStands") == true, "Roblox revenu : toujours à lui, rien de perdu")

LUAU
	s/(section\("\+4 présentoirs : cache à l'arrivée, Roblox lent"\)\n)/$panne$1/ or die "a171.pl : section du retour lent introuvable\n";
	$n++;
}
# a30/guard, a146/catch : le vigile garde l'objet tombé tant qu'il est au sol, 90 s depuis le 18/12 (Cantin, c331e405) au lieu de 15 ;
# ces scénarios attendent moins longtemps qu'il rentre et visent le premier vigile trouvé. Les 90 s : bancs clement1412 et nuitnettoie.
if (/"G2f il n'a capturé personne/ or /"G5b attrapé \(avant : le mur/) {
	s/(\tDroppedLifetime = )90,/${1}15,/ or die "a171.pl : Bat.DroppedLifetime introuvable\n";
	$n++;
}
# a123/hook et prodon : FortuneTowerController lit UserInputService depuis l'arrivée du coffre (L-1050 point 16) ; absent de ce faux Roblox.
if (/"A3a repli BB_WindowHP/ or /^setFeature\("FortuneTower", true\)/m) {
	s/^(\t\tAnimationClipProvider = AnimationClipProvider,\n)/$1\t\tUserInputService = { PreferredInput = "KeyboardAndMouse" },\n/m or die "a171.pl : services du faux Roblox introuvables\n";
	# Coffre cassé : contour retiré pour de bon (beb14c944, 25/12), plus seulement éteint.
	s/vault\.OutlineHighlight\.Enabled == false/vault:FindFirstChild("OutlineHighlight") == nil/;
	$n++;
}
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
