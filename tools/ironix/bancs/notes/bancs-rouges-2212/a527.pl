# Faux Humanoid complété : JumpHeight et JumpPower (7,2 et 50, valeurs par défaut de Roblox), lus à la prise d'un objet lourd depuis
# CarryWeightPhysics (Cantin 21/12, jeu DEV). Sans eux la prise plantait, et HeistFixes2212 (22/12) défait un portage planté.
if (s/(return \{ Health = 100, HipHeight = 2, RigType = "Enum\.HumanoidRigType\.R15", WalkSpeed = 16) \}/$1, JumpHeight = 7.2, JumpPower = 50 }/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
