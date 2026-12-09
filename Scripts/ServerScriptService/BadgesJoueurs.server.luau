-- BadgesJoueurs : nom + titre de niveau au-dessus de la tete de chaque joueur (couleur du rang).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))

local COULEURS = {}
for _, r in ipairs(CFG.RANGS or {}) do COULEURS[r.Nom] = r.Couleur end

local function badge(player, ch)
	local tete = ch:WaitForChild("Head", 10)
	local hum = ch:FindFirstChildOfClass("Humanoid")
	if not tete then return end
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	local ancien = tete:FindFirstChild("BadgeRang"); if ancien then ancien:Destroy() end
	local g = Instance.new("BillboardGui"); g.Name = "BadgeRang"; g.Size = UDim2.fromOffset(220, 52); g.StudsOffset = Vector3.new(0, 2.6, 0); g.MaxDistance = 70; g.LightInfluence = 0; g.Parent = tete
	local nom = Instance.new("TextLabel"); nom.Name = "Nom"; nom.Size = UDim2.new(1, 0, 0.55, 0); nom.BackgroundTransparency = 1; nom.Font = Enum.Font.GothamBold; nom.TextScaled = true
	nom.TextColor3 = Color3.new(1, 1, 1); nom.TextStrokeTransparency = 0.4; nom.Text = player.DisplayName; nom.Parent = g
	local rang = Instance.new("TextLabel"); rang.Name = "Rang"; rang.Size = UDim2.new(1, 0, 0.42, 0); rang.Position = UDim2.fromScale(0, 0.58); rang.BackgroundTransparency = 1; rang.Font = Enum.Font.GothamBlack; rang.TextScaled = true
	rang.TextStrokeTransparency = 0.5; rang.Parent = g
	local trait = nom:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", nom)
	-- ligne du titre payant (au-dessus du nom) : degrade de sa couleur, reflet anime cote client pour les styles "anime"
	local tp = Instance.new("TextLabel"); tp.Name = "TitrePaye"; tp.BackgroundTransparency = 1; tp.Font = Enum.Font.GothamBlack; tp.TextScaled = true
	tp.TextColor3 = Color3.new(1, 1, 1); tp.Visible = false; tp.Size = UDim2.new(1, 0, 0.36, 0); tp.Parent = g
	local tpTrait = Instance.new("UIStroke"); tpTrait.Thickness = 2; tpTrait.Parent = tp
	local tpGrad = Instance.new("UIGradient"); tpGrad.Rotation = 90; tpGrad.Parent = tp
	local function maj()
		local r = player:GetAttribute("CasinoRang") or "Rookie"
		local n = player:GetAttribute("CasinoNiveau") or 1
		local titre = player:GetAttribute("CasinoTitreSpecial")
		local style = player:GetAttribute("CasinoTitreStyle")
		local st = style and CFG.TITRES and CFG.TITRES.styles[style]
		if st and titre then
			g.Size = UDim2.fromOffset(260, 90)
			tp.Visible = true; tp.Text = (st.prefixe or "") .. titre
			tpTrait.Color = st.contour
			tp:SetAttribute("Anime", st.anime == true)
			if st.anime then
				tpGrad.Rotation = 20
				tpGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, st.bas), ColorSequenceKeypoint.new(0.42, st.haut), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.58, st.haut), ColorSequenceKeypoint.new(1, st.bas) })
			else
				tpGrad.Rotation = 90; tpGrad.Offset = Vector2.new()
				tpGrad.Color = ColorSequence.new(st.haut, st.bas)
			end
			nom.Position = UDim2.fromScale(0, 0.37); nom.Size = UDim2.new(1, 0, 0.34, 0)
			rang.Position = UDim2.fromScale(0, 0.73); rang.Size = UDim2.new(1, 0, 0.26, 0)
			rang.Text = ("%s  ·  Niv. %d"):format(r, n)
		else
			g.Size = UDim2.fromOffset(220, 52)
			tp.Visible = false
			nom.Position = UDim2.fromScale(0, 0); nom.Size = UDim2.new(1, 0, 0.55, 0)
			rang.Position = UDim2.fromScale(0, 0.58); rang.Size = UDim2.new(1, 0, 0.42, 0)
			rang.Text = (titre and (titre .. "  ·  ") or "") .. ("%s  ·  Niv. %d"):format(r, n)
		end
		rang.TextColor3 = COULEURS[r] or Color3.fromRGB(200, 200, 210)
		-- badge dore (recompense du calendrier, 24 h)
		local fin = player:GetAttribute("CasinoBadgeOrFin")
		local dore = fin and fin > os.time()
		local cour = player:GetAttribute("CasinoCouronne")
		local prefixe = cour and ({ "👑 ", "🥈 ", "🥉 " })[cour] or ""
		nom.Text = prefixe .. (dore and ("★ " .. player.DisplayName .. " ★") or player.DisplayName)
		nom.TextColor3 = dore and Color3.fromRGB(255, 214, 110) or Color3.new(1, 1, 1)
		trait.Color = dore and Color3.fromRGB(90, 60, 10) or Color3.new(0, 0, 0)
		trait.Thickness = dore and 2 or 1
	end
	maj()
	for _, at in ipairs({ "CasinoRang", "CasinoNiveau", "CasinoTitreSpecial", "CasinoTitreStyle", "CasinoBadgeOrFin", "CasinoCouronne" }) do player:GetAttributeChangedSignal(at):Connect(maj) end
end
local function brancher(player)
	player.CharacterAdded:Connect(function(ch) badge(player, ch) end)
	if player.Character then task.spawn(badge, player, player.Character) end
end
Players.PlayerAdded:Connect(brancher)
for _, p in ipairs(Players:GetPlayers()) do brancher(p) end
