-- CycleJourNuit : par defaut la ville est TOUJOURS DE NUIT (heure fixe).
-- Pour retablir le cycle jour/nuit : mettre HEURE_FIXE = nil (un jour = DUREE_JOUR secondes).
local Lighting = game:GetService("Lighting")
local HEURE_FIXE = 22.5
local DUREE_JOUR = 1200
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")

local function nuitLumineuse()
	Lighting.ClockTime = HEURE_FIXE
	Lighting.Brightness = 2.8
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 142, 196)
	Lighting.ExposureCompensation = 0.3
	if atm then atm.Density = 0.035; atm.Color = Color3.fromRGB(150, 120, 200); atm.Haze = 0.25; atm.Glare = 0.2 end
	if bloom then bloom.Intensity = 0.38; bloom.Threshold = 1.25; bloom.Size = 24 end
	if rays then rays.Intensity = 0 end
	Lighting:SetAttribute("Nuit", true)
end

local function cycle(t)
	local f = math.clamp(math.sin(math.pi * (t - 6) / 12), 0, 1) ^ 0.55
	Lighting.Brightness = 1.5 + 1.3 * f
	Lighting.OutdoorAmbient = Color3.fromRGB(60, 64, 92):Lerp(Color3.fromRGB(138, 148, 168), f)
	if atm then atm.Density = 0.3 - 0.1 * f; atm.Color = Color3.fromRGB(120, 130, 170):Lerp(Color3.fromRGB(196, 210, 235), f) end
	if bloom then bloom.Intensity = 0.42 - 0.14 * f end
	if rays then rays.Intensity = 0.16 * f end
	local nuit = f < 0.18
	if Lighting:GetAttribute("Nuit") ~= nuit then Lighting:SetAttribute("Nuit", nuit) end
end

if HEURE_FIXE then
	nuitLumineuse()
else
	local t = Lighting.ClockTime
	cycle(t)
	while true do
		task.wait(1)
		local fige = Lighting:GetAttribute("TempsFige")
		if typeof(fige) == "number" then t = fige % 24 else t = (t + 24 / DUREE_JOUR) % 24 end
		Lighting.ClockTime = t
		cycle(t)
	end
end
