-- ClientEntree : animations de l'entree du casino, calculees chez le joueur seulement quand il est proche.
--  * ampoules des arches : vague lumineuse champagne qui court vers les portes (style marquise de theatre),
--  * podiums "collection privee" : rotation lente des voitures.
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local PORTEE = 520
local CENTRE = Vector3.new(0, 0, -240)
local SOMBRE, CLAIR = Color3.fromRGB(110, 86, 60), Color3.fromRGB(255, 238, 208)
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.08 then return end
	acc = 0
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - CENTRE).Magnitude > PORTEE then return end
	local t = workspace:GetServerTimeNow()
	for _, p in ipairs(CS:GetTagged("AmpouleEntree")) do
		local i = p:GetAttribute("Index") or 0
		local zf = (p.Position.Z + 330) / 200          -- 0 au boulevard, 1 aux portes
		local v = 0.5 + 0.5 * math.sin((t * 3.2) % (2 * math.pi) - zf * 9 + (i % 2) * 0.6)
		p.Color = SOMBRE:Lerp(CLAIR, 0.35 + 0.65 * v)
	end
end)
local rel = {}
RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - CENTRE).Magnitude > PORTEE then return end
	local t = workspace:GetServerTimeNow()
	for _, m in ipairs(CS:GetTagged("PlateauTournant")) do
		local c = m:GetAttribute("Centre")
		if c and m.PrimaryPart then
			if not rel[m] then rel[m] = CFrame.new(c):Inverse() * m:GetPivot() end
			m:PivotTo(CFrame.new(c) * CFrame.Angles(0, (t * 0.22 + c.X * 0.01) % (2 * math.pi), 0) * rel[m])
		end
	end
end)
