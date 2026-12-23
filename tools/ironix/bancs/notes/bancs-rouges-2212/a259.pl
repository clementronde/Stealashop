# Faux Roblox complété : un Sound neuf a PlaybackSpeed = 1, comme dans Roblox. La hauteur tirée le multiplie (UnboxSoundScale) ; attente gardée.
if (s/(make\("Sound", \{ Name = name, SoundId = "rbxassetid:\/\/9", Volume = 1) \}, SOUNDS_FOLDER\)/$1, PlaybackSpeed = 1 }, SOUNDS_FOLDER)/) { open(my $o, ">>", $ENV{PATCH_OK}); }
