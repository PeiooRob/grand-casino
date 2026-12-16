-- AscenseursCabines_Bascule (J1 D-76, J2 D-77, J3) : retour en arriere des ascenseurs collectifs.
-- etat() -> "cabines" | "origine" ; retirer() ; appliquer(). A retirer AVANT HallFinitions_Bascule.
-- Un seul systeme d'ascenseur a la fois :
--   "cabines" : AscenseursCabines + ClientAscenseursCabines actifs, AscenseursTeleport desactive ;
--   "origine" : AscenseursTeleport actif, AscenseursCabines + ClientAscenseursCabines desactives.
-- retirer() remet aussi la collision des vantaux, leur position fermee (J3) et le garde-corps K-44 d'origine.
-- Le decor J3 (tableau, boutons, indicateurs des paliers) est dans le dossier des cabines : il part et revient avec lui.
-- K-60 (16/12/2026) : systeme() regle aussi l'attribut informatif ServerScriptService.AscenseursSysteme
--   ("cabines" ou "teleport"), pour qu'il reste juste apres une bascule faite hors du mode Play.
local SS = game:GetService("ServerStorage")
local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local M = {}
local function GC() return workspace:WaitForChild("GrandCasino") end
local function cabinesOrigine(f)
	for _, asc in ipairs({ "Ascenseur_Est", "Ascenseur_Ouest" }) do
		local cab = GC().Ascenseurs[asc]:FindFirstChild("Cabine")
		if cab then f(cab) end
	end
end
local function vantaux(f)
	for _, asc in ipairs({ "Ascenseur_Est", "Ascenseur_Ouest" }) do
		for n = 0, 4 do
			local d = GC().Ascenseurs[asc]:FindFirstChild("Portes" .. n)
			if d then
				for _, v in ipairs(d:GetChildren()) do
					if v:IsA("BasePart") and v.Name:match("^Vantail") then f(v) end
				end
			end
		end
	end
end
local function systeme(cabines)
	local s = SSS:FindFirstChild("AscenseursCabines")
	local t = SSS:FindFirstChild("AscenseursTeleport")
	local c = SPS:FindFirstChild("ClientAscenseursCabines")
	local v = SPS:FindFirstChild("AscenseursCabinesVisibilite")
	-- on coupe d'abord le systeme qui s'arrete, puis on active l'autre
	if cabines then
		if t then t.Enabled = false end
		if s then s.Enabled = true end
	else
		if s then s.Enabled = false end
		if t then t.Enabled = true end
	end
	if c then c.Enabled = cabines end
	if v then v.Enabled = cabines end
	SSS:SetAttribute("AscenseursSysteme", cabines and "cabines" or "teleport") -- K-60
end
local function dossier(nom)
	local d = SS:FindFirstChild(nom) or Instance.new("Folder")
	d.Name = nom
	d.Parent = SS
	return d
end
-- garde-corps K-44 : originaux (en reserve) <-> segments ouverts devant les portes
local function k44(cabines)
	local orig, seg = SS:FindFirstChild("AscenseursCabines_K44Originaux"), nil
	if not orig then return end
	local balcons = GC():FindFirstChild("Balcons")
	if not balcons then return end
	if cabines then
		seg = SS:FindFirstChild("AscenseursCabines_K44Segments")
		for _, p in ipairs(balcons:GetChildren()) do
			if p:GetAttribute("K44_Original") then p.Parent = orig end
		end
		if seg then
			for _, p in ipairs(seg:GetChildren()) do p.Parent = balcons end
		end
	else
		seg = dossier("AscenseursCabines_K44Segments")
		for _, p in ipairs(balcons:GetChildren()) do
			if p:GetAttribute("K44_Segment") then p.Parent = seg end
		end
		for _, p in ipairs(orig:GetChildren()) do p.Parent = balcons end
	end
end

function M.etat()
	if GC():FindFirstChild("AscenseursCabines") then return "cabines" end
	return "origine"
end

function M.retirer()
	local d = GC():FindFirstChild("AscenseursCabines")
	if not d then
		systeme(false)
		return "deja origine"
	end
	systeme(false)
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
	vantaux(function(v)
		local a = v:GetAttribute("J2_CanCollideAvant")
		if a ~= nil then v.CanCollide = a end
		local z = v:GetAttribute("ZFerme") -- J3 : portes refermees (le systeme d'origine part de portes fermees)
		if z then v.Position = Vector3.new(v.Position.X, v.Position.Y, z) end
	end)
	k44(false)
	return "origine"
end

function M.appliquer()
	local d = SS:FindFirstChild("AscenseursCabines_Range")
	if not d then return "rien a appliquer" end
	local ret = dossier("AscenseursCabines_Retires")
	cabinesOrigine(function(cab)
		for _, p in ipairs(cab:GetChildren()) do
			if p.Name ~= "Plancher" then
				p:SetAttribute("ParentOrigine", cab:GetFullName())
				p.Parent = ret
			else
				p.Transparency = 1
			end
		end
	end)
	vantaux(function(v)
		if v:GetAttribute("J2_CanCollideAvant") ~= nil then v.CanCollide = false end
	end)
	k44(true)
	d.Name = "AscenseursCabines"
	d.Parent = GC()
	systeme(true)
	return "cabines"
end

return M
