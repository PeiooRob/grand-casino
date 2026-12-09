-- ClientGains : affiche "+N Crédits" en grand quand le joueur gagne des Crédits (comme les gains de la video, sans aucune mise).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui"); gui.Name = "GainsGui"; gui.ResetOnSpawn = false; gui.DisplayOrder = 50; gui.Parent = player:WaitForChild("PlayerGui")
local dernier = player:GetAttribute("CasinoCredits")
local function afficher(n)
	local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.38); f.Size = UDim2.fromOffset(230, 64)
	f.BackgroundColor3 = Color3.fromRGB(18, 70, 44); f.BorderSizePixel = 0; f.Parent = gui
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(90, 255, 150); st.Thickness = 3; st.Parent = f
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBlack; l.TextScaled = true
	l.TextColor3 = Color3.fromRGB(235, 255, 240); l.Text = string.format("+%s Crédits", tostring(n)); l.Parent = f
	local p = Instance.new("UIPadding"); p.PaddingTop = UDim.new(0.12, 0); p.PaddingBottom = UDim.new(0.12, 0); p.Parent = l
	local sc = Instance.new("UIScale"); sc.Scale = 0.4; sc.Parent = f
	TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(1.3, function()
		TweenService:Create(f, TweenInfo.new(0.7), { Position = UDim2.fromScale(0.5, 0.28), BackgroundTransparency = 1 }):Play()
		TweenService:Create(l, TweenInfo.new(0.7), { TextTransparency = 1 }):Play()
		TweenService:Create(st, TweenInfo.new(0.7), { Transparency = 1 }):Play()
		task.delay(0.8, function() f:Destroy() end)
	end)
end
player:GetAttributeChangedSignal("CasinoCredits"):Connect(function()
	local v = player:GetAttribute("CasinoCredits")
	if typeof(v) == "number" and typeof(dernier) == "number" and v > dernier then afficher(v - dernier) end
	dernier = v
end)
