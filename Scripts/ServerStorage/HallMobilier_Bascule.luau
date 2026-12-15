--!strict
-- HallMobilier_Bascule (D-74, 15/12/2026) : retour en arrière du mobilier du hall (M1, M2, M3, M4, M6).
-- Ordre de retour complet : HallMobilier_Bascule.retirer(), puis HallS03bis_Bascule.retirer(),
-- puis HallS03_Bascule, puis HallEssai_S01_Bascule.
-- retirer()  : range Workspace.GrandCasino.HallMobilier dans ServerStorage.HallMobilier_Stock
--              et remet l'ancien mobilier des salons (ServerStorage.HallMobilier_Retires) à sa place.
-- appliquer(): l'inverse. Rien n'est jamais détruit.
local ServerStorage = game:GetService("ServerStorage")

local B = {}

local function grandCasino(): Instance?
	return workspace:FindFirstChild("GrandCasino")
end

local function trouver(chemin: string): Instance?
	local courant: Instance? = game
	for morceau in string.gmatch(chemin, "[^%.]+") do
		if courant == game and morceau == "Workspace" then
			courant = workspace
		else
			courant = courant and courant:FindFirstChild(morceau)
		end
	end
	return courant
end

local function stock(): Folder
	local f = ServerStorage:FindFirstChild("HallMobilier_Stock")
	if not f then
		f = Instance.new("Folder")
		f.Name = "HallMobilier_Stock"
		f.Parent = ServerStorage
	end
	return f :: Folder
end

function B.etat(): string
	local gc = grandCasino()
	if gc and gc:FindFirstChild("HallMobilier") then
		return "mobilier"
	end
	local f = ServerStorage:FindFirstChild("HallMobilier_Stock")
	if f and f:FindFirstChild("HallMobilier") then
		return "origine"
	end
	return "inconnu"
end

function B.retirer(): (boolean, string)
	local gc = grandCasino()
	local mob = gc and gc:FindFirstChild("HallMobilier")
	if not mob then
		return false, "mobilier déjà retiré"
	end
	local retires = ServerStorage:FindFirstChild("HallMobilier_Retires")
	local n = 0
	if retires then
		for _, objet in retires:GetChildren() do
			local parent = trouver(tostring(objet:GetAttribute("ParentOrigine")))
			if parent then
				objet.Parent = parent
				n += 1
			end
		end
	end
	mob.Parent = stock()
	return true, ("mobilier rangé, %d anciennes pièces remises"):format(n)
end

function B.appliquer(): (boolean, string)
	local gc = grandCasino()
	local f = ServerStorage:FindFirstChild("HallMobilier_Stock")
	local mob = f and f:FindFirstChild("HallMobilier")
	if not gc or not mob then
		return false, "rien à appliquer"
	end
	local retires = ServerStorage:FindFirstChild("HallMobilier_Retires")
	local n = 0
	if retires then
		for _, objet in gc:GetDescendants() do
			if objet:GetAttribute("ParentOrigine") == "Workspace.GrandCasino.RezDeChaussee.Salons"
				and objet:GetAttribute("NomOrigine") ~= nil then
				objet.Parent = retires
				n += 1
			end
		end
	end
	mob.Parent = gc
	return true, ("mobilier posé, %d anciennes pièces rangées"):format(n)
end

return B
