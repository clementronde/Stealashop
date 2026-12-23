# Map courte (ShortCorridor, L-873, Clément 13/12, allumé partout le 17/12) : le camion roule 1,274 s au lieu de 2,34 avant ses freins
# (trajet 90 -> 49 studs à la même vitesse), et le son des freins part à ce moment.
if (s/check\(math\.abs\(TruckEvent\.BrakeDelay - 0\.78 \* 3\) < 1e-6, "A2 freins à 78 % des 3 s du prototype"\)/check(math.abs(TruckEvent.BrakeDelay - 1.274) < 1e-6 and TruckEvent.ArriveDriveTime == TruckEvent.BrakeDelay and math.abs(TruckEvent.ArriveDistance \/ (TruckEvent.ArriveDriveTime + TruckEvent.ArriveSkidTime \/ 2) - 33.46) < 0.05, "A2 freins 1,274 s après, à la fin du roulage, vitesse du prototype gardée (33,46 studs\/s)")/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
