-- MaquetteAzureNetwork (outil Studio, etape 6 d'Azure Network, 13/12/2026).
-- Construit en mode edition une maquette de la table holographique, avec une carte 7 x 7 de demonstration
-- et un reseau partiel, dans Workspace.MaquetteAzureNetwork_Etape6 (hors du monde de jeu).
-- But : validation visuelle (jalon 2, K-17). Apres validation, la maquette est rangee dans ServerStorage.
-- Rien n'est sauvegarde dans les donnees de joueur ; aucun script de jeu ne charge ce module.
local RS = game:GetService("ReplicatedStorage")
local M = {}
M.NOM = "MaquetteAzureNetwork_Etape6"
M.ORIGINE = Vector3.new(-213, 760, -420)
M.LIGNES = {
	"P2 .  .  .  .  .  P1",
	"G4 .  R3 #  .  .  . ",
	".  .  .  .  X  .  P2",
	"#  .  P2 .  .  .  . ",
	"P1 .  X  R4 .  U3 G5",
	".  .  .  .  .  .  . ",
	"G3 .  P2 .  .  #  P2",
}
-- { depart, arrivee, jauge } : le flux part du premier noeud
M.CONDUITS = {
	{ "A2", "A1", 2 }, { "A2", "C2", 2 }, { "C2", "C4", 2 },
	{ "G5", "G3", 2 }, { "G5", "G7", 2 }, { "G5", "F5", 1 }, { "F5", "D5", 1 }, { "D5", "A5", 1 },
	{ "A7", "C7", 2 },
}

-- require sans le cache de Studio : on charge une copie placee au meme endroit
local function charger(module)
	local copie = module:Clone()
	copie.Name = module.Name .. "_Copie"
	copie.Parent = module.Parent
	local ok, res = pcall(require, copie)
	copie:Destroy()
	assert(ok, res)
	return res
end

function M.Construire(origine)
	local AP = RS:WaitForChild("AilePrestige")
	local L = require(AP.AzureNetworkLogique)
	local client = AP.AzureNetworkClient
	local Monde = charger(client.Monde)
	local Flux = charger(client.Flux)
	local ancienne = workspace:FindFirstChild(M.NOM)
	if ancienne then ancienne:Destroy() end -- maquette generee precedente (reproductible)

	local carte = L.DepuisTexte(M.LIGNES, true, nil)
	local g = L.Preparer(carte)
	local r = {}
	local allumes, poses, refus = {}, {}, {}
	for _, c in ipairs(M.CONDUITS) do
		local idLien = L.Lien(g, c[1], c[2])
		local lien = idLien and g.liens[idLien]
		local de = L.DepuisNom(carte.n, c[1])
		local ok, code = false, "lien_absent"
		if lien then ok, code = L.Poser(g, r, lien.id, c[3], de) end
		if ok then
			table.insert(poses, { lien = lien, j = c[3], de = de })
			local arrivee = L.DepuisNom(carte.n, c[2])
			if carte.cases[arrivee].t == "P" then allumes[arrivee] = true end
		else
			table.insert(refus, c[1] .. "-" .. c[2] .. ":" .. tostring(code))
		end
	end
	local dossier = Instance.new("Folder")
	dossier.Name = M.NOM
	dossier:SetAttribute("Maquette", "Azure Network, etape 6 : a ranger dans ServerStorage apres validation")
	local monde = Monde.Construire(dossier, origine or M.ORIGINE, carte, { nom = "TableHolographique", allumes = allumes })
	for _, p in ipairs(poses) do
		Flux.Conduit(monde, Monde, p.lien.a, p.lien.b, p.j, p.de)
	end
	-- repere de camera (vue du joueur), invisible
	local cf, fov = Monde.Cadrage(monde)
	local cam = Instance.new("Part")
	cam.Name = "VueJoueur"; cam.Anchored = true; cam.CanCollide = false; cam.CanTouch = false; cam.CanQuery = false
	cam.Transparency = 1; cam.Size = Vector3.new(1, 1, 1); cam.CFrame = cf
	cam:SetAttribute("FieldOfView", fov)
	cam.Parent = monde.modele
	dossier.Parent = workspace
	local s = Monde.Stats(monde)
	return string.format("pieces=%d faisceaux=%d lumieres=%d billboards=%d particules=%d | conduits=%d refus=%s | camera=%s",
		s.pieces, s.faisceaux, s.lumieres, s.billboards, s.particules, #poses, table.concat(refus, ","), tostring(cf.Position))
end

return M
