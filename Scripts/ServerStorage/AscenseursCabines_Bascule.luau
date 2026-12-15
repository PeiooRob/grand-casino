-- AscenseursCabines_Bascule (J1, D-76) : retour en arriere des cabines jumelles et de transit.
-- etat() -> "cabines" | "origine" ; retirer() ; appliquer(). A retirer AVANT HallMobilier_Bascule.
-- Ne touche a aucun script du jeu, sauf l'activation du LocalScript AscenseursCabinesVisibilite.
local SS = game:GetService("ServerStorage")
local M = {}
local function GC() return workspace:WaitForChild("GrandCasino") end
local function cabinesOrigine(f)
	for _, asc in ipairs({ "Ascenseur_Est", "Ascenseur_Ouest" }) do
		local cab = GC().Ascenseurs[asc]:FindFirstChild("Cabine")
		if cab then f(cab) end
	end
end
function M.etat()
	if GC():FindFirstChild("AscenseursCabines") then return "cabines" end
	return "origine"
end
function M.retirer()
	local d = GC():FindFirstChild("AscenseursCabines")
	if not d then return "deja origine" end
	d.Parent = SS
	d.Name = "AscenseursCabines_Range"
	local ret = SS:FindFirstChild("AscenseursCabines_Retires")
	if ret then
		for _, p in ipairs(ret:GetChildren()) do
			local origine = p:GetAttribute("ParentOrigine")
			local asc = origine and origine:match("Ascenseurs%.(Ascenseur_%a+)%.Cabine")
			if asc then p.Parent = GC().Ascenseurs[asc].Cabine end
		end
	end
	cabinesOrigine(function(cab)
		local pl = cab:FindFirstChild("Plancher")
		if pl and pl:GetAttribute("J1_TransparenceAvant") ~= nil then pl.Transparency = pl:GetAttribute("J1_TransparenceAvant") end
	end)
	local ls = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("AscenseursCabinesVisibilite")
	if ls then ls.Enabled = false end
	return "origine"
end
function M.appliquer()
	local d = SS:FindFirstChild("AscenseursCabines_Range")
	if not d then return "rien a appliquer" end
	local ret = SS:FindFirstChild("AscenseursCabines_Retires") or Instance.new("Folder")
	ret.Name = "AscenseursCabines_Retires"; ret.Parent = SS
	cabinesOrigine(function(cab)
		for _, p in ipairs(cab:GetChildren()) do
			if p.Name ~= "Plancher" then p:SetAttribute("ParentOrigine", cab:GetFullName()); p.Parent = ret
			else p.Transparency = 1 end
		end
	end)
	d.Name = "AscenseursCabines"
	d.Parent = GC()
	local ls = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("AscenseursCabinesVisibilite")
	if ls then ls.Enabled = true end
	return "cabines"
end
return M
