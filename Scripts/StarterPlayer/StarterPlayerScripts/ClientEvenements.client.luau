-- ClientEvenements : bandeau d'evenement (sous l'objectif) et fenetre EVENEMENTS (bonus, defi communautaire, tournoi).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = RS:WaitForChild("EvenementsRemotes")
local RF_Etat, RF_Reclamer, RE_Maj = remotes:WaitForChild("Etat"), remotes:WaitForChild("Reclamer"), remotes:WaitForChild("Maj")

local NOIR, NOIR2, OR, GRIS, BLANC, VERT, MAG = Color3.fromRGB(14, 13, 18), Color3.fromRGB(30, 28, 36), Color3.fromRGB(226, 186, 92), Color3.fromRGB(140, 140, 150), Color3.fromRGB(240, 236, 228), Color3.fromRGB(90, 200, 120), Color3.fromRGB(230, 60, 200)
local function make(cl, p, parent) local o = Instance.new(cl); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local function coins(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function texte(parent, t, p, maxi)
	local l = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, Text = t, TextColor3 = BLANC }, parent)
	for k, v in pairs(p or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = maxi or 18 }, l)
	return l
end
local function fmt(n) n = math.floor(tonumber(n) or 0); return (tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) end
local function duree(s) s = math.max(0, math.floor(s)); local j = s // 86400; local h = (s % 86400) // 3600; local m = (s % 3600) // 60; return j > 0 and ("%d j %d h"):format(j, h) or ("%d h %02d min"):format(h, m) end

local etat, recuA = nil, 0
local function charger()
	local ok, r = pcall(function() return RF_Etat:InvokeServer() end)
	if ok and r then etat = r; recuA = os.time() end
end

-- ===== bandeau =====
local hud = playerGui:WaitForChild("CasinoHud", 20)
local racine = hud and hud:WaitForChild("Racine", 5)
local band = make("TextButton", { Name = "Evenement", Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(418, 72), Size = UDim2.fromOffset(330, 34), BackgroundColor3 = Color3.fromRGB(40, 12, 44), BackgroundTransparency = 0.1 }, racine or playerGui)
coins(band, 8); make("UIStroke", { Color = MAG, Thickness = 2 }, band)
local bandT = texte(band, "", { Size = UDim2.new(1, -16, 1, -8), Position = UDim2.fromOffset(8, 4), TextColor3 = Color3.fromRGB(255, 190, 245), Font = Enum.Font.GothamBlack }, 15)
local function majBandeau()
	if not etat then bandT.Text = "ÉVÉNEMENTS"; return end
	local passe = os.time() - recuA
	if etat.weekend then bandT.Text = ("⚡ WEEK-END XP ×%.1f  ·  encore %s"):format(etat.multXp, duree(etat.finWeekend - passe))
	elseif etat.heureNeon then bandT.Text = "⚡ HEURE NÉON : +25 % DE CRÉDITS"
	else bandT.Text = ("🏆 TOURNOI %s  ·  fin dans %s"):format(string.upper(etat.tournoi.nomJeu), duree(etat.finSemaine - passe)) end
end

-- ===== fenetre =====
local gui = make("ScreenGui", { Name = "EvenementsGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 40 }, playerGui)
local fen = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.62, 0.8), BackgroundColor3 = NOIR }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(860, 620), MinSize = Vector2.new(320, 320) }, fen)
coins(fen, 16); make("UIStroke", { Color = MAG, Thickness = 3 }, fen)
texte(fen, "ÉVÉNEMENTS", { Font = Enum.Font.GothamBlack, TextColor3 = MAG, Size = UDim2.new(1, -120, 0, 40), Position = UDim2.fromOffset(20, 10), TextXAlignment = Enum.TextXAlignment.Left }, 38)
local fermer = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(46, 40), Position = UDim2.new(1, -60, 0, 12) }, fen)
coins(fermer, 10)
fermer.MouseButton1Click:Connect(function() gui.Enabled = false end)
local corps = make("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, -70), Position = UDim2.fromOffset(20, 60), ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0 }, fen)
make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, corps)
local function bloc(ordre, h)
	local f = make("Frame", { Size = UDim2.new(1, -8, 0, h), BackgroundColor3 = NOIR2, LayoutOrder = ordre }, corps)
	coins(f, 10)
	return f
end
local function bouton(parent, t, actif, pos, fn)
	local b = make("TextButton", { Text = t, Font = Enum.Font.GothamBlack, TextScaled = true, Size = UDim2.new(0.3, 0, 0, 32), Position = pos, BackgroundColor3 = actif and OR or Color3.fromRGB(60, 58, 66), TextColor3 = actif and NOIR or GRIS, AutoButtonColor = actif }, parent)
	coins(b, 8); make("UITextSizeConstraint", { MaxTextSize = 16 }, b)
	if actif then b.MouseButton1Click:Connect(fn) end
	return b
end
local rendre
rendre = function()
	for _, o in ipairs(corps:GetChildren()) do if not o:IsA("UIListLayout") then o:Destroy() end end
	if not etat then texte(corps, "Chargement...", { Size = UDim2.new(1, 0, 0, 24) }) return end
	local passe = os.time() - recuA
	-- bonus actifs
	local b1 = bloc(1, 84)
	texte(b1, "Bonus en cours", { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(12, 8), TextColor3 = OR, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 20)
	texte(b1, etat.weekend and ("⚡ Week-end XP ×%.1f — encore %s"):format(etat.multXp, duree(etat.finWeekend - passe)) or "Week-end XP ×1.5 : chaque samedi et dimanche", { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 34), TextColor3 = etat.weekend and VERT or GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, 16)
	texte(b1, etat.heureNeon and "⚡ Heure néon en cours : +25 % de Crédits au Neon District" or ("Heure néon : +25 %% de Crédits au Neon District, chaque soir de %d h à %d h"):format(etat.heureNeonDebut, etat.heureNeonFin), { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 56), TextColor3 = etat.heureNeon and VERT or GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, 16)
	-- defi communautaire
	local c = etat.communaute
	local b2 = bloc(2, 128)
	texte(b2, "Défi communautaire de la semaine", { Size = UDim2.new(0.68, 0, 0, 24), Position = UDim2.fromOffset(12, 8), TextColor3 = OR, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 20)
	texte(b2, ("Tous ensemble : %s / %s parties"):format(fmt(c.total), fmt(c.but)), { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 36), TextXAlignment = Enum.TextXAlignment.Left }, 16)
	local fd = make("Frame", { Size = UDim2.new(1, -24, 0, 12), Position = UDim2.fromOffset(12, 60), BackgroundColor3 = Color3.fromRGB(50, 46, 58) }, b2); coins(fd, 6)
	local rp = make("Frame", { Size = UDim2.fromScale(math.clamp(c.total / math.max(c.but, 1), 0, 1), 1), BackgroundColor3 = MAG }, fd); coins(rp, 6)
	texte(b2, ("Ta participation : %d / %d parties  ·  Récompense : %s Crédits + titre « %s »"):format(c.mesParties, c.min, fmt(c.credits), c.titre), { Size = UDim2.new(0.66, 0, 0, 36), Position = UDim2.fromOffset(12, 80), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 15)
	bouton(b2, c.reclame and "Réclamé" or "Réclamer", c.reclamable, UDim2.new(0.68, 0, 0, 84), function()
		local ok, r = pcall(function() return RF_Reclamer:InvokeServer("communaute") end)
		charger(); rendre()
	end)
	-- tournoi
	local t = etat.tournoi
	local h = 150 + #t.top * 24
	local b3 = bloc(3, h)
	texte(b3, ("Tournoi de la semaine : %s"):format(t.nomJeu), { Size = UDim2.new(0.7, 0, 0, 24), Position = UDim2.fromOffset(12, 8), TextColor3 = OR, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 20)
	texte(b3, ("Fin dans %s  ·  Entrée gratuite : ton meilleur score de la semaine compte."):format(duree(etat.finSemaine - passe)), { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 36), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, 15)
	texte(b3, ("Prix : 1er %s · 2e %s · 3e %s · 4e à 10e %s · participation %s Crédits  (+ titre « %s » au 1er)"):format(fmt(t.prix[1]), fmt(t.prix[2]), fmt(t.prix[3]), fmt(t.prixTop10), fmt(t.participation), t.titre), { Size = UDim2.new(1, -20, 0, 36), Position = UDim2.fromOffset(12, 58), TextColor3 = BLANC, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 15)
	texte(b3, ("Ton meilleur score : %s"):format(fmt(t.monMeilleur)), { Size = UDim2.new(0.6, 0, 0, 22), Position = UDim2.fromOffset(12, 98), TextColor3 = MAG, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 18)
	bouton(b3, t.precedentReclamable and "Prix semaine passée" or "Rien à réclamer", t.precedentReclamable, UDim2.new(0.68, 0, 0, 96), function()
		local ok, r = pcall(function() return RF_Reclamer:InvokeServer("tournoi") end)
		charger(); rendre()
	end)
	if #t.top == 0 then texte(b3, "Aucun score pour l'instant : sois le premier !", { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 126), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 15) end
	for i, e in ipairs(t.top) do
		local col = ({ Color3.fromRGB(240, 200, 90), Color3.fromRGB(200, 204, 214), Color3.fromRGB(205, 130, 70) })[i] or BLANC
		texte(b3, ("%d.  %s   —   %s"):format(i, e.nom, fmt(e.score)), { Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 126 + (i - 1) * 24), TextColor3 = (e.id == player.UserId) and MAG or col, TextXAlignment = Enum.TextXAlignment.Left }, 16)
	end
end
local function ouvrir()
	if gui.Enabled then gui.Enabled = false return end
	gui.Enabled = true
	rendre()
	task.spawn(function() charger(); if gui.Enabled then rendre() end; majBandeau() end)
end
band.MouseButton1Click:Connect(ouvrir)
make("BindableEvent", { Name = "OuvrirEvenements" }, playerGui).Event:Connect(ouvrir)
RE_Maj.OnClientEvent:Connect(function() task.spawn(function() charger(); majBandeau(); if gui.Enabled then rendre() end end) end)
task.spawn(function()
	task.wait(3)
	charger()
	while true do majBandeau(); task.wait(30) end
end)
