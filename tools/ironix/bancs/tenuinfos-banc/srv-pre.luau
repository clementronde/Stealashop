--!nocheck
-- Banc tenuinfos (serveur) : interrupteur de la passe (TENUINFOS_PASS, posé par run.sh) ; HeldItemInfoDev coupé dans les
-- deux passes (le harnais n'est pas le jeu DEV : seule la ligne PROD décide).
setFeature("HeldItemInfo", TENUINFOS_PASS == "on")
setFeature("HeldItemInfoDev", false)
