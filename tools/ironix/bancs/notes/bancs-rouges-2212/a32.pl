# L'objet porté est rangé dans Workspace/CarryVisuals/<UserId> (CarryVisualOutside, Cantin 18/12, 9ed9cd06) : le banc y cherche aussi le
# contour, sans se servir de Shared/CarryVisualFind. TheftAlertController doit l'y couper aussi.
if (s/\n\treturn if character then character:FindFirstChild\("StolenOutline", true\) else nil\n/\n\tif character == nil then return nil end\n\tlocal porteur = nil\n\tfor _, p in Players:GetPlayers() do if p.Character == character then porteur = p end end\n\tlocal dossier = Workspace:FindFirstChild("CarryVisuals")\n\tlocal case = if dossier and porteur then dossier:FindFirstChild(tostring(porteur.UserId)) else nil\n\treturn character:FindFirstChild("StolenOutline", true) or (if case then case:FindFirstChild("StolenOutline", true) else nil)\n/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
