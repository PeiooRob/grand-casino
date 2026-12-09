-- ClientVegas : anime les neons de la ville (chenillards des arches, du portail et des enseignes, projecteurs
-- geants, spectacle de couleurs des fontaines). Tout est calcule localement, rien n'est replique.
-- Seuls les elements proches de la camera sont animes (economie de calcul pour 80 joueurs).
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local PAL = {
	Color3.fromRGB(60, 220, 255), Color3.fromRGB(255, 60, 200), Color3.fromRGB(255, 214, 90),
	Color3.fromRGB(150, 110, 255), Color3.fromRGB(255, 120, 60), Color3.fromRGB(120, 255, 140),
}
local PORTEE = 420
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.12 then return end
	acc = 0
	local cam = workspace.CurrentCamera
	if not cam then return end
	local cp = cam.CFrame.Position
	local t = workspace:GetServerTimeNow()
	local pas = math.floor(t * 4)
	for _, p in ipairs(CS:GetTagged("Chenillard")) do
		if (p.Position - cp).Magnitude < PORTEE then
			p.Color = PAL[(((p:GetAttribute("Index") or 0) + pas) % #PAL) + 1]
		end
	end
	for _, p in ipairs(CS:GetTagged("FontaineCouleur")) do
		if (p.Position - cp).Magnitude < PORTEE then
			p.Color = Color3.fromHSV((t * 0.07 + p.Position.X * 0.002) % 1, 0.65, 1)
		end
	end
end)
RunService.Heartbeat:Connect(function()
	local t = workspace:GetServerTimeNow()
	for _, p in ipairs(CS:GetTagged("Projecteur")) do
		local pied = p:GetAttribute("Pied")
		if pied then
			local ph = p:GetAttribute("Phase") or 0
			local L = p:GetAttribute("Longueur") or 190
			local yaw = t * 0.35 + ph
			local tilt = 0.28 + 0.16 * math.sin(t * 0.6 + ph * 2)
			local dir = Vector3.new(math.sin(yaw) * math.sin(tilt), math.cos(tilt), math.cos(yaw) * math.sin(tilt))
			p.CFrame = CFrame.lookAt(pied + dir * (L / 2), pied + dir * L)
		end
	end
end)
