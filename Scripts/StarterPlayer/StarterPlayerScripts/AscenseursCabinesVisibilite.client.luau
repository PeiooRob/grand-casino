-- AscenseursCabinesVisibilite (J1, D-76) : chaque joueur ne voit que les cabines de SON etage.
-- A travers la cage vitree, on ne voit donc jamais 5 cabines empilees. Masquage LOCAL seulement :
-- LocalTransparencyModifier et lumieres "Desactivee" (GestionLumieres). Aucune collision, aucun acces modifies.
-- Tout personnage (joueur ou non) qui se trouve dans une cabine masquee est masque aussi : pas d'avatar flottant.
local Players = game:GetService("Players")
local joueur = Players.LocalPlayer
local dossier = workspace:WaitForChild("GrandCasino"):WaitForChild("AscenseursCabines")
local jumelles = dossier:WaitForChild("Jumelles")
local PERIODE = 0.25
local INTERIEUR = Vector3.new(7.2, 9.2, 7.2) -- volume interieur d'une cabine (sans le seuil)

local function niveauDe(y)
	if y < 18 then return 0 elseif y < 38 then return 1 elseif y < 58 then return 2 elseif y < 78 then return 3 else return 4 end
end

local etatCabine = {} -- [Model] = visible (bool)
local function appliquerCabine(cab, visible)
	if etatCabine[cab] == visible then return end
	etatCabine[cab] = visible
	local m = visible and 0 or 1
	for _, d in ipairs(cab:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
			d.LocalTransparencyModifier = m
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
			d.Enabled = visible
		elseif d:IsA("Light") then
			d:SetAttribute("Desactivee", (not visible) or nil)
			if not visible then d.Enabled = false end
		end
	end
end

local masques = {} -- [Model personnage] = { gui = {[BillboardGui] = Enabled}, nom = DisplayDistanceType }
local function masquerPerso(perso, masquer)
	local e = masques[perso]
	if masquer and not e then
		e = { gui = {} }
		masques[perso] = e
		for _, d in ipairs(perso:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1
			elseif d:IsA("BillboardGui") then e.gui[d] = d.Enabled; d.Enabled = false end
		end
		local h = perso:FindFirstChildOfClass("Humanoid")
		if h then e.nom = h.DisplayDistanceType; h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	elseif not masquer and e then
		masques[perso] = nil
		for _, d in ipairs(perso:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 0 end
		end
		for g, v in pairs(e.gui) do if g.Parent then g.Enabled = v end end
		local h = perso:FindFirstChildOfClass("Humanoid")
		if h and e.nom then h.DisplayDistanceType = e.nom end
	end
end

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

while true do
	task.wait(PERIODE)
	local perso = joueur.Character
	local hrp = perso and perso:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	local ref = (hrp and hrp.Position) or (cam and cam.CFrame.Position)
	if ref then
		local monNiveau = niveauDe(ref.Y)
		local dedans = {}
		params.FilterDescendantsInstances = { dossier, perso }
		for _, cab in ipairs(jumelles:GetChildren()) do
			if cab:IsA("Model") then
				local visible = cab:GetAttribute("Niveau") == monNiveau
				appliquerCabine(cab, visible)
				local plancher = cab:FindFirstChild("Plancher")
				if not visible and plancher then
					-- interieur de la cabine seulement (le seuil et le palier ne sont pas concernes)
					local cf = plancher.CFrame * CFrame.new(0, 4.35, 0)
					for _, p in ipairs(workspace:GetPartBoundsInBox(cf, INTERIEUR, params)) do
						local m = p:FindFirstAncestorWhichIsA("Model")
						while m and not m:FindFirstChildOfClass("Humanoid") do m = m:FindFirstAncestorWhichIsA("Model") end
						local racine = m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
						if racine and not dedans[m] then
							local l = cf:PointToObjectSpace(racine.Position)
							if math.abs(l.X) <= 3.5 and math.abs(l.Z) <= 3.5 and math.abs(l.Y) <= 4.6 then dedans[m] = true end
						end
					end
				end
			end
		end
		for m in pairs(dedans) do masquerPerso(m, true) end
		for m in pairs(masques) do
			if not m.Parent then masques[m] = nil
			elseif not dedans[m] then masquerPerso(m, false) end
		end
	end
end
