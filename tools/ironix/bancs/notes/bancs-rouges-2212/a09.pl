# Une entrée par marqueur du joueur, sauf ceux dont le son vient d'ailleurs, nommés un par un (toute autre animation à marqueur sans
# entrée échoue) : Collect, Sleep (L-439, L-526, commit 2cba9513 du 16/12 : la plaque a déjà son son ; ZZZ sans son), Pushed ×4
# (L-986, 22/12 : effet et son joués par BatController), LoadingBreak (L-1004, 22/12 : pas de son au registre). Unbox_ : déjà exclus.
if (s/\tif spec\.Marker and spec\.Name ~= "BenchLift" and string\.sub\(spec\.Name, 1, 6\) ~= "Unbox_" then[^\n]*\n/\tif spec.Marker and spec.Name ~= "BenchLift" and string.sub(spec.Name, 1, 6) ~= "Unbox_" and not ({ Collect = true, Sleep = true, LoadingBreak = true, Pushed = true, Pushed_Mirror = true, Pushed_Hands = true, Pushed_Hands_Mirror = true } :: any)[spec.Name] then\n/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
