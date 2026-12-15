# Journal des publications

Une ligne par publication : cible · révision des scripts (commit) · version de la place · ContractChecker · version publiée confirmée · retour arrière.

- **PROD · 11/12/2026 au soir, par Cantin (sortie V1, ajoutée au journal le 15/12)**
  - Scripts : branche `sortie/v1-1112` (`d3727a33`), profil « V1 candidate » d'alors (261 fonctions allumées en PROD) ; correctifs du soir jusqu'à `77f4c030`.
  - Place : copie nettoyée du DEV (dossiers de travail et sauvegardes retirés) ; passage en public le soir même.
  - Source : journal du doc partagé (section 15, 11/12) et passation du chef code ; sert de date de départ à la règle des 7 jours pour ce qui était dans la V1 (Cantin 15/12 : retrait possible le 18/12).
- **PROD · 13/12/2026 22 h 13 puis 22 h 26 (heure de Paris), par Cantin**
  - Scripts : `src` de main à `9c40e2d2` (ouverture v5 comprise), plus les 13 interrupteurs Admin* à true (`92d11742`, posés dans la place avant la 2e publication).
  - Place : copie locale du DEV (version v2424 et suivantes de Clément), nettoyée (13 dossiers de travail, 274 387 objets : `_INBOX_CLEMENT`, `_PROTO_VFX011_ASTRA`, `MapBackups`, sauvegardes de `ServerStorage/Assets`, `GuiAnimatorPlugin`, `TestService`) ; boutique `UI_RobuxShop_v2` remise en **v7** (sauvegarde `2026-12-13_UI_boutique_v8_avant`, demande de Cantin) ; le DEV garde la v8.
  - Contrôles : Play de contrôle du DEV sans ligne rouge du ContractChecker ; copie lue comme la PROD (Ids PROD, achats ouverts, aucun attribut de test, aucun pack piégé, `LaunchProfile` absent) ; `HttpEnabled` gardé à true (notifications Roblox du jeu).
  - Allumé en PROD par cette publication : `RewardsUnboxTidy` (T-817), `ChanceDropScreen` (T-819), `RobuxTierCards` (T-822), panneau Admin v5 et v6 (`AdminPanelV5`, `AdminL880`, `AdminScopeRows`, `AdminLogTab`, `AdminMailTab`, `AdminAbusePresets`, `AdminSwitchesTab`, `AdminAbuseThemes`, `AdminTargetBoosts`, `AdminEventGuards`, `AdminEventCleanup`, `AdminDenyLogThrottle`, `AdminFeatureLog`). 82 autres fonctions du DEV partent éteintes (décision C2).
  - Confirmée : `updated` du jeu PROD = 2026-12-13T21:26:47Z (API games.roblox.com).
  - Retour arrière : Creator Hub > PROD > Version History > version du 13/12/2026 à 10 h 54 (avant ce soir).
