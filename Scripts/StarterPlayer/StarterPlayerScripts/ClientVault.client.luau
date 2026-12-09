-- ClientVault : fondu au noir pendant le passage secret, et messages du Vault.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local remotes = RS:WaitForChild("VaultRemotes")
local gui = Instance.new("ScreenGui"); gui.Name = "VaultGui"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 70; gui.Parent = player:WaitForChild("PlayerGui")
local noir = Instance.new("Frame"); noir.Size = UDim2.fromScale(1, 1); noir.BackgroundColor3 = Color3.new(0, 0, 0); noir.BackgroundTransparency = 1; noir.Parent = gui
remotes:WaitForChild("Passage").OnClientEvent:Connect(function()
	TweenService:Create(noir, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play()
	local s = Instance.new("Sound"); s.SoundId = "rbxasset://sounds/electronicpingshort.wav"; s.PlaybackSpeed = 0.5; s.Volume = 0.6; s.Parent = gui; s:Play()
	task.delay(1.1, function() TweenService:Create(noir, TweenInfo.new(0.7), { BackgroundTransparency = 1 }):Play(); s:Destroy() end)
end)
remotes:WaitForChild("Message").OnClientEvent:Connect(function(texte)
	local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0); f.Position = UDim2.new(0.5, 0, 0, 120); f.Size = UDim2.fromOffset(480, 46); f.BackgroundColor3 = Color3.fromRGB(14, 13, 18); f.Parent = gui
	local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 10); cr.Parent = f
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(150, 160, 175); st.Thickness = 2; st.Parent = f
	local l = Instance.new("TextLabel"); l.Size = UDim2.new(1, -20, 0.7, 0); l.Position = UDim2.fromScale(0.02, 0.15); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextScaled = true; l.TextColor3 = Color3.fromRGB(230, 232, 240); l.Text = texte; l.Parent = f
	task.delay(3.5, function() f:Destroy() end)
end)
