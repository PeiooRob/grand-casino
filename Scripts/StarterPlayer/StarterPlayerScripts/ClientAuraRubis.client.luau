-- ClientAuraRubis : fait tourner les fragments de l'Aura de Rubis autour des personnages qui la portent.
-- Purement visuel et local (chaque client anime les auras visibles pres de sa camera).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera
local DISTANCE = 140

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local cam = camera.CFrame.Position
	for _, pl in ipairs(Players:GetPlayers()) do
		local char = pl.Character
		local cos = char and char:FindFirstChild("CasinoCosmetiques")
		local aura = cos and cos:FindFirstChild("AuraRubis")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if aura and hrp and (hrp.Position - cam).Magnitude < DISTANCE then
			local halo = aura:FindFirstChild("HaloRubis")
			local mh = halo and halo:FindFirstChild("Halo")
			if mh then mh.C0 = CFrame.new(0, mh:GetAttribute("Sol") or -2.9, 0) * CFrame.Angles(0, (t * 0.45) % (2 * math.pi), 0) end
			for i, p in ipairs(aura:GetChildren()) do
				local m = p:FindFirstChild("Orbite")
				if m then
					local a0 = m:GetAttribute("Angle") or 0
					local h = m:GetAttribute("Hauteur") or 0
					local a = a0 + (t * 1.1) % (2 * math.pi)
					local r = 2.5 + 0.15 * math.sin(t * 1.7 + a0)
					m.C0 = CFrame.new(math.cos(a) * r, h + 0.3 * math.sin(t * 2 + a0 * 2), math.sin(a) * r) * CFrame.Angles(0, -a + (t * 2.4) % (2 * math.pi), math.rad(18))
				end
			end
		end
	end
end)
