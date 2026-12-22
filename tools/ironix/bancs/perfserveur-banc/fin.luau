
-- perfserveur : bilan, après le scénario entier.
psMark("captures " .. tostring(#CATCHES))
psComptes("total", PS_FRAMES - PS_DEBUT.f, PS_DEBUT)
print(string.format("FILTRE posé %d, gardé %d", PS_SET, PS_KEPT))
print(string.format("EMPREINTE %.0f (%d images, %d décisions, %d captures)", PS_HASH, PS_FRAMES, PS_DECISIONS, #CATCHES))
