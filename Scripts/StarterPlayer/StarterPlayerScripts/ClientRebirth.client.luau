-- ClientRebirth : fenetre REBIRTH (conditions, progression, avantages, double confirmation) et celebration.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local remotes = RS:WaitForChild("PrestigeRemotes")
local RF_Info, RF_Renaitre, RE_Fete = remotes:WaitForChild("Info"), remotes:WaitForChild("Renaitre"), remotes:WaitForChild("Fete")

local NOIR, NOIR2, OR, GRIS, BLANC, VIOLET, VERT, ROUGE = Color3.fromRGB(14, 13, 18), Color3.fromRGB(30, 28, 36), Color3.fromRGB(226, 186, 92), Color3.fromRGB(140, 140, 150), Color3.fromRGB(240, 236, 228), Color3.fromRGB(190, 120, 255), Color3.fromRGB(90, 200, 120), Color3.fromRGB(220, 70, 80)
local function make(cl, p, parent) local o = Instance.new(cl); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local function coins(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function texte(parent, t, p, maxi)
	local l = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, Text = t, TextColor3 = BLANC }, parent)
	for k, v in pairs(p or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = maxi or 20 }, l)
	return l
end
local function fmt(n) n = math.floor(tonumber(n) or 0); return (tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) end

local gui = make("ScreenGui", { Name = "RebirthGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 40 }, playerGui)
local fen = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.52, 0.74), BackgroundColor3 = NOIR }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(720, 560), MinSize = Vector2.new(320, 320) }, fen)
coins(fen, 16); make("UIStroke", { Color = VIOLET, Thickness = 3 }, fen)
texte(fen, "REBIRTH", { Font = Enum.Font.GothamBlack, TextColor3 = VIOLET, Size = UDim2.new(1, -120, 0, 42), Position = UDim2.fromOffset(20, 10), TextXAlignment = Enum.TextXAlignment.Left }, 40)
local fermer = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(46, 40), Position = UDim2.new(1, -60, 0, 12) }, fen)
coins(fermer, 10)
fermer.MouseButton1Click:Connect(function() gui.Enabled = false end)
local corps = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, -70), Position = UDim2.fromOffset(20, 60) }, fen)

local function barre(y, titre, val, requis)
	texte(corps, ("%s : %s / %s"):format(titre, fmt(val), fmt(requis)), { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, y), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = val >= requis and VERT or BLANC }, 18)
	local f = make("Frame", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, y + 24), BackgroundColor3 = Color3.fromRGB(50, 46, 58) }, corps)
	coins(f, 6)
	local r = make("Frame", { Size = UDim2.fromScale(math.clamp(val / math.max(requis, 1), 0, 1), 1), BackgroundColor3 = val >= requis and VERT or VIOLET }, f)
	coins(r, 6)
end
local confirmation = false
local rendre
rendre = function(info)
	for _, o in ipairs(corps:GetChildren()) do o:Destroy() end
	if not info then texte(corps, "Chargement...", { Size = UDim2.new(1, 0, 0, 24) }) return end
	texte(corps, ("Prestige actuel : %d   ·   bonus d'XP : +%d %%"):format(info.prestige, math.floor(info.bonusActuel * 100 + 0.5)), { Size = UDim2.new(1, 0, 0, 26), TextColor3 = OR, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 22)
	if info.prestige >= info.max then texte(corps, "Prestige maximum atteint. Bravo !", { Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 40), TextColor3 = VERT }, 22) return end
	texte(corps, ("Prochain : %s"):format(info.prochainTitre), { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 32), TextColor3 = VIOLET, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 20)
	barre(64, "Niveau", info.niveau, info.requisNiveau)
	barre(108, "Crédits", info.credits, info.requisCredits)
	texte(corps, ("Tu gagnes : le titre « %s », une aura, +%d %% d'XP au total, l'accès au Grand Palace et une place au classement Prestige."):format(info.prochainTitre, math.floor(info.bonusSuivant * 100 + 0.5)), { Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 154), TextColor3 = BLANC, Font = Enum.Font.GothamMedium, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, 16)
	texte(corps, ("Tu repars au niveau 1 et tu gardes %d %% de tes Crédits (%s). Tes zones, objets, titres et records restent acquis."):format(math.floor(info.garde * 100), fmt(math.floor(info.credits * info.garde))), { Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 202), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, 16)
	local b = make("TextButton", { Text = confirmation and "CONFIRMER LA RENAISSANCE" or "RENAÎTRE", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = NOIR, BackgroundColor3 = info.possible and (confirmation and ROUGE or VIOLET) or Color3.fromRGB(60, 58, 66), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.6, 0, 0, 52), AutoButtonColor = info.possible }, corps)
	coins(b, 12); make("UITextSizeConstraint", { MaxTextSize = 24 }, b)
	if not info.possible then b.Text = "CONDITIONS NON REMPLIES"; b.TextColor3 = GRIS end
	b.MouseButton1Click:Connect(function()
		if not info.possible then return end
		if not confirmation then confirmation = true; rendre(info) return end
		confirmation = false
		local ok, r = pcall(function() return RF_Renaitre:InvokeServer("JE_CONFIRME") end)
		if ok and r and r.ok then gui.Enabled = false else rendre(info) end
	end)
end
local function ouvrir()
	if gui.Enabled then gui.Enabled = false return end
	confirmation = false
	gui.Enabled = true
	rendre(nil)
	local ok, r = pcall(function() return RF_Info:InvokeServer() end)
	if ok and r then rendre(r) end
end
make("BindableEvent", { Name = "OuvrirRebirth" }, playerGui).Event:Connect(ouvrir)

-- celebration (pour tous les joueurs : annonce, seul le joueur concerne a la grande fenetre)
local feteGui = make("ScreenGui", { Name = "RebirthFete", ResetOnSpawn = false, DisplayOrder = 58 }, playerGui)
RE_Fete.OnClientEvent:Connect(function(qui, p)
	local chiffre = CFG.PRESTIGE.CHIFFRES[p] or tostring(p)
	if qui == player then
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(520, 140), BackgroundColor3 = NOIR }, feteGui)
		coins(f, 16); make("UIStroke", { Color = VIOLET, Thickness = 4 }, f)
		texte(f, "RENAISSANCE !", { Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 12), TextColor3 = BLANC, Font = Enum.Font.GothamBlack }, 30)
		texte(f, "PRESTIGE " .. chiffre, { Size = UDim2.new(1, -20, 0, 56), Position = UDim2.fromOffset(10, 50), TextColor3 = VIOLET, Font = Enum.Font.GothamBlack }, 52)
		local sc = make("UIScale", { Scale = 0.3 }, f)
		TweenService:Create(sc, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		local s = make("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.7, PlaybackSpeed = 0.8 }, feteGui); s:Play()
		task.delay(4.5, function() f:Destroy(); s:Destroy() end)
	else
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 120), Size = UDim2.fromOffset(460, 40), BackgroundColor3 = NOIR }, feteGui)
		coins(f, 10); make("UIStroke", { Color = VIOLET, Thickness = 2 }, f)
		texte(f, ("%s vient d'atteindre le Prestige %s !"):format(qui.DisplayName, chiffre), { Size = UDim2.new(1, -16, 0.7, 0), Position = UDim2.fromScale(0.02, 0.15), TextColor3 = VIOLET }, 18)
		task.delay(4, function() f:Destroy() end)
	end
end)
