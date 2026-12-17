-- L-953, raccord Z4 : à passer à execute_luau (même Studio, Edit) juste après le code de preparer.sh.
-- Écrit _G.SAS_SurfacesZ4 dans la sortie de Studio, par morceaux de 800 caractères (le journal coupe les lignes vers
-- 1 000), puis l'efface de la mémoire. Rend « <passe> <nombre de lignes> ». Ensuite, hors Studio :
--   python -I tools/ironix/casse-z4/assembler.py "<journal Studio de ce jour, %LOCALAPPDATA%/Roblox/logs/*_Studio_*_last.log>" <passe> src/shared/StoreSmash/SurfacesZ4.luau
-- (les données vont du journal au fichier sans passer par une conversation ; le fichier est hors dépôt, .gitignore).
local d=assert(_G.SAS_SurfacesZ4,"lancer d'abord le code de preparer.sh")
local keys={} for k in d do table.insert(keys,k) end table.sort(keys)
local run=tostring(os.clock())
local count=0
for _,k in keys do
 local v=d[k]
 local n=math.ceil(#v/800)
 for i=1,n do
  print(`SASZ4|{run}|{k}|{i}|{n}|{string.sub(v,(i-1)*800+1,i*800)}|FIN`)
  count+=1
  if count%50==0 then task.wait() end
 end
end
_G.SAS_SurfacesZ4=nil
return run.." "..count
