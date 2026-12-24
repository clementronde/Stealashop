my $n = 0;
# 23/12 : le message « Quest complete! » ne part que si l'écran UI_Quests est livré (QuestService.screenDelivered) : il l'est ici. L'autre cas : banc quetesplus.
$n++ if s/(\ncheck\(entryOf\(ada, "BreakWindow"\)\.Progress == 1, )/\nmake("ScreenGui", { Name = "UI_Quests" }, StarterGui)$1/;
# 24/12 : setFeature cherchait « Quests = false » n'importe où dans Config/Features ; il le trouvait dans « NightQuests = false » (abdca5c2, L-1043)
# et ne coupait plus rien : le scénario « coupé » jouait quêtes allumées. Nom cherché en début de ligne : l'interrupteur demandé et aucun autre.
$n++ if s/(\n\tlocal wanted = `)(\{name\} = \{tostring\(value\)\}`)/$1\\n\\t$2/ && s/(\n\tlocal from = `)(\{name\} = \{tostring\(not value\)\}`)/$1\\n\\t$2/;
if ($n > 0) { open(my $o, ">>", $ENV{PATCH_OK}); }
