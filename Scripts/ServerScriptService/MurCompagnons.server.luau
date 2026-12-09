-- MurCompagnons : au VIP Lounge, le compagnon le plus rare des 10 joueurs les plus riches (classement richesse).
-- Relu toutes les 5 minutes. Les compagnons exposes sont des copies decoratives des modeles.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local MODELES = RS:WaitForChild("CompagnonsModeles")
local MUR = workspace:WaitForChild("GrandCasino"):WaitForChild("Niveau4_Luxe"):WaitForChild("MurCompagnons")
local classement = DSS:GetOrderedDataStore("Classement_richesse_v1")
local vitrine = DSS:GetDataStore("CompagnonVitrine_v1")
local NOMS, RARETE, NOMS_EVO = {}, {}, {}
for _, c in ipairs(CFG.COMPAGNONS.liste) do NOMS[c.id] = c.nom; RARETE[c.id] = c.rarete; NOMS_EVO[c.id] = c.nomEvo end
for _, c in ipairs(CFG.COMPAGNONS.exclusifs) do NOMS[c.id] = c.nom; RARETE[c.id] = c.rarete end
local function socle(rang) for _, s in ipairs(MUR:GetChildren()) do if s:GetAttribute("Rang") == rang then return s end end end
local function exposer(rang, nomJoueur, v)
	local s = socle(rang)
	if not s then return end
	local ancien = s:FindFirstChild("Compagnon"); if ancien then ancien:Destroy() end
	local label = s.Plaque.Texte.Nom
	if not v or not v.id or not MODELES:FindFirstChild(v.id) then label.Text = ("#%d\n%s\n—"):format(rang, nomJoueur or "—") return end
	local evo = v.evo == true and MODELES:FindFirstChild(v.id .. "_evo") ~= nil
	local m = (evo and MODELES[v.id .. "_evo"] or MODELES[v.id]):Clone(); m.Name = "Compagnon"
	m:ScaleTo(m:GetScale() * 1.3)
	m:PivotTo(s.Emplacement.CFrame)
	if v.brillant then
		local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Rate = 6; e.Lifetime = NumberRange.new(0.8, 1.2); e.Size = NumberSequence.new(0.3, 0); e.LightEmission = 1
		e.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 255, 160)), ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 120, 255)) }); e.Parent = m.PrimaryPart
	end
	m.Parent = s
	label.Text = ("#%d\n%s\n%s%s"):format(rang, nomJoueur or "?", (evo and NOMS_EVO[v.id]) or NOMS[v.id] or v.id, v.brillant and " ✦" or "")
end
local function actualiser()
	local ok, page = pcall(function() return classement:GetSortedAsync(false, 10) end)
	if not ok or not page then return end
	local top = page:GetCurrentPage()
	for rang = 1, 10 do
		local e = top[rang]
		if e then
			local uid = tonumber(e.key)
			local okV, v = pcall(function() return vitrine:GetAsync(tostring(uid)) end)
			local nom = (okV and type(v) == "table" and v.nom) or nil
			if not nom then local okN, n = pcall(function() return Players:GetNameFromUserIdAsync(uid) end); nom = okN and n or "?" end
			exposer(rang, nom, okV and v or nil)
		else
			exposer(rang, nil, nil)
		end
		task.wait(0.2)
	end
end
task.spawn(function()
	task.wait(10)
	while true do pcall(actualiser); task.wait(300) end
end)
if game:GetService("RunService"):IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("TestMur") or Instance.new("BindableFunction"); bf.Name = "TestMur"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function() local ok, e = pcall(actualiser); return ok and "mur actualise" or tostring(e) end
end
