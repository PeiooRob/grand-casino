-- ModelesAzureNetwork (outil Studio, etape 6 d'Azure Network, 13/12/2026).
-- Construit UNE FOIS, en mode edition, les 4 gabarits CSG de la table holographique et les range dans
-- ReplicatedStorage.AilePrestige.AzureNetworkClient.Modeles. Le module Monde les clone et les redimensionne :
-- un meme maillage repete coute peu (instanciation), et donne des formes taillees au lieu de blocs.
--   Octogone   : prisme octogonal 1 x 1 x 1 (plats a 0, 45, 90... degres)
--   CadreOcto  : octogone evide (bord de 6 %), pour les filets d'or ; CadreFin : bord de 1,5 %
--   Anneau     : anneau rond, axe X (comme un Part Cylinder), bord de 7 % ; AnneauFin : bord de 1,5 %
--   Gemme      : cristal taille (table, couronne a 8 facettes, pavillon allonge a 8 facettes).
--                Son repere (CFrame) est au niveau du rondiste : la couronne est au-dessus, le pavillon dessous.
local GS = game:GetService("GeometryService")
local M = {}

local function bloc(taille, cf, forme)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf or CFrame.identity
	if forme then p.Shape = forme end
	return p
end

local function operation(fn, a, liste)
	local res = fn(GS, a, liste, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise, SplitApart = false })
	a:Destroy()
	for _, p in ipairs(liste) do p:Destroy() end
	return res[1]
end

local function prismeOcto(h)
	return operation(GS.IntersectAsync, bloc(Vector3.new(1, h, 1)), { bloc(Vector3.new(1, h, 1), CFrame.Angles(0, math.rad(45), 0)) })
end

-- Demi-espace n . x <= d (bloc de 40 dont la face avant est sur le plan)
local function demiEspace(n, d)
	n = n.Unit
	local c = n * d - n * 20
	local haut = math.abs(n.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	return bloc(Vector3.new(40, 40, 40), CFrame.lookAt(c, c + n, haut))
end

local function finir(p, nom)
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
	p.UsePartColor = true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(200, 200, 210)
	p.CFrame = CFrame.new(p.Position) -- gabarit centre, sans rotation
	return p
end

function M.Construire()
	local AP = game:GetService("ReplicatedStorage"):WaitForChild("AilePrestige")
	local client = AP:WaitForChild("AzureNetworkClient")
	local dossier = client:FindFirstChild("Modeles")
	if dossier then
		-- Ancienne serie de gabarits : rangee, jamais supprimee
		local arch = game:GetService("ServerStorage"):FindFirstChild("AncienneVersionScripts")
		dossier.Name = "Modeles_Avant" .. os.date("!%H%M%S")
		dossier.Parent = arch
	end
	dossier = Instance.new("Folder")
	dossier.Name = "Modeles"

	-- Octogone
	local octo = finir(prismeOcto(1), "Octogone")

	-- CadreOcto : octogone moins octogone 0,88 (plus haut pour traverser)
	local inter = prismeOcto(3)
	inter.Size = Vector3.new(0.88, 3, 0.88)
	local cadre = finir(operation(GS.SubtractAsync, prismeOcto(1), { inter }), "CadreOcto")

	-- CadreFin : bord de 1,5 % (grandes pieces : rebord de table, sols, plafond)
	local interFin = prismeOcto(3)
	interFin.Size = Vector3.new(0.97, 3, 0.97)
	local cadreFin = finir(operation(GS.SubtractAsync, prismeOcto(1), { interFin }), "CadreFin")

	-- Anneau (axe X, comme un cylindre Roblox) et AnneauFin
	local function faireAnneau(interieur, nom)
		local plein = bloc(Vector3.new(1, 1, 1), CFrame.identity, Enum.PartType.Cylinder)
		local trou = bloc(Vector3.new(3, interieur, interieur), CFrame.identity, Enum.PartType.Cylinder)
		return finir(operation(GS.SubtractAsync, plein, { trou }), nom)
	end
	local anneau = faireAnneau(0.86, "Anneau")
	local anneauFin = faireAnneau(0.97, "AnneauFin")

	-- Gemme : prisme octogonal coupe par la table, 8 facettes de couronne et 8 facettes de pavillon
	local coupes = { demiEspace(Vector3.yAxis, 0.55) }
	-- angle de la NORMALE : couronne a 52 degres (facettes a 38 degres), pavillon a -24 degres (facettes a 66 degres)
	local eC, eP = math.rad(52), math.rad(-24)
	for k = 0, 7 do
		local a = math.rad(k * 45)
		local nC = Vector3.new(math.cos(eC) * math.cos(a), math.sin(eC), math.cos(eC) * math.sin(a))
		table.insert(coupes, demiEspace(nC, nC:Dot(Vector3.new(0.5 * math.cos(a), 0.12, 0.5 * math.sin(a)))))
		local b = a + math.rad(22.5)
		local nP = Vector3.new(math.cos(eP) * math.cos(b), math.sin(eP), math.cos(eP) * math.sin(b))
		table.insert(coupes, demiEspace(nP, nP:Dot(Vector3.new(0.5 * math.cos(b), -0.12, 0.5 * math.sin(b)))))
	end
	-- IntersectAsync coupe par la REUNION des autres pieces : il faut donc couper plan par plan.
	local gemme = prismeOcto(4)
	for _, demi in ipairs(coupes) do
		gemme = operation(GS.IntersectAsync, gemme, { demi })
	end
	gemme = finir(gemme, "Gemme")

	for _, p in ipairs({ octo, cadre, cadreFin, anneau, anneauFin, gemme }) do p.Parent = dossier end
	dossier.Parent = client
	local rapport = {}
	for _, p in ipairs(dossier:GetChildren()) do
		table.insert(rapport, string.format("%s %s taille=%.2f,%.2f,%.2f", p.Name, p.ClassName, p.Size.X, p.Size.Y, p.Size.Z))
	end
	return table.concat(rapport, " | ")
end

return M
