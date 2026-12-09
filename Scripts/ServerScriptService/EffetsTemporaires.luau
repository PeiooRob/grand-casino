-- EffetsTemporaires : effets de 24 h (traînee doree, badge dore), titres et emotes obtenus.
-- Publie des attributs sur le joueur (affichage) et pose la traînee sur le personnage tant qu'elle est active.
local Players = game:GetService("Players")
local Profils = require(script.Parent:WaitForChild("Profils"))
local CFG_TITRES = require(game:GetService("ReplicatedStorage"):WaitForChild("CasinoConfig"))
local M = {}

local function trainee(player, active)
	local ch = player.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local t = hrp:FindFirstChild("TraineeOr")
	if active and not t then
		local a0 = Instance.new("Attachment"); a0.Name = "TraineeHaut"; a0.Position = Vector3.new(0, 0.9, 0); a0.Parent = hrp
		local a1 = Instance.new("Attachment"); a1.Name = "TraineeBas"; a1.Position = Vector3.new(0, -0.9, 0); a1.Parent = hrp
		t = Instance.new("Trail"); t.Name = "TraineeOr"; t.Attachment0 = a0; t.Attachment1 = a1; t.Lifetime = 0.6; t.LightEmission = 0.6
		t.Color = ColorSequence.new(Color3.fromRGB(255, 220, 120), Color3.fromRGB(200, 140, 40))
		t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		t.WidthScale = NumberSequence.new(1, 0.2)
		t.Parent = hrp
	elseif not active and t then
		t:Destroy()
		for _, n in ipairs({ "TraineeHaut", "TraineeBas" }) do local a = hrp:FindFirstChild(n); if a then a:Destroy() end end
	end
end

function M.Publier(player)
	local d = Profils.Donnees(player)
	if not d or not player.Parent then return end
	local t = type(d.Temporaires) == "table" and d.Temporaires or {}
	local maintenant = os.time()
	player:SetAttribute("CasinoTraineeFin", (t.traineeOr or 0) > maintenant and t.traineeOr or nil)
	player:SetAttribute("CasinoBadgeOrFin", (t.badgeOr or 0) > maintenant and t.badgeOr or nil)
	local titre = (type(d.TitreActif) == "string" and d.TitreActif ~= "") and d.TitreActif or nil
	-- "__aucun" : le joueur a choisi de ne pas afficher de titre
	local aucun = titre == "__aucun"
	if aucun then titre = nil end
	-- titre payant : affiche seulement si la possession a ete verifiee aupres de Roblox pendant cette session (script Titres)
	local payant
	for _, t in ipairs((CFG_TITRES.TITRES and CFG_TITRES.TITRES.payants) or {}) do if t.nom == titre then payant = t end end
	if payant and not ("," .. (player:GetAttribute("TitresPayes") or "") .. ","):find("," .. payant.id .. ",", 1, true) then titre, payant = nil, nil end
	if not titre and not aucun then for k, v in pairs(type(d.Titres) == "table" and d.Titres or {}) do titre = type(k) == "string" and k or v end end
	player:SetAttribute("CasinoTitreSpecial", titre)
	player:SetAttribute("CasinoTitreStyle", payant and payant.style or nil)
	local em = {}
	for k in pairs(type(d.Emotes) == "table" and d.Emotes or {}) do em[#em + 1] = k end
	player:SetAttribute("CasinoEmotes", #em > 0 and table.concat(em, ",") or nil)
	trainee(player, (t.traineeOr or 0) > maintenant)
	-- aura de prestige (couleur selon le prestige)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		local p = d.Prestige or 0
		local aura = hrp:FindFirstChild("AuraPrestige")
		if p > 0 then
			local CFG = require(game:GetService("ReplicatedStorage"):WaitForChild("CasinoConfig"))
			local col = CFG.PRESTIGE.AURAS[math.min(p, #CFG.PRESTIGE.AURAS)]
			if not aura then
				aura = Instance.new("ParticleEmitter"); aura.Name = "AuraPrestige"
				aura.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				aura.Rate = 10 + 4 * math.min(p, 5); aura.Lifetime = NumberRange.new(1.2, 1.8); aura.Speed = NumberRange.new(0.6, 1.4)
				aura.SpreadAngle = Vector2.new(180, 180); aura.LightEmission = 0.7
				aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
				aura.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
				aura.Parent = hrp
			end
			aura.Color = ColorSequence.new(col, Color3.new(1, 1, 1))
		elseif aura then aura:Destroy() end
	end
end

Profils.AuChargement(function(player)
	M.Publier(player)
	player.CharacterAdded:Connect(function() task.wait(1); M.Publier(player) end)
end)
task.spawn(function()
	while true do
		task.wait(30)
		for _, p in ipairs(Players:GetPlayers()) do pcall(M.Publier, p) end
	end
end)
return M
