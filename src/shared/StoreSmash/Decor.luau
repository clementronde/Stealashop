-- L-953. Racines de décor extérieur vérifiées dans la carte DEV v2697.
-- Complément pour le résolveur partagé de Contacts. Aucun changement de la place.
-- Les tags et les identifiants déjà posés par le créateur priment.
local bindings={
 STORE_Z1_Kiosque={"Zone_1",{
  "Arriere_Magasins.Flanc_KIOSK_Hub",
  "Arriere_Magasins.Flanc_KIOSK_Sortie",
  "CoqueSud",
 }},
 STORE_Z1_Superette={"Zone_1",{
  "Arriere_Magasins.Flanc_MINIMART_Hub",
  "Arriere_Magasins.Flanc_MINIMART_Sortie",
  "ChateauDEau",
  "CoqueNord",
 }},
 STORE_Z3_MagasinNord={"Zone_3",{
  "Z3_Symboles.Nord",
 }},
 STORE_Z3_MagasinSud={"Zone_3",{
  "Z3_Symboles.Sud",
 }},
 STORE_Z5_Lab51={"Zone_5",{
  "Retouches_02.Magasin_Lab51",
  "Retouches_04.Lab51",
 }},
 STORE_Z5_UfoMart={"Zone_5",{
  "Retouches_02.Magasin_UfoMart",
  "Retouches_04.UfoMart",
  "Retouches_05.UfoMart_Panneau_Bande_Bas",
  "Retouches_05.UfoMart_Panneau_Bande_Haut",
  "Retouches_05.UfoMart_Panneau_Carre1",
  "Retouches_05.UfoMart_Panneau_Carre2",
  "Retouches_05.UfoMart_Panneau_Carre3",
  "Retouches_05.UfoMart_Panneau_Carre4",
  "Retouches_05.UfoMart_Panneau_Carre5",
  "Retouches_05.UfoMart_Panneau_Carre6",
  "Retouches_05.UfoMart_Panneau_Disque",
  "Retouches_05.UfoMart_Panneau_Dome",
  "Retouches_05.UfoMart_Panneau_Feu1",
  "Retouches_05.UfoMart_Panneau_Feu2",
  "Retouches_05.UfoMart_Panneau_Feu3",
  "Retouches_05.UfoMart_Panneau_Fond",
 }},
 STORE_Z6_Olympus={"Zone_6",{
  "Retouches.Facades.Olympus_Cle_D0_H",
  "Retouches.Facades.Olympus_Cle_D0_P",
  "Retouches.Facades.Olympus_Cle_D10_H",
  "Retouches.Facades.Olympus_Cle_D10_P",
  "Retouches.Facades.Olympus_Cle_D11_H",
  "Retouches.Facades.Olympus_Cle_D11_P",
  "Retouches.Facades.Olympus_Cle_D1_H",
  "Retouches.Facades.Olympus_Cle_D1_P",
  "Retouches.Facades.Olympus_Cle_D2_H",
  "Retouches.Facades.Olympus_Cle_D2_P",
  "Retouches.Facades.Olympus_Cle_D3_H",
  "Retouches.Facades.Olympus_Cle_D3_P",
  "Retouches.Facades.Olympus_Cle_D4_H",
  "Retouches.Facades.Olympus_Cle_D4_P",
  "Retouches.Facades.Olympus_Cle_D5_H",
  "Retouches.Facades.Olympus_Cle_D5_P",
  "Retouches.Facades.Olympus_Cle_D6_H",
  "Retouches.Facades.Olympus_Cle_D6_P",
  "Retouches.Facades.Olympus_Cle_D7_H",
  "Retouches.Facades.Olympus_Cle_D7_P",
  "Retouches.Facades.Olympus_Cle_D8_H",
  "Retouches.Facades.Olympus_Cle_D8_P",
  "Retouches.Facades.Olympus_Cle_D9_H",
  "Retouches.Facades.Olympus_Cle_D9_P",
  "Retouches.Facades.Olympus_Cle_G0_H",
  "Retouches.Facades.Olympus_Cle_G0_P",
  "Retouches.Facades.Olympus_Cle_G10_H",
  "Retouches.Facades.Olympus_Cle_G10_P",
  "Retouches.Facades.Olympus_Cle_G11_H",
  "Retouches.Facades.Olympus_Cle_G11_P",
  "Retouches.Facades.Olympus_Cle_G1_H",
  "Retouches.Facades.Olympus_Cle_G1_P",
  "Retouches.Facades.Olympus_Cle_G2_H",
  "Retouches.Facades.Olympus_Cle_G2_P",
  "Retouches.Facades.Olympus_Cle_G3_H",
  "Retouches.Facades.Olympus_Cle_G3_P",
  "Retouches.Facades.Olympus_Cle_G4_H",
  "Retouches.Facades.Olympus_Cle_G4_P",
  "Retouches.Facades.Olympus_Cle_G5_H",
  "Retouches.Facades.Olympus_Cle_G5_P",
  "Retouches.Facades.Olympus_Cle_G6_H",
  "Retouches.Facades.Olympus_Cle_G6_P",
  "Retouches.Facades.Olympus_Cle_G7_H",
  "Retouches.Facades.Olympus_Cle_G7_P",
  "Retouches.Facades.Olympus_Cle_G8_H",
  "Retouches.Facades.Olympus_Cle_G8_P",
  "Retouches.Facades.Olympus_Cle_G9_H",
  "Retouches.Facades.Olympus_Cle_G9_P",
  "Retouches.Facades.Olympus_MeandreBande_D",
  "Retouches.Facades.Olympus_MeandreBande_G",
  "Retouches.Facades.Olympus_Orthostate_D0",
  "Retouches.Facades.Olympus_Orthostate_D1",
  "Retouches.Facades.Olympus_Orthostate_D2",
  "Retouches.Facades.Olympus_Orthostate_D3",
  "Retouches.Facades.Olympus_Orthostate_G0",
  "Retouches.Facades.Olympus_Orthostate_G1",
  "Retouches.Facades.Olympus_Orthostate_G2",
  "Retouches.Facades.Olympus_Orthostate_G3",
  "Retouches.Facades.Olympus_SoubCap_D",
  "Retouches.Facades.Olympus_SoubCap_G",
  "Retouches_03.Temple_Olympus",
 }},
 STORE_Z6_Sparte={"Zone_6",{
  "Retouches.Facades.Sparte_Console1_0",
  "Retouches.Facades.Sparte_Console1_1",
  "Retouches.Facades.Sparte_Console1_2",
  "Retouches.Facades.Sparte_Console1_3",
  "Retouches.Facades.Sparte_Console1_4",
  "Retouches.Facades.Sparte_Console2_0",
  "Retouches.Facades.Sparte_Console2_1",
  "Retouches.Facades.Sparte_Console2_2",
  "Retouches.Facades.Sparte_Console2_3",
  "Retouches.Facades.Sparte_Console2_4",
  "Retouches.Facades.Sparte_Linteau1",
  "Retouches.Facades.Sparte_Linteau2",
  "Retouches.Facades.Sparte_Plinthe1",
  "Retouches.Facades.Sparte_Plinthe2",
  "Retouches_03.Facade_Sparte",
 }},
}
return function(shop,roots,cfg)
 local binding=bindings[shop.Name]
 if not binding then return 0 end
 local zone=shop:FindFirstAncestor(binding[1])
 if not zone then return 0 end
 local id=shop:GetAttribute(cfg.DecorStoreAttribute) or shop.Name
 local added=0
 for _,path in binding[2] do
  local node=zone
  for key in path:gmatch("[^.]+") do
   node=node:FindFirstChild(key)
   if not node then break end
   local owner=node:GetAttribute(cfg.DecorStoreAttribute)
   if (owner and owner~=id) or node:HasTag(cfg.DecorTag) then node=nil break end
  end
  if not node then continue end
  local duplicate=false
  for _,root in roots do
   if node==root or node:IsDescendantOf(root) or root:IsDescendantOf(node) then duplicate=true break end
  end
  if not duplicate then
   table.insert(roots,node)
   added+=1
  end
 end
 return added
end
