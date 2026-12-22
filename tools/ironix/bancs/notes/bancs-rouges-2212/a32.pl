# L'objet porté est rangé dans Workspace/CarryVisuals/<UserId> (CarryVisualOutside, Cantin 18/12, 9ed9cd06) : le banc y cherche aussi le
# contour, sans se servir de Shared/CarryVisualFind. TheftAlertController doit l'y couper aussi.
if (s/\n\treturn if character then character:FindFirstChild\("StolenOutline", true\) else nil\n/\n\tif character == nil then return nil end\n\tlocal porteur = Players:GetPlayerFromCharacter(character)\n\tlocal dossier = Workspace:FindFirstChild("CarryVisuals")\n\tlocal case = if dossier and porteur then dossier:FindFirstChild(tostring(porteur.UserId)) else nil\n\treturn character:FindFirstChild("StolenOutline", true) or (if case then case:FindFirstChild("StolenOutline", true) else nil)\n/) {
	# Faux Roblox complété : Players:GetPlayerFromCharacter, lu par Shared/CarryVisualFind.
	s/(\nfunction Methods\.GetPlayerByUserId\(self, id\)\n)/\nfunction Methods.GetPlayerFromCharacter(self, character)\n\tfor _, p in Methods.GetPlayers(self) do\n\t\tif p.Character == character then return p end\n\tend\n\treturn nil\nend$1/ or die "a32.pl : faux Players introuvable";
	open(my $o, ">>", $ENV{PATCH_OK});
}
