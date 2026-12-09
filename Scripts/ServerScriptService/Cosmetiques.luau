-- Cosmetiques : construit sur le personnage les objets equipes (lunettes, montre, costumes, effet lumineux).
-- Purement visuel : aucun avantage de jeu.
local Profils = require(script.Parent:WaitForChild("Profils"))
local M = {}
local GOLD = Color3.fromRGB(212, 175, 55)

local function partie(dossier, nom, taille, couleur, materiau)
	local p = Instance.new("Part")
	p.Name = nom; p.Size = taille; p.Color = couleur; p.Material = materiau or Enum.Material.SmoothPlastic
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = dossier
	return p
end
local function fixer(p, base, decalage)
	p.CFrame = base.CFrame * decalage
	local w = Instance.new("WeldConstraint"); w.Part0 = base; w.Part1 = p; w.Parent = p
end

local FAB = {}

FAB.lunettes = function(char, dossier)
	local tete = char:FindFirstChild("Head")
	if not tete then return end
	local zf = -(tete.Size.Z / 2) - 0.03
	for _, x in ipairs({ -0.3, 0.3 }) do
		fixer(partie(dossier, "CadreLunettes", Vector3.new(0.56, 0.4, 0.05), GOLD, Enum.Material.Metal), tete, CFrame.new(x, 0.1, zf))
		local l = partie(dossier, "Lentille", Vector3.new(0.46, 0.3, 0.05), Color3.fromRGB(14, 14, 18), Enum.Material.Glass)
		l.Reflectance = 0.25
		fixer(l, tete, CFrame.new(x, 0.1, zf - 0.03))
	end
	fixer(partie(dossier, "PontLunettes", Vector3.new(0.16, 0.07, 0.06), GOLD, Enum.Material.Metal), tete, CFrame.new(0, 0.16, zf))
	for _, s in ipairs({ -1, 1 }) do
		fixer(partie(dossier, "BrancheLunettes", Vector3.new(0.05, 0.05, tete.Size.Z * 0.9), GOLD, Enum.Material.Metal), tete, CFrame.new(s * (tete.Size.X / 2 + 0.02), 0.14, 0))
	end
end

FAB.montre_luxe = function(char, dossier)
	local bras = char:FindFirstChild("LeftLowerArm")      -- R15 : poignet = bas de l'avant-bras
	local dec
	if bras then
		dec = CFrame.new(0, -bras.Size.Y / 2 + 0.22, 0)
	else
		bras = char:FindFirstChild("Left Arm")            -- R6
		if not bras then return end
		dec = CFrame.new(0, -0.75, 0)
	end
	fixer(partie(dossier, "Bracelet", Vector3.new(bras.Size.X + 0.1, 0.24, bras.Size.Z + 0.1), GOLD, Enum.Material.Metal), bras, dec)
	local x = -(bras.Size.X / 2 + 0.07)
	fixer(partie(dossier, "Cadran", Vector3.new(0.08, 0.4, 0.4), Color3.fromRGB(14, 14, 18), Enum.Material.Glass), bras, dec * CFrame.new(x, 0, 0))
	fixer(partie(dossier, "Repere", Vector3.new(0.05, 0.24, 0.07), Color3.fromRGB(255, 214, 120), Enum.Material.Neon), bras, dec * CFrame.new(x - 0.04, 0.03, 0))
end

FAB.effet_lumineux = function(char, dossier)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local base = partie(dossier, "SourceEtincelles", Vector3.new(0.4, 0.4, 0.4), GOLD)
	base.Transparency = 1
	fixer(base, hrp, CFrame.new(0, 0.5, 0))
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "Etincelles"
	pe.Color = ColorSequence.new(Color3.fromRGB(255, 226, 120), Color3.fromRGB(255, 255, 255))
	pe.LightEmission = 1
	pe.Rate = 24
	pe.Lifetime = NumberRange.new(1, 1.7)
	pe.Speed = NumberRange.new(1, 3)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Acceleration = Vector3.new(0, 2.5, 0)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	pe.Parent = base
end

-- Aura de Rubis (recompense exclusive de l'epreuve du Coeur de Rubis) : six fragments de rubis en orbite,
-- etincelles rouges et dorees. Les fragments sont tenus par des Motor6D que chaque client fait tourner (ClientAuraRubis).
FAB.aura_rubis = function(char, dossier)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local sol = -((hum and hum.HipHeight or 2) + hrp.Size.Y / 2) + 0.08
	local f = Instance.new("Folder"); f.Name = "AuraRubis"; f.Parent = dossier
	local ap = game:GetService("ReplicatedStorage"):FindFirstChild("AilePrestige")
	local modele = ap and ap:FindFirstChild("ModelesPrism") and ap.ModelesPrism:FindFirstChild("CristalRubisPointe")
	local function leger(p)
		p.Anchored = false; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.CastShadow = false
	end
	-- huit fragments de rubis en orbite, sur deux hauteurs
	local N = 8
	for i = 1, N do
		local p
		if modele then
			p = modele:Clone()
			p.Size = p.Size * ((i % 2 == 0 and 0.62 or 0.86) / p.Size.Y)
		else
			p = Instance.new("Part"); p.Size = Vector3.new(0.25, 0.7, 0.25)
		end
		p.Name = "FragmentRubis"
		p.Material = Enum.Material.Neon
		p.Color = (i % 2 == 0) and Color3.fromRGB(255, 50, 90) or Color3.fromRGB(200, 10, 50)
		leger(p)
		p.Parent = f
		local an = (i - 1) / N * math.pi * 2
		local h = (i % 2 == 0) and 0.8 or -0.25
		local m = Instance.new("Motor6D")
		m.Name = "Orbite"; m.Part0 = hrp; m.Part1 = p
		m.C0 = CFrame.new(math.cos(an) * 2.5, h, math.sin(an) * 2.5)
		m:SetAttribute("Angle", an); m:SetAttribute("Hauteur", h)
		m.Parent = p
	end
	-- halo d'or au sol : anneau de segments lumineux, tenu par un Motor6D que chaque client fait tourner
	local centre = Instance.new("Part")
	centre.Name = "HaloRubis"; centre.Size = Vector3.new(4.4, 0.05, 4.4); centre.Transparency = 1
	leger(centre)
	centre.Parent = f
	local mh = Instance.new("Motor6D")
	mh.Name = "Halo"; mh.Part0 = hrp; mh.Part1 = centre; mh.C0 = CFrame.new(0, sol, 0)
	mh:SetAttribute("Sol", sol)
	mh.Parent = centre
	for k = 1, 20 do
		local s = Instance.new("Part")
		s.Name = "SegmentHalo"; s.Size = Vector3.new(0.62, 0.05, 0.07)
		s.Material = Enum.Material.Neon
		s.Color = (k % 5 == 0) and Color3.fromRGB(255, 60, 100) or Color3.fromRGB(255, 205, 120)
		s.Transparency = (k % 5 == 0) and 0.05 or 0.3
		leger(s)
		s.Parent = f
		local w = Instance.new("Weld")
		w.Part0 = centre; w.Part1 = s
		w.C0 = CFrame.Angles(0, (k - 1) / 20 * math.pi * 2, 0) * CFrame.new(0, 0, -2.05)
		w.Parent = s
	end
	-- poussiere d'or qui monte doucement depuis le halo
	local po = Instance.new("ParticleEmitter")
	po.Name = "PoussiereOr"
	po.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	po.Color = ColorSequence.new(Color3.fromRGB(255, 225, 160), Color3.fromRGB(255, 120, 150))
	po.LightEmission = 1; po.Rate = 10
	po.Shape = Enum.ParticleEmitterShape.Box; po.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	po.Lifetime = NumberRange.new(1.6, 2.6)
	po.Speed = NumberRange.new(0.2, 0.6)
	po.EmissionDirection = Enum.NormalId.Top
	po.Acceleration = Vector3.new(0, 1.2, 0)
	po.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(1, 0) })
	po.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	po.Parent = centre
	-- etincelles rouges et dorees au centre, et une lueur rubis
	local base = partie(dossier, "AuraRubisSource", Vector3.new(0.3, 0.3, 0.3), GOLD)
	base.Transparency = 1
	fixer(base, hrp, CFrame.new(0, -1.4, 0))
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "EtincellesRubis"
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(Color3.fromRGB(255, 60, 100), Color3.fromRGB(255, 210, 130))
	pe.LightEmission = 1; pe.Rate = 18
	pe.Lifetime = NumberRange.new(1.2, 2)
	pe.Speed = NumberRange.new(0.6, 1.6)
	pe.SpreadAngle = Vector2.new(30, 30)
	pe.Acceleration = Vector3.new(0, 1.8, 0)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	pe.Parent = base
	local pl = Instance.new("PointLight")
	pl.Color = Color3.fromRGB(255, 40, 80); pl.Brightness = 1; pl.Range = 9; pl.Shadows = false
	pl.Parent = base
end
local function costume(char, dossier, premium)
	local torse = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not torse then return end
	local s = torse.Size
	local av = -(s.Z / 2 + 0.08)
	fixer(partie(dossier, "Veste", Vector3.new(s.X + 0.12, s.Y + 0.02, s.Z + 0.12), premium and Color3.fromRGB(16, 16, 20) or Color3.fromRGB(28, 28, 34), Enum.Material.Fabric), torse, CFrame.new())
	fixer(partie(dossier, "Col", Vector3.new(s.X * 0.42, 0.16, 0.08), Color3.fromRGB(240, 236, 226)), torse, CFrame.new(0, s.Y / 2 - 0.15, av))
	fixer(partie(dossier, "Cravate", Vector3.new(0.22, s.Y * 0.55, 0.06), premium and GOLD or Color3.fromRGB(190, 150, 40), Enum.Material.Metal), torse, CFrame.new(0, s.Y / 2 - 0.15 - s.Y * 0.3, av))
	if premium then
		for _, sg in ipairs({ -1, 1 }) do
			fixer(partie(dossier, "Revers", Vector3.new(0.14, s.Y * 0.7, 0.06), GOLD, Enum.Material.Metal), torse, CFrame.new(sg * s.X * 0.28, 0, av))
		end
		fixer(partie(dossier, "Liseret", Vector3.new(s.X + 0.14, 0.1, s.Z + 0.14), GOLD, Enum.Material.Metal), torse, CFrame.new(0, -s.Y / 2 + 0.05, 0))
		fixer(partie(dossier, "Pochette", Vector3.new(0.3, 0.2, 0.06), Color3.fromRGB(255, 244, 214), Enum.Material.Neon), torse, CFrame.new(s.X * 0.32, s.Y * 0.2, av))
	end
end
FAB.costume_elegant = function(char, dossier) costume(char, dossier, false) end
FAB.costume_premium = function(char, dossier) costume(char, dossier, true) end

-- (re)construit tous les objets equipes sur le personnage actuel
function M.Appliquer(player)
	local char = player.Character
	local d = Profils.Donnees(player)
	if not char or not d then return end
	local ancien = char:FindFirstChild("CasinoCosmetiques")
	if ancien then ancien:Destroy() end
	local dossier = Instance.new("Folder")
	dossier.Name = "CasinoCosmetiques"
	dossier.Parent = char
	for id, actif in pairs(d.Equipe) do
		local f = FAB[id]
		if actif and f then
			local ok, err = pcall(f, char, dossier)
			if not ok then warn("[Cosmetiques] " .. id .. " : " .. tostring(err)) end
		end
	end
end

return M
