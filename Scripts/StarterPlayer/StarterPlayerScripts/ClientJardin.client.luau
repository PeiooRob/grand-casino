-- ClientJardin : rebonds des trampolines (calcules cote joueur pour rester fluides) et messages des jeux du jardin.
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- messages
local gui = Instance.new("ScreenGui"); gui.Name = "JardinGui"; gui.ResetOnSpawn = false; gui.DisplayOrder = 40; gui.Parent = player:WaitForChild("PlayerGui")
local lab = Instance.new("TextLabel")
lab.AnchorPoint = Vector2.new(0.5, 0); lab.Position = UDim2.fromScale(0.5, 0.17); lab.Size = UDim2.fromOffset(460, 44)
lab.BackgroundColor3 = Color3.fromRGB(14, 14, 18); lab.BackgroundTransparency = 0.15; lab.TextColor3 = Color3.fromRGB(240, 205, 110)
lab.Font = Enum.Font.GothamBold; lab.TextScaled = true; lab.Visible = false; lab.Parent = gui
Instance.new("UICorner", lab).CornerRadius = UDim.new(0.2, 0)
local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(212, 175, 55); st.Thickness = 2; st.Parent = lab
local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.PaddingTop = UDim.new(0, 5); pad.PaddingBottom = UDim.new(0, 5); pad.Parent = lab
local jeton = 0
local remotes = RS:WaitForChild("JardinRemotes")
remotes:WaitForChild("Msg").OnClientEvent:Connect(function(txt)
	jeton += 1
	local mon = jeton
	lab.Text = tostring(txt); lab.Visible = true
	task.delay(3.5, function() if jeton == mon then lab.Visible = false end end)
end)

-- trampolines : on propulse son propre personnage vers le haut
local dernier = 0
local function brancher(tapis)
	if tapis:GetAttribute("BrancheClient") then return end
	tapis:SetAttribute("BrancheClient", true)
	tapis.Touched:Connect(function(hit)
		local ch = player.Character
		if not ch or not hit:IsDescendantOf(ch) then return end
		local hrp = ch:FindFirstChild("HumanoidRootPart")
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health <= 0 then return end
		local t = os.clock()
		if t - dernier < 0.5 then return end
		dernier = t
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(v.X, 90, v.Z)
	end)
end
for _, t in ipairs(CS:GetTagged("Trampoline")) do brancher(t) end
CS:GetInstanceAddedSignal("Trampoline"):Connect(brancher)
