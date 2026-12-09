-- SapphireTacticsClient.Monde : salle du Conseil, table strategique royale, plateau 7 x 7 en marbre blanc et saphir,
-- decors et terrains propres a chaque environnement, marqueurs d'objectifs, surbrillances. Construit LOCALEMENT
-- (visible par ce joueur seulement) et detruit a la fin de la partie.
local W = {}
W.S = 5                      -- taille d'une case (studs)
local S = W.S
local V = Vector3.new
local MARBRE, METAL, NEON, VERRE, GLACE = Enum.Material.Marble, Enum.Material.Metal, Enum.Material.Neon, Enum.Material.Glass, Enum.Material.Ice
local OR = Color3.fromRGB(222, 182, 92)
local SAPHIR = Color3.fromRGB(36, 96, 230)
local SAPHIR_SOMBRE = Color3.fromRGB(14, 34, 96)
local BLANC = Color3.fromRGB(240, 241, 247)

local function part(parent, cf, taille, couleur, mat, props)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = taille; p.CFrame = cf; p.Color = couleur; p.Material = mat or Enum.Material.SmoothPlastic
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end
local function cyl(parent, centre, h, d, couleur, mat, props)
	local p = part(parent, CFrame.new(centre) * CFrame.Angles(0, 0, math.pi / 2), V(h, d, d), couleur, mat, props)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function boule(parent, centre, d, couleur, mat, props)
	local p = part(parent, CFrame.new(centre), V(d, d, d), couleur, mat, props)
	p.Shape = Enum.PartType.Ball
	return p
end
local function coin(parent, cf, taille, couleur, mat)
	local w = Instance.new("WedgePart")
	w.Anchored = true; w.CanCollide = false; w.CanTouch = false; w.CanQuery = false
	w.Size = taille; w.CFrame = cf; w.Color = couleur; w.Material = mat or Enum.Material.SmoothPlastic
	w.Parent = parent
	return w
end
local function eclats(parent, attache, couleur, taux, vitesse, taille)
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(couleur); e.LightEmission = 1; e.Rate = taux or 6
	e.Lifetime = NumberRange.new(1, 2); e.Speed = NumberRange.new(vitesse or 1, (vitesse or 1) * 2)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, taille or 0.25), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	e.SpreadAngle = Vector2.new(25, 25); e.LockedToPart = false
	e.Parent = attache
	return e
end
W.Eclats = eclats

local ENV = {
	forteresse = { tuile1 = Color3.fromRGB(232, 233, 240), tuile2 = Color3.fromRGB(206, 214, 232), pierre = Color3.fromRGB(150, 156, 172), accent = SAPHIR },
	glace = { tuile1 = Color3.fromRGB(232, 244, 252), tuile2 = Color3.fromRGB(200, 226, 246), pierre = Color3.fromRGB(170, 214, 240), accent = Color3.fromRGB(120, 200, 255) },
	temple = { tuile1 = Color3.fromRGB(242, 236, 222), tuile2 = Color3.fromRGB(222, 212, 190), pierre = Color3.fromRGB(214, 200, 170), accent = OR },
	cristaux = { tuile1 = Color3.fromRGB(232, 230, 246), tuile2 = Color3.fromRGB(206, 204, 236), pierre = Color3.fromRGB(110, 96, 170), accent = Color3.fromRGB(150, 110, 255) },
	iles = { tuile1 = Color3.fromRGB(236, 240, 244), tuile2 = Color3.fromRGB(212, 222, 234), pierre = Color3.fromRGB(128, 120, 110), accent = Color3.fromRGB(90, 200, 160) },
}
W.ENV = ENV

-- ===================== decors de terrain =====================
local function obstacle(d, env, c, E)
	if env == "forteresse" then
		cyl(d, c + V(0, 2.6, 0), 5.2, 3.6, E.pierre, Enum.Material.Cobblestone)
		cyl(d, c + V(0, 5.35, 0), 0.5, 4.1, E.pierre, Enum.Material.Cobblestone)
		for i = 0, 5 do
			local a = i * math.pi / 3
			part(d, CFrame.new(c + V(math.cos(a) * 1.75, 5.9, math.sin(a) * 1.75)) * CFrame.Angles(0, -a, 0), V(0.7, 0.7, 0.6), E.pierre, Enum.Material.Cobblestone)
		end
		cyl(d, c + V(0, 1.2, -1.8), 0.08, 0.8, OR, METAL)
		part(d, CFrame.new(c + V(0, 3.2, -1.82)), V(0.6, 1.0, 0.06), Color3.fromRGB(20, 20, 30))
		local mat = cyl(d, c + V(0, 7.0, 0), 2.2, 0.12, OR, METAL)
		local drap = part(d, CFrame.new(c + V(0.7, 7.6, 0)), V(1.3, 0.8, 0.05), SAPHIR, Enum.Material.Fabric)
		return drap
	elseif env == "glace" then
		for i, k in ipairs({ { 0, 0, 5.6, 2.2 }, { 1.1, 0.7, 3.6, 1.4 }, { -1.0, -0.6, 4.2, 1.5 }, { 0.6, -1.1, 2.6, 1.0 } }) do
			part(d, CFrame.new(c + V(k[1], k[3] / 2, k[2])) * CFrame.Angles(math.rad(6 * i), math.rad(40 * i), math.rad(-5 * i)), V(k[4], k[3], k[4]), Color3.fromRGB(190, 230, 255), GLACE, { Transparency = 0.15, Reflectance = 0.15 })
		end
	elseif env == "temple" then
		cyl(d, c + V(0, 0.35, 0), 0.7, 3.4, E.pierre, MARBRE)
		cyl(d, c + V(0, 3.4, 0), 5.6, 2.2, BLANC, MARBRE)
		for i = 0, 7 do
			local a = i * math.pi / 4
			part(d, CFrame.new(c + V(math.cos(a) * 1.05, 3.4, math.sin(a) * 1.05)) * CFrame.Angles(0, -a, 0), V(0.18, 5.4, 0.3), Color3.fromRGB(226, 222, 214), MARBRE)
		end
		part(d, CFrame.new(c + V(0, 6.45, 0)), V(3.4, 0.5, 3.4), OR, METAL)
		part(d, CFrame.new(c + V(0, 6.85, 0)), V(3.0, 0.35, 3.0), BLANC, MARBRE)
	elseif env == "cristaux" then
		for i, k in ipairs({ { 0, 0, 6.2, 1.8 }, { 1.2, 0.6, 4.0, 1.2 }, { -1.1, 0.8, 3.4, 1.0 }, { 0.2, -1.2, 4.6, 1.3 } }) do
			local p = part(d, CFrame.new(c + V(k[1], k[3] / 2, k[2])) * CFrame.Angles(math.rad(8 * (i - 2)), math.rad(30 * i), math.rad(10 * (2 - i))), V(k[4], k[3], k[4]),
				i % 2 == 0 and Color3.fromRGB(150, 110, 255) or Color3.fromRGB(90, 150, 255), VERRE, { Transparency = 0.2 })
			if i == 1 then local n = p:Clone(); n.Size = p.Size * 0.6; n.Material = NEON; n.Transparency = 0.3; n.Parent = d end
		end
	else -- iles
		for i, k in ipairs({ { 0, 0, 5.0, 2.8 }, { 0.9, 0.8, 3.2, 1.8 }, { -1.0, -0.5, 2.4, 1.6 } }) do
			part(d, CFrame.new(c + V(k[1], k[3] / 2, k[2])) * CFrame.Angles(math.rad(5 * i), math.rad(50 * i), 0), V(k[4], k[3], k[4]), E.pierre, Enum.Material.Rock)
		end
		part(d, CFrame.new(c + V(0, 5.1, 0)), V(2.4, 0.4, 2.4), Color3.fromRGB(90, 160, 90), Enum.Material.Grass)
	end
end

local function couvert(d, env, c, E)
	local coins = { { -1.7, -1.7 }, { 1.7, -1.7 }, { -1.7, 1.7 }, { 1.7, 1.7 } }
	for i, k in ipairs(coins) do
		local p = c + V(k[1], 0, k[2])
		if env == "forteresse" then
			part(d, CFrame.new(p + V(0, 0.7, 0)) * CFrame.Angles(0, math.rad(45 * i), 0), V(1.2, 1.4, 0.4), Color3.fromRGB(130, 96, 60), Enum.Material.WoodPlanks)
		elseif env == "glace" then
			part(d, CFrame.new(p + V(0, 0.8, 0)) * CFrame.Angles(math.rad(12), math.rad(37 * i), math.rad(-10)), V(0.6, 1.6, 0.6), Color3.fromRGB(200, 236, 255), GLACE, { Transparency = 0.2 })
		elseif env == "temple" then
			part(d, CFrame.new(p + V(0, 0.55, 0)) * CFrame.Angles(0, math.rad(20 * i), 0), V(1.4, 1.1, 0.7), E.pierre, MARBRE)
		elseif env == "cristaux" then
			part(d, CFrame.new(p + V(0, 0.7, 0)) * CFrame.Angles(math.rad(15), math.rad(45 * i), 0), V(0.7, 1.4, 0.7), Color3.fromRGB(170, 140, 255), VERRE, { Transparency = 0.25 })
		else
			boule(d, p + V(0, 0.5, 0), 1.4, Color3.fromRGB(80, 140, 80), Enum.Material.Grass)
		end
	end
end

local function energie(d, c, E, anim)
	cyl(d, c + V(0, 0.04, 0), 0.06, 4.0, OR, METAL)
	local anneau = cyl(d, c + V(0, 0.08, 0), 0.05, 3.4, Color3.fromRGB(110, 200, 255), NEON, { Transparency = 0.25 })
	cyl(d, c + V(0, 0.1, 0), 0.05, 2.8, E.tuile1, MARBRE)
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		part(d, CFrame.new(c + V(math.cos(a) * 1.4, 0.12, math.sin(a) * 1.4)) * CFrame.Angles(0, -a, 0), V(0.5, 0.05, 0.16), Color3.fromRGB(110, 200, 255), NEON)
	end
	local att = Instance.new("Attachment"); att.Position = c + V(0, 0.2, 0); att.Parent = workspace.Terrain
	eclats(att, att, Color3.fromRGB(140, 210, 255), 4, 1.2, 0.22)
	anim[#anim + 1] = { t = "pulse", p = anneau }
	return att
end

local function sanctuaire(d, c, anim)
	cyl(d, c + V(0, 0.04, 0), 0.06, 4.3, OR, METAL)
	cyl(d, c + V(0, 0.07, 0), 0.05, 3.9, BLANC, MARBRE)
	local halo = cyl(d, c + V(0, 0.09, 0), 0.04, 3.4, Color3.fromRGB(255, 236, 170), NEON, { Transparency = 0.55 })
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		local p = c + V(math.cos(a) * 2.05, 0, math.sin(a) * 2.05)
		cyl(d, p + V(0, 0.9, 0), 1.8, 0.32, BLANC, MARBRE)
		boule(d, p + V(0, 1.9, 0), 0.42, OR, METAL)
	end
	anim[#anim + 1] = { t = "pulse", p = halo }
end

-- ===================== construction =====================
function W.Construire(parent, origine, sc, C)
	local M = { origine = origine, cases = {}, voiles = {}, hauteurs = {}, anime = {}, attaches = {}, zones = {}, sceaux = {} }
	local env = sc.env
	local E = ENV[env] or ENV.forteresse
	local d = Instance.new("Folder"); d.Name = "SapphireTacticsMonde"
	M.dossier = d
	local function centre(x, y) return origine + V((x - 4) * S, 0, (4 - y) * S) end
	M.centreCase = centre
	local function code(x, y) return sc.carte[8 - y]:sub(x, x) end

	-- ===== salle du Conseil (constante) =====
	local sol = origine + V(0, -9, 0)
	part(d, CFrame.new(sol), V(190, 1, 190), Color3.fromRGB(16, 28, 66), MARBRE, { CastShadow = false })
	for i = -2, 2 do
		part(d, CFrame.new(sol + V(i * 34, 0.52, 0)), V(0.6, 0.05, 190), OR, METAL, { CastShadow = false })
		part(d, CFrame.new(sol + V(0, 0.52, i * 34)), V(190, 0.05, 0.6), OR, METAL, { CastShadow = false })
	end
	-- murs, arcades et bannieres
	for cote = 0, 3 do
		local a = cote * math.pi / 2
		local dir = V(math.sin(a), 0, math.cos(a))
		local cf = CFrame.lookAt(sol + dir * 78 + V(0, 24, 0), sol + V(0, 24, 0))
		part(d, cf, V(160, 50, 2), Color3.fromRGB(12, 22, 54), MARBRE, { CastShadow = false })
		for k = -2, 2 do
			local p = cf * CFrame.new(k * 30, -4, -1.4)
			part(d, p, V(3, 42, 1.2), Color3.fromRGB(230, 230, 236), MARBRE, { CastShadow = false })
			part(d, p * CFrame.new(0, 21.5, 0), V(4.2, 1.4, 1.6), OR, METAL, { CastShadow = false })
			if k < 2 then
				local b = part(d, cf * CFrame.new(k * 30 + 15, 8, -1.6), V(7, 16, 0.2), SAPHIR, Enum.Material.Fabric, { CastShadow = false })
				part(d, b.CFrame * CFrame.new(0, 7.6, -0.12), V(7.6, 0.6, 0.1), OR, METAL, { CastShadow = false })
				part(d, b.CFrame * CFrame.new(0, 0, -0.12) * CFrame.Angles(0, 0, math.rad(45)), V(2.4, 2.4, 0.08), OR, METAL, { CastShadow = false })
				M.anime[#M.anime + 1] = { t = "banniere", p = b, cf = b.CFrame, phase = k + cote }
			end
		end
	end
	-- table strategique royale
	local hautTable = origine + V(0, -1.05, 0)
	part(d, CFrame.new(hautTable), V(48, 1.5, 48), BLANC, MARBRE)
	for _, k in ipairs({ { 0, 24.4, 49.6, 0.8 }, { 0, -24.4, 49.6, 0.8 }, { 24.4, 0, 0.8, 49.6 }, { -24.4, 0, 0.8, 49.6 } }) do
		part(d, CFrame.new(hautTable + V(k[1], 0.1, k[2])), V(k[3], 1.7, k[4]), OR, METAL)
	end
	part(d, CFrame.new(hautTable + V(0, -1.5, 0)), V(46, 1.6, 46), SAPHIR_SOMBRE, MARBRE)
	for _, k in ipairs({ { 20, 20 }, { -20, 20 }, { 20, -20 }, { -20, -20 } }) do
		cyl(d, hautTable + V(k[1], -4.7, k[2]), 6.6, 3.2, BLANC, MARBRE)
		cyl(d, hautTable + V(k[1], -1.9, k[2]), 0.8, 3.8, OR, METAL)
	end
	-- dalle saphir sous les cases (visible dans les joints) et cadre dore travaille
	part(d, CFrame.new(origine + V(0, -0.65, 0)), V(7 * S + 0.4, 0.5, 7 * S + 0.4), SAPHIR_SOMBRE, MARBRE)
	local L = 7 * S
	for _, k in ipairs({ { 0, L / 2 + 0.9, L + 3.6, 1.8 }, { 0, -L / 2 - 0.9, L + 3.6, 1.8 }, { L / 2 + 0.9, 0, 1.8, L }, { -L / 2 - 0.9, 0, 1.8, L } }) do
		part(d, CFrame.new(origine + V(k[1], -0.1, k[2])), V(k[3], 0.9, k[4]), OR, METAL)
		part(d, CFrame.new(origine + V(k[1], 0.42, k[2])), V(k[3] > 3 and k[3] - 0.8 or 0.8, 0.14, k[4] > 3 and k[4] - 0.8 or 0.8), SAPHIR, Enum.Material.SmoothPlastic)
	end
	for i = 1, 7 do
		for _, cote in ipairs({ -1, 1 }) do
			part(d, CFrame.new(origine + V((i - 4) * S, 0.5, cote * (L / 2 + 0.9))) * CFrame.Angles(0, math.rad(45), 0), V(0.5, 0.2, 0.5), BLANC, MARBRE)
			part(d, CFrame.new(origine + V(cote * (L / 2 + 0.9), 0.5, (i - 4) * S)) * CFrame.Angles(0, math.rad(45), 0), V(0.5, 0.2, 0.5), BLANC, MARBRE)
		end
	end
	-- tours d'angle et cristaux lumineux
	for _, k in ipairs({ { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
		local p = origine + V(k[1] * (L / 2 + 1.6), 0, k[2] * (L / 2 + 1.6))
		cyl(d, p + V(0, 1.4, 0), 2.8, 2.6, BLANC, MARBRE)
		cyl(d, p + V(0, 2.95, 0), 0.3, 3.0, OR, METAL)
		local cr = part(d, CFrame.new(p + V(0, 4.1, 0)) * CFrame.Angles(math.rad(45), math.rad(45), 0), V(1.1, 1.1, 1.1), k[2] > 0 and SAPHIR or Color3.fromRGB(190, 40, 80), NEON)
		M.anime[#M.anime + 1] = { t = "cristal", p = cr, cf = cr.CFrame, phase = k[1] + k[2] * 2 }
		-- banniere de camp aux angles (bleue cote joueur, pourpre cote adverse)
		local mat = cyl(d, p + V(0, 5.2, 0), 3.6, 0.14, OR, METAL)
		local dr = part(d, CFrame.new(p + V(-k[1] * 0.85, 6.2, 0)), V(1.6, 1.2, 0.05), k[2] > 0 and SAPHIR or Color3.fromRGB(120, 20, 50), Enum.Material.Fabric)
		M.anime[#M.anime + 1] = { t = "drapeau", p = dr, cf = dr.CFrame, phase = k[1] * 3 + k[2] }
	end
	-- decor de bord propre a l'environnement
	for i = 1, 12 do
		local a = (i / 12) * math.pi * 2 + 0.2
		local r = L / 2 + 3.6 + (i % 2) * 0.8
		local p = origine + V(math.cos(a) * r, 0, math.sin(a) * r)
		if math.abs(p.X - origine.X) < 23.5 and math.abs(p.Z - origine.Z) < 23.5 then
			if env == "forteresse" then
				part(d, CFrame.new(p + V(0, 1.0, 0)) * CFrame.Angles(0, -a, 0), V(3.2, 2.0, 0.9), E.pierre, Enum.Material.Cobblestone)
				part(d, CFrame.new(p + V(0, 2.3, 0)) * CFrame.Angles(0, -a, 0), V(0.8, 0.6, 0.9), E.pierre, Enum.Material.Cobblestone)
			elseif env == "glace" then
				part(d, CFrame.new(p + V(0, 1.4, 0)) * CFrame.Angles(math.rad(10), a, math.rad(8)), V(1.2, 2.8, 1.2), Color3.fromRGB(200, 236, 255), GLACE, { Transparency = 0.2 })
				part(d, CFrame.new(p + V(0, 0.05, 0)), V(3, 0.1, 3), Color3.fromRGB(250, 252, 255), Enum.Material.Snow)
			elseif env == "temple" then
				cyl(d, p + V(0, 1.2, 0), 2.4, 1.0, BLANC, MARBRE)
				local fl = part(d, CFrame.new(p + V(0, 2.7, 0)), V(0.6, 0.8, 0.6), Color3.fromRGB(255, 150, 60), NEON)
				local att = Instance.new("Attachment"); att.Parent = fl
				local fe = Instance.new("Fire"); fe.Size = 2; fe.Heat = 4; fe.Color = Color3.fromRGB(255, 160, 60); fe.SecondaryColor = Color3.fromRGB(255, 220, 120); fe.Parent = fl
			elseif env == "cristaux" then
				part(d, CFrame.new(p + V(0, 1.3, 0)) * CFrame.Angles(math.rad(15), a, 0), V(1.0, 2.6, 1.0), i % 2 == 0 and Color3.fromRGB(150, 110, 255) or Color3.fromRGB(90, 150, 255), NEON, { Transparency = 0.15 })
			else
				part(d, CFrame.new(p + V(0, 0.6 + math.sin(i) * 0.4, 0)), V(2.4, 1.2, 2.0), Color3.fromRGB(110, 104, 96), Enum.Material.Rock)
				boule(d, p + V(0, 1.3, 0), 1.3, Color3.fromRGB(86, 150, 86), Enum.Material.Grass)
			end
		end
	end
	if env == "iles" then
		-- nuages et iles flottantes sous la table
		for i = 1, 10 do
			local a = i * 0.63
			local p = origine + V(math.cos(a) * (34 + i % 3 * 6), -14 - (i % 4) * 3, math.sin(a) * (34 + i % 3 * 6))
			boule(d, p, 8 + (i % 3) * 3, Color3.fromRGB(240, 244, 250), Enum.Material.SmoothPlastic, { Transparency = 0.25, CastShadow = false })
		end
	elseif env == "glace" then
		local att = Instance.new("Attachment"); att.Position = origine + V(0, 22, 0); att.Parent = workspace.Terrain
		local e = eclats(att, att, Color3.fromRGB(250, 252, 255), 18, 2, 0.18)
		e.EmissionDirection = Enum.NormalId.Bottom; e.SpreadAngle = Vector2.new(70, 70); e.Lifetime = NumberRange.new(5, 7); e.LightEmission = 0.4
		M.attaches[#M.attaches + 1] = att
	end

	-- ===== cases du plateau =====
	for y = 1, 7 do
		for x = 1, 7 do
			local c = centre(x, y)
			local cd = code(x, y)
			local k = y * 16 + x
			local h = 0
			if cd ~= "~" then
				local coul = ((x + y) % 2 == 0) and E.tuile1 or E.tuile2
				local mat = MARBRE
				if cd == "=" then coul = Color3.fromRGB(196, 232, 255); mat = GLACE end
				local t = part(d, CFrame.new(c + V(0, -0.3, 0)), V(S - 0.18, 0.6, S - 0.18), coul, mat, { Reflectance = (cd == "=") and 0.18 or 0.04 })
				t.Name = "Case"
				M.cases[k] = t
				if cd == "^" then
					h = 1.0
					part(d, CFrame.new(c + V(0, 0.5, 0)), V(S - 0.5, 1.0, S - 0.5), E.pierre, MARBRE)
					part(d, CFrame.new(c + V(0, 1.02, 0)), V(S - 0.9, 0.05, S - 0.9), E.tuile1, MARBRE)
					for _, o in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
						part(d, CFrame.new(c + V(o[1] * (S / 2 - 0.27), 1.02, o[2] * (S / 2 - 0.27))), V(o[1] == 0 and S - 0.5 or 0.12, 0.1, o[2] == 0 and S - 0.5 or 0.12), OR, METAL)
					end
					part(d, CFrame.new(c + V(0, 0.25, S / 2 - 0.1)), V(2.2, 0.5, 0.5), E.pierre, MARBRE)
				elseif cd == "#" then
					local dr = obstacle(d, sc.env, c, E)
					if dr then M.anime[#M.anime + 1] = { t = "drapeau", p = dr, cf = dr.CFrame, phase = x + y } end
				elseif cd == "*" then couvert(d, sc.env, c, E)
				elseif cd == "+" then M.attaches[#M.attaches + 1] = energie(d, c, E, M.anime)
				elseif cd == "o" then sanctuaire(d, c, M.anime)
				end
			else
				-- vide : un gouffre sombre bordé d'or
				part(d, CFrame.new(c + V(0, -0.38, 0)), V(S - 0.1, 0.1, S - 0.1), Color3.fromRGB(4, 8, 22), Enum.Material.SmoothPlastic)
				local lueur = part(d, CFrame.new(c + V(0, -0.33, 0)), V(S - 1.2, 0.05, S - 1.2), Color3.fromRGB(40, 80, 180), NEON, { Transparency = 0.75 })
				M.anime[#M.anime + 1] = { t = "pulse", p = lueur }
			end
			M.hauteurs[k] = h
			-- voile de surbrillance (cache par defaut)
			local v = part(d, CFrame.new(c + V(0, h + 0.07, 0)), V(S - 0.55, 0.06, S - 0.55), Color3.new(1, 1, 1), NEON, { Transparency = 1, CastShadow = false })
			v.Name = "Voile"
			M.voiles[k] = v
		end
	end

	-- ===== objectifs =====
	if sc.cristaux then
		M.cristaux = {}
		for camp, pos in pairs(sc.cristaux) do
			local c = centre(pos[1], pos[2])
			local coul = camp == "J" and Color3.fromRGB(70, 150, 255) or Color3.fromRGB(230, 50, 90)
			local m = Instance.new("Model"); m.Name = "Cristal_" .. camp; m.Parent = d
			cyl(m, c + V(0, 0.06, 0), 0.08, 4.4, OR, METAL)
			local disque = cyl(m, c + V(0, 0.1, 0), 0.05, 3.8, coul, NEON, { Transparency = 0.45 })
			for i = 0, 3 do
				local a = i * math.pi / 2 + math.pi / 4
				local p = c + V(math.cos(a) * 2.0, 0, math.sin(a) * 2.0)
				part(m, CFrame.new(p + V(0, 1.3, 0)) * CFrame.Angles(math.rad(10), -a, math.rad(12)), V(0.7, 2.6, 0.7), coul, VERRE, { Transparency = 0.1 })
				part(m, CFrame.new(p + V(0, 1.2, 0)) * CFrame.Angles(math.rad(10), -a, math.rad(12)), V(0.35, 2.0, 0.35), coul, NEON, { Transparency = 0.2 })
			end
			local rayon = cyl(m, c + V(0, 7, 0), 14, 0.5, coul, NEON, { Transparency = 0.78, CastShadow = false })
			M.cristaux[camp] = { modele = m, disque = disque, rayon = rayon }
			M.anime[#M.anime + 1] = { t = "pulse", p = disque }
		end
	end
	if sc.zones then
		for i, z in ipairs(sc.zones) do
			local c = centre(z[1], z[2]) + V(0, M.hauteurs[z[2] * 16 + z[1]], 0)
			cyl(d, c + V(0, 0.06, 0), 0.07, 4.4, OR, METAL)
			local disque = cyl(d, c + V(0, 0.09, 0), 0.05, 4.0, Color3.fromRGB(255, 236, 170), NEON, { Transparency = 0.55 })
			local p = c + V(1.9, 0, -1.9)
			cyl(d, p + V(0, 2.4, 0), 4.8, 0.16, OR, METAL)
			boule(d, p + V(0, 4.9, 0), 0.4, OR, METAL)
			local dr = part(d, CFrame.new(p + V(-0.85, 4.1, 0)), V(1.6, 1.1, 0.06), Color3.fromRGB(240, 236, 220), Enum.Material.Fabric)
			M.zones[i] = { disque = disque, drapeau = dr }
			M.anime[#M.anime + 1] = { t = "drapeau", p = dr, cf = dr.CFrame, phase = i * 2 }
		end
	end
	if sc.defense then
		for _, z in ipairs(sc.defense) do
			local c = centre(z[1], z[2])
			cyl(d, c + V(0, 0.06, 0), 0.07, 4.4, OR, METAL)
			local disque = cyl(d, c + V(0, 0.09, 0), 0.05, 4.0, Color3.fromRGB(255, 214, 110), NEON, { Transparency = 0.5 })
			M.anime[#M.anime + 1] = { t = "pulse", p = disque }
		end
		local mz = sc.defense[math.ceil(#sc.defense / 2)]
		local c = centre(mz[1], mz[2]) + V(0, 0, S * 0.5 + 0.2)
		for i = 1, (sc.points or 3) do
			local p = c + V((i - 2) * 2.4, 7.5, 0)
			local s = cyl(d, p, 0.25, 1.8, Color3.fromRGB(255, 214, 110), NEON, { CastShadow = false })
			s.CFrame = CFrame.new(p) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			M.sceaux[i] = s
			M.anime[#M.anime + 1] = { t = "sceau", p = s, cf = s.CFrame, phase = i }
		end
	end

	-- ===== lumiere de la table (3 sources) =====
	local lustre = boule(d, origine + V(0, 34, -22), 1.8, Color3.fromRGB(200, 225, 255), NEON, { CastShadow = false })
	local pl = Instance.new("PointLight"); pl.Range = 70; pl.Brightness = 1.3; pl.Color = Color3.fromRGB(255, 244, 226); pl.Shadows = true; pl.Parent = lustre
	for _, sgn in ipairs({ -1, 1 }) do
		local sp = part(d, CFrame.lookAt(origine + V(sgn * 30, 24, 26), origine), V(1, 1, 1), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CastShadow = false })
		local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Front; l.Angle = 50; l.Range = 60; l.Brightness = 1.6; l.Color = sgn < 0 and Color3.fromRGB(180, 210, 255) or Color3.fromRGB(255, 236, 210); l.Shadows = true; l.Parent = sp
	end
	d.Parent = parent
	return M
end

function W.Hauteur(M, x, y) return M.hauteurs[y * 16 + x] or 0 end
function W.Position(M, x, y) return M.centreCase(x, y) + V(0, W.Hauteur(M, x, y), 0) end

-- surbrillance d'une case (couleur, transparence) ; nil = cachee
function W.Voile(M, x, y, couleur, tr)
	local v = M.voiles[y * 16 + x]
	if not v then return end
	if couleur then v.Color = couleur; v.Transparency = tr or 0.45 else v.Transparency = 1 end
end
function W.EffacerVoiles(M) for _, v in pairs(M.voiles) do v.Transparency = 1 end end

function W.Animer(M, t)
	for _, a in ipairs(M.anime) do
		local p = a.p
		if p.Parent then
			if a.t == "banniere" then p.CFrame = a.cf * CFrame.Angles(math.sin(t * 0.8 + a.phase) * 0.03, 0, math.sin(t * 0.6 + a.phase) * 0.02)
			elseif a.t == "drapeau" then p.CFrame = a.cf * CFrame.Angles(0, math.sin(t * 2.2 + a.phase) * 0.25, 0)
			elseif a.t == "cristal" then p.CFrame = a.cf * CFrame.new(0, math.sin(t * 1.4 + a.phase) * 0.25, 0) * CFrame.Angles(0, t * 0.8, 0)
			elseif a.t == "sceau" then p.CFrame = a.cf * CFrame.new(math.sin(t * 1.2 + a.phase) * 0.2, 0, 0) * CFrame.Angles(t * 1.5, 0, 0)
			elseif a.t == "pulse" then p.Transparency = 0.35 + 0.25 * (1 + math.sin(t * 2.4 + (a.phase or 0))) / 2
			end
		end
	end
end

function W.Detruire(M)
	if M.dossier then M.dossier:Destroy() end
	for _, a in ipairs(M.attaches) do if a.Parent then a:Destroy() end end
end

return W
