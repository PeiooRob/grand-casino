-- ClientAscenseurs : panneau de choix d'etage et fondu d'arrivee.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local remotes = RS:WaitForChild("AscenseurRemotes")
local NOIR, NOIR2, OR, GRIS, BLANC = Color3.fromRGB(14, 13, 18), Color3.fromRGB(30, 28, 36), Color3.fromRGB(226, 186, 92), Color3.fromRGB(140, 140, 150), Color3.fromRGB(240, 236, 228)
local function make(cl, p, parent) local o = Instance.new(cl); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local gui = make("ScreenGui", { Name = "AscenseurGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 45 }, player:WaitForChild("PlayerGui"))
local fen = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 420), BackgroundColor3 = NOIR }, gui)
make("UICorner", { CornerRadius = UDim.new(0, 16) }, fen); make("UIStroke", { Color = OR, Thickness = 3 }, fen)
make("UISizeConstraint", { MaxSize = Vector2.new(360, 420), MinSize = Vector2.new(260, 320) }, fen)
local titre = make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -80, 0, 40), Position = UDim2.fromOffset(18, 10), Font = Enum.Font.GothamBlack, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR, Text = "ASCENSEUR" }, fen)
local fermer = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(42, 38), Position = UDim2.new(1, -56, 0, 12) }, fen)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, fermer)
fermer.MouseButton1Click:Connect(function() gui.Enabled = false end)
local liste = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -36, 1, -70), Position = UDim2.fromOffset(18, 60) }, fen)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, liste)
local enCours = false
remotes:WaitForChild("Ouvrir").OnClientEvent:Connect(function(asc, ici, etages)
	for _, o in ipairs(liste:GetChildren()) do if o:IsA("TextButton") then o:Destroy() end end
	for i = #etages, 1, -1 do
		local e = etages[i]
		local estIci = e.niveau == ici
		local b = make("TextButton", { LayoutOrder = #etages - i, Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = estIci and Color3.fromRGB(60, 50, 30) or NOIR2, AutoButtonColor = e.ok and not estIci, Text = "", }, liste)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
		make("UIStroke", { Color = e.ok and OR or Color3.fromRGB(70, 66, 74), Thickness = 1.5 }, b)
		local num = make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0, 48, 1, 0), Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = e.ok and OR or GRIS, Text = tostring(e.niveau) }, b)
		make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, num)
		local nom = make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(56, 0), Font = Enum.Font.GothamBold, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = e.ok and BLANC or GRIS,
			Text = (e.ok and "" or "🔒 ") .. e.nom .. (estIci and "  · vous êtes ici" or "") }, b)
		make("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16) }, nom)
		if e.ok and not estIci then
			b.MouseButton1Click:Connect(function()
				if enCours then return end
				enCours = true
				local ok, r = pcall(function() return remotes.Aller:InvokeServer(asc, e.niveau) end)
				enCours = false
				if ok and r and r.ok then gui.Enabled = false end
			end)
		end
	end
	gui.Enabled = true
end)
-- fondu et nom de l'etage a l'arrivee
local fg = make("ScreenGui", { Name = "AscenseurFondu", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 71 }, player.PlayerGui)
local noir = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1 }, fg)
local txt = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(500, 50), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = OR, TextTransparency = 1, Text = "" }, fg)
remotes:WaitForChild("Fondu").OnClientEvent:Connect(function(nomEtage)
	txt.Text = nomEtage
	local s = make("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, PlaybackSpeed = 0.7 }, fg); s:Play()
	TweenService:Create(noir, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(txt, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
	task.delay(1.0, function()
		TweenService:Create(noir, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(txt, TweenInfo.new(0.9), { TextTransparency = 1 }):Play()
		s:Destroy()
	end)
end)
