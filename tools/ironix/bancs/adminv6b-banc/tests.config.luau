-- Banc adminv6b, partie C (L-856) : vrai Config/Titles, titres de la semaine seulement interrupteur allumé. Attentes en littéraux.

local function ids(features, isDev)
	local srv = newServer({ studio = false, features = features, isDev = isDev })
	local Titles = srv.config("Titles")
	local list = {}
	for _, title in Titles.List do
		table.insert(list, title.Id .. (if title.Weekly then "*" else ""))
	end
	return table.concat(list, ",")
end

check("C1 allumé (DEV) : titres de la semaine en fin de liste", ids({ AdminTitlesTab = false, AdminTitlesTabDev = true }, true) == "Owner,OG,Tester,Fastest*,Richest*,BestThief*")
check("C2 …Dev hors du jeu DEV : liste d'avant", ids({ AdminTitlesTab = false, AdminTitlesTabDev = true }, false) == "Owner,OG,Tester")
check("C3 coupé : liste d'avant", ids({ AdminTitlesTab = false, AdminTitlesTabDev = false }, true) == "Owner,OG,Tester")
check("C4 allumé partout (PROD)", ids({ AdminTitlesTab = true, AdminTitlesTabDev = false }, false) == "Owner,OG,Tester,Fastest*,Richest*,BestThief*")

results("C")
