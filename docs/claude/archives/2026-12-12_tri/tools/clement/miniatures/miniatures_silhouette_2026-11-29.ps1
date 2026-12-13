# Finit les 3 miniatures « 1 in 999B » (objet mystère en silhouette, voleur générique) du 29/11 :
# « 1 in 999B » en arc-en-ciel en haut à droite, « ? » blanc sur la silhouette, « !! » rouge près de sa tête.
# Sources : docs/claude/miniatures/2026-11-29_silhouette/chatgpt/{A,B,C}_voleur.png (ChatGPT, mode Chat).
# Lancer depuis la racine du dépôt : powershell -File tools/clement/miniatures/miniatures_silhouette_2026-11-29.ps1
$S = "docs/claude/miniatures/2026-11-29_silhouette"
$T = "tools/clement/miniatures/miniature_ia.py"
New-Item -ItemType Directory -Force "$S/finales" | Out-Null

function Finir($L, $Etiq, $Centres, $Tailles, $Arc, $Question, $Bang) {
    $env:ETIQUETTE = $Etiq; $env:ETIQUETTE_CENTRE = $Centres; $env:ETIQUETTE_TAILLES = $Tailles
    $env:ETIQUETTE_ARC_EN_CIEL = $Arc; $env:QUESTION = $Question; $env:EXCLAMATION = $Bang
    py -I $T "$S/chatgpt/${L}_voleur.png" "$S/finales" "-" haut-droite "MINIATURE_1in999B_${L}_voleur.png"
}

# A et B : une ligne en haut à droite ; C : deux lignes, car le haut de la silhouette monte dans le coin.
Finir A "|||1 in 999B" "1575,140" "54,40,40,125" "1" "1010,470,400" "600,165,220,10"
Finir B "|||1 in 999B" "1578,132" "54,40,40,125" "1" "1205,570,380" "740,150,210,10"
Finir C "|||1 in;|||999B" "1665,150;1665,280" "54,40,40,110;54,40,40,150" "1" "1068,465,400" "640,180,220,10"
