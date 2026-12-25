#!/usr/bin/env bash
# Banc homerun2512 (25/12, L-1050 point 3 : film court du home run, Features.HomeRunShort). Monde, vrais services et vrais modules du banc
# scenes2412 ; scénarios « court… » (court.luau), joués ici seulement (délai du lanceur).
#   plan           Shared/Cutscene/Plan = le module de Clément, à trois blocs « ADAPT L-1050 » de types près
#   courtdedans, courtdehors, courtmur, courtvitrine, courtporte   du clic à la fin, réseau de 0,1 s simulé, vue du frappeur (H) ou de l'éjecté (V)
#   courttard, courtlent, courtsansobjet, courtunefois, courtclicfaux, courtvue   horloge, calcul unique, client qui ment, ce que Plan voit
#   courtmort, courtnuit, courtcamera, courtcaisse, courterreur, courtdepart, courtmuet, courtreduits, courtverrou*, courtmenteur*   chaque fin
#   courttrace     coupé : le film long, image par image, identique au code d'avant (c0f0f2d6d)
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : lignes ok      mutants.sh : une règle cassée à la fois
COURT_SEUL=1 exec bash "$(cd "$(dirname "$0")" && pwd)/../scenes2412-banc/run.sh" "$@"
