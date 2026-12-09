-- ClientDJ : anime l'ecran LED, la piste de danse, les projecteurs et le DJ au rythme de la musique
-- (la loudness est lue localement). Rien ne se passe si le joueur est loin de la scene.
local RunService = game:GetService("RunService")
local dj = workspace:WaitForChild("GrandCasino"):WaitForChild("DJ")
local scene = dj:WaitForChild("Scene")
local sound = dj:WaitForChild("SourceSonore", math.huge):WaitForChild("Musique")
local ecran = scene:WaitForChild("MurLED"):WaitForChild("Ecran")
local titreL = ecran:WaitForChild("Piste")
local barres = {}
for i = 1, 40 do barres[i] = ecran.Barres:WaitForChild("B" .. i) end
local dalles = dj:WaitForChild("Dalles"):GetChildren()
local faisceaux = dj:WaitForChild("Faisceaux"):GetChildren()
local boule = scene:WaitForChild("BouleDisco")
local neon = scene:WaitForChild("NeonEstrade")
local perso = dj:WaitForChild("Personnage")
local brasD, brasG, tete = perso:WaitForChild("BrasD"), perso:WaitForChild("BrasG"), perso:WaitForChild("Tete")
local baseD, baseG, baseT = brasD.WorldPivot, brasG.WorldPivot, tete.WorldPivot

local infoF = {}
for _, f in ipairs(faisceaux) do
	infoF[f] = { haut = f.Position + Vector3.new(0, f.Size.Y / 2, 0), long = f.Size.Y, phase = f:GetAttribute("Phase") or 0 }
end
local infoD = {}
for _, d in ipairs(dalles) do infoD[d] = d.Position end

local function majTitre()
	local t = dj:GetAttribute("Titre")
	titreL.Text = (t and t ~= "") and t or "..."
end
dj:GetAttributeChangedSignal("Titre"):Connect(majTitre)
majTitre()

local lisse = 0
local CENTRE = Vector3.new(0, 8, 78)
RunService.Heartbeat:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - CENTRE).Magnitude > 170 then return end
	local t = os.clock()
	local brut = sound.IsPlaying and math.clamp(sound.PlaybackLoudness / 350, 0, 1) or 0
	lisse = lisse + (brut - lisse) * math.min(1, dt * 12)
	local lo = lisse

	for i, b in ipairs(barres) do
		local h = 30 + 270 * math.clamp(lo * (0.5 + 0.5 * math.abs(math.sin(t * (2 + i * 0.37) + i))) + 0.04, 0, 1)
		b.Size = UDim2.fromOffset(30, h)
	end
	for d, pos in pairs(infoD) do
		local teinte = (t * 0.08 + (pos.X + pos.Z) * 0.012) % 1
		d.Color = Color3.fromHSV(teinte, 1, 0.2 + 0.8 * lo * (0.6 + 0.4 * math.sin(t * 4 + pos.X * 0.3)))
	end
	for f, info in pairs(infoF) do
		local rx = math.sin(t * 1.3 + info.phase) * 0.55
		local rz = math.cos(t * 0.9 + info.phase) * 0.55
		f.CFrame = CFrame.new(info.haut) * CFrame.Angles(rx, 0, rz) * CFrame.new(0, -info.long / 2, 0)
		f.Transparency = 0.72 - 0.35 * lo
	end
	boule.Color = Color3.fromHSV((t * 0.1) % 1, 0.18, 0.92)
	neon.Color = Color3.fromHSV((t * 0.15) % 1, 0.9, 1)

	local k = 0.5 + lo
	brasD:PivotTo(baseD * CFrame.Angles(0.12 * math.sin(t * 5.5) * k, 0, 0))
	brasG:PivotTo(baseG * CFrame.Angles(0.12 * math.sin(t * 5.5 + math.pi) * k, 0, 0))
	tete:PivotTo(baseT * CFrame.Angles(0.1 * math.sin(t * 4.2) * (0.6 + lo), 0, 0.05 * math.sin(t * 2.1)))
end)
