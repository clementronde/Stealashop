# 1. Les règles de ce banc (crédit, reçu, moitié) sont jouées avec les temps d'antivol d'avant le 21/12 (b09cd17e, Cantin : Rare 20 → 45 s,
#    Épique 30 s → 3 min, Légendaire 60 s → 6 min) : le palier 1 (60 s) doit les couvrir. Les temps d'aujourd'hui sont au banc opennowsync.
# 2. De 500 à 10 000 kg, la taille est divisée par 1,5 (Cantin 21/12, ec4c1021) : porté ×160 → 160 / 1,5 ; présentoir et sol ×16 inchangés.
my $n = 0;
$n++ if s/(AntiTheft\w*\s*(?::[^=\n]*)?= \{(?:(?!\n\t\},).)*?\n\t\tRare = )45,\n\t\tEpic = 3 \* 60,\n\t\tLegendary = 6 \* 60,/${1}20,\n\t\tEpic = 30,\n\t\tLegendary = 60,/s;
$n++ if s/W\.CarryMaxScale == 160 and W\.DisplayMaxScale == 16, "HugeSize allumé, porté ×160, sol ×16"/math.abs(W.CarryMaxScale - 160 \/ 1.5) < 1e-6 and W.DisplayMaxScale == 16, "HugeSize allumé, porté ×160 \/ 1,5 (Cantin 21\/12), sol ×16"/;
$n++ if s/near\(IWd\.ScaleFor\(10000\), 160\), `ScaleFor\(10 000 kg\) = ×160/near(IWd.ScaleFor(10000), 160 \/ 1.5), `ScaleFor(10 000 kg) = ×160 \/ 1,5/;
$n++ if s/near\(held:GetScale\(\), 160, 1e-6\), `en main \(held\) : ×160/near(held:GetScale(), 160 \/ 1.5, 1e-6), `en main (held) : ×160 \/ 1,5/;
if ($n) { open(my $o, ">>", $ENV{PATCH_OK}); }
