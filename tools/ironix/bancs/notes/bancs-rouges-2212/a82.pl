(my $d = $0) =~ s{[^/\\]+$}{}; do($d . "perflite.pl") or die "perflite.pl : " . ($@ || $!);
# Color3.fromRGB (Roblox : 0 à 255 par canal), absente du faux Color3 ; Config/TreadmillFX s'en sert pour la fête de la barre de zone
# (cdfaeeff, L-1005, 24/12). Même règle que Roblox, mesurée sur fromHex du même faux : FFD63C = 255, 214, 60.
s/(\nColor3 = \{\n)/$1\tfromRGB = function(r, g, b) return col((r or 0) \/ 255, (g or 0) \/ 255, (b or 0) \/ 255) end,\n/ or die "a82.pl : faux Color3 introuvable\n";
