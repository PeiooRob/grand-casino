-- ClientLumiereCasino : eclairage d'ambiance a l'interieur du casino (plus clair, sans eblouissement).
-- Calcule chez le joueur : dehors, la ville garde son eclairage de nuit.
-- J2 (D-77) : les cabines de transit des ascenseurs (sous le casino) gardent l'ambiance interieure.
-- Purement local et lie a la position de la camera : mort, reapparition ou trajet interrompu
-- ramenent la camera ailleurs et l'eclairage suit au tour suivant (0,3 s), sans etat a restaurer.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local player = game:GetService("Players").LocalPlayer
local ZMIN, ZMAX = Vector3.new(-121, -2, -101), Vector3.new(121, 101, 101)
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local DEHORS, DEDANS
local function dansTransit(p) -- zone des cabines de transit (AscenseursCabines.Transit, y = -250)
	local ax = math.abs(p.X)
	return ax > 20 and ax < 140 and p.Z > -60 and p.Z < 85 and p.Y > -300 and p.Y < -180
end
local function lire()
	DEHORS = { Ambient = Lighting.Ambient, ExposureCompensation = Lighting.ExposureCompensation, cc = cc and cc.Brightness, bloom = bloom and bloom.Intensity }
	DEDANS = { Ambient = Color3.fromRGB(178, 170, 164), ExposureCompensation = DEHORS.ExposureCompensation + 0.55, cc = cc and (cc.Brightness + 0.04), bloom = bloom and math.min(bloom.Intensity, 0.26) }
end
task.wait(2)
lire()
local dedans = nil
local function appliquer(v)
	local ti = TweenInfo.new(0.8, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, ti, { Ambient = v.Ambient, ExposureCompensation = v.ExposureCompensation }):Play()
	if cc and v.cc then TweenService:Create(cc, ti, { Brightness = v.cc }):Play() end
	if bloom and v.bloom then TweenService:Create(bloom, ti, { Intensity = v.bloom }):Play() end
end
while true do
	task.wait(0.3)
	local cam = workspace.CurrentCamera
	if cam then
		local p = cam.CFrame.Position
		local d = (p.X > ZMIN.X and p.X < ZMAX.X and p.Y > ZMIN.Y and p.Y < ZMAX.Y and p.Z > ZMIN.Z and p.Z < ZMAX.Z) or (p.X > 121 and p.X < 254.5 and p.Z > -90 and p.Z < 90 and p.Y > -2 and p.Y < 24) or (math.abs(p.X) < 41 and math.abs(p.Z) < 31 and p.Y > -62 and p.Y < -34) or dansTransit(p)
		if d ~= dedans then
			if d and not dedans then lire() end   -- on relit les reglages de nuit juste avant d'entrer
			dedans = d
			appliquer(d and DEDANS or DEHORS)
		end
	end
end
