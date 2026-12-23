# 23/12 : le message « Quest complete! » ne part que si l'écran UI_Quests est livré (QuestService.screenDelivered) : il l'est ici. L'autre cas : banc quetesplus.
if (s/(\ncheck\(entryOf\(ada, "BreakWindow"\)\.Progress == 1, )/\nmake("ScreenGui", { Name = "UI_Quests" }, StarterGui)$1/) { open(my $o, ">>", $ENV{PATCH_OK}); }
