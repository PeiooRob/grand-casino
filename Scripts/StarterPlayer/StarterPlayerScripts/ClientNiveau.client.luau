-- ClientNiveau : grande annonce quand le joueur monte de niveau (et quand il obtient un nouveau titre).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local player = Players.LocalPlayer
local CFG = require(RS:WaitForChild("CasinoConfig"))
local COULEURS = {}
for _, r in ipairs(CFG.RANGS or {}) do COULEURS[r.Nom] = r.Couleur end

local gui = Instance.new("ScreenGui"); gui.Name = "NiveauGui"; gui.ResetOnSpawn = false; gui.DisplayOrder = 55; gui.Parent = player:WaitForChild("PlayerGui")
local son = Instance.new("Sound"); son.SoundId = "rbxasset://sounds/electronicpingshort.wav"; son.Volume = 0.6; son.Parent = gui

local function annoncer(info)
	local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.3); f.Size = UDim2.fromOffset(440, info.nouveauRang and 120 or 84)
	f.BackgroundColor3 = Color3.fromRGB(16, 14, 22); f.BackgroundTransparency = 0.08; f.Parent = gui
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 14)
	local col = COULEURS[info.rang] or Color3.fromRGB(226, 204, 150)
	local st = Instance.new("UIStroke"); st.Color = col; st.Thickness = 3; st.Parent = f
	local l1 = Instance.new("TextLabel"); l1.BackgroundTransparency = 1; l1.Size = UDim2.new(1, -20, 0, 52); l1.Position = UDim2.fromOffset(10, 10)
	l1.Font = Enum.Font.GothamBlack; l1.TextScaled = true; l1.TextColor3 = Color3.fromRGB(246, 238, 220); l1.Text = ("NIVEAU %d !"):format(info.niveau); l1.Parent = f
	if info.nouveauRang then
		local l2 = Instance.new("TextLabel"); l2.BackgroundTransparency = 1; l2.Size = UDim2.new(1, -20, 0, 40); l2.Position = UDim2.fromOffset(10, 66)
		l2.Font = Enum.Font.GothamBold; l2.TextScaled = true; l2.TextColor3 = col; l2.Text = "Nouveau titre : " .. tostring(info.rang); l2.Parent = f
	end
	local sc = Instance.new("UIScale"); sc.Scale = 0.3; sc.Parent = f
	TweenService:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	son:Play()
	task.delay(3.2, function()
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("TextLabel") then TweenService:Create(d, TweenInfo.new(0.6), { TextTransparency = 1 }):Play() end
			if d:IsA("UIStroke") then TweenService:Create(d, TweenInfo.new(0.6), { Transparency = 1 }):Play() end
		end
		TweenService:Create(f, TweenInfo.new(0.6), { BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.24) }):Play()
		task.delay(0.7, function() f:Destroy() end)
	end)
end
RS:WaitForChild("EconomieRemotes"):WaitForChild("NiveauAtteint").OnClientEvent:Connect(annoncer)
