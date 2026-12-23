#!/usr/bin/env bash
# Le tuto d'avant ses versions 4, 5 et 7 (Clément et Cantin, 13 au 22/12 ; PROD = DEV, Cantin 17/12) : étapes 13 et 14 (vol au bot). Allumés : bancs tutov4, tutov5, tutov7, tutogift.
exec bash "$(cd "$(dirname "$0")" && pwd)/enveloppe.sh" a126 a437-bancs/a126/run.sh "TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe TutorialBatOutro TutorialNoSkip TutorialSecondBoxLuck TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly TutorialDirectRoll TutorialSpawnCamera TutorialStep7Guide TutorialStoreClosedSkip" "$@"
