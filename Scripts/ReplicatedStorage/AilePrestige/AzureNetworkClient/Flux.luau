-- AzureNetworkClient.Flux : conduits d'energie d'Azure Network (etape 6, 13/12/2026 : faisceaux STATIQUES).
-- Un brin pour un conduit simple, deux brins paralleles pour un double. Chevrons qui defilent dans le sens du flux
-- (Beam.TextureSpeed : anime par le moteur, sans code a chaque image). Aura douce sous les brins, rail de verre,
-- chiffre au milieu. Les conduits horizontaux passent plus haut que les verticaux : sur un echangeur, l'un
-- franchit le pont de verre et l'autre suit le canal bas, sans se melanger.
-- Etape 7 : etats (ambre, rouge, perte), conduit fantome, mise a jour des chiffres, moments forts.
-- API : F.Conduit(monde, Monde, a, b, jauge, de) -> conduit ; F.Effacer(conduit)
local F = {}
local V = Vector3.new
F.H_HORIZONTAL = 1.42
F.H_VERTICAL = 1.08
F.RETRAIT = 1.95        -- les brins partent du bord du socle
F.ECART_DOUBLE = 0.34
F.ARC_FANTOME = 4.6     -- (14/12/2026) hauteur de courbe du fantome d'une seule case (sommet ~3,5 studs au-dessus du brin)

local function faisceau(Monde, monde, p0, p1, largeur, texture, props)
	local a0 = Monde.Attache(monde, p0)
	local a1 = Monde.Attache(monde, p1)
	local b = Instance.new("Beam")
	b.Attachment0 = a0; b.Attachment1 = a1
	b.Texture = texture
	b.FaceCamera = true
	b.Segments = 1
	b.Width0 = largeur; b.Width1 = largeur
	b.LightEmission = 1; b.LightInfluence = 0
	for k, v in pairs(props) do b[k] = v end
	b.Parent = monde.flux
	return b
end

function F.Conduit(monde, Monde, a, b, jauge, de)
	local C = Monde.COULEURS
	local src, dst = de or a, (de == b) and a or b
	local pa, pb = Monde.Point(monde, src), Monde.Point(monde, dst)
	local dir = (pb - pa).Unit
	local horizontal = math.abs(dir.X) > 0.5
	local h = horizontal and F.H_HORIZONTAL or F.H_VERTICAL
	local perp = horizontal and V(0, 0, 1) or V(1, 0, 0)
	local debut, fin = pa + dir * F.RETRAIT + V(0, h, 0), pb - dir * F.RETRAIT + V(0, h, 0)
	local conduit = { a = a, b = b, jauge = jauge, de = src, brins = {} }
	-- rail de verre au sol
	local longueur = (fin - debut).Magnitude
	local rail = Instance.new("Part")
	rail.Name = "Rail"; rail.Anchored = true; rail.CanCollide = false; rail.CanTouch = false; rail.CanQuery = false; rail.CastShadow = false
	rail.Material = Enum.Material.SmoothPlastic; rail.Color = Color3.fromRGB(22, 44, 96); rail.Transparency = 0.2
	rail.Size = V(horizontal and longueur or (jauge == 2 and 1.25 or 0.8), 0.05, horizontal and (jauge == 2 and 1.25 or 0.8) or longueur)
	rail.CFrame = CFrame.new((pa + pb) / 2 + V(0, 0.15, 0))
	rail.Parent = monde.flux
	conduit.rail = rail
	-- aura (une par conduit)
	conduit.aura = faisceau(Monde, monde, debut - V(0, 0.05, 0), fin - V(0, 0.05, 0), jauge == 2 and 2.1 or 1.5, Monde.TEXTURES.lueur, {
		Color = ColorSequence.new(C.azur), Transparency = NumberSequence.new(0.72), Brightness = 1, TextureMode = Enum.TextureMode.Stretch, ZOffset = -0.1,
	})
	-- brins a chevrons
	local decalages = jauge == 2 and { -F.ECART_DOUBLE, F.ECART_DOUBLE } or { 0 }
	for _, o in ipairs(decalages) do
		table.insert(conduit.brins, faisceau(Monde, monde, debut + perp * o, fin + perp * o, jauge == 2 and 0.5 or 0.62, Monde.TEXTURES.chevrons, {
			Color = ColorSequence.new(Color3.fromRGB(110, 196, 255)), Transparency = NumberSequence.new(0.04), Brightness = 2.2,
			TextureMode = Enum.TextureMode.Wrap, TextureLength = 1.5, TextureSpeed = 0.9,
		}))
	end
	-- chiffre au milieu
	conduit.chiffre = Monde.Chiffre(monde, (debut + fin) / 2 + V(0, 0.7, 0), tostring(jauge))
	return conduit
end

-- ================= Etape 7c/7d (14/12/2026) : etats, fantome, vague de victoire =================
-- Couleurs d'etat : azur = conduit plein (correct) ; ambre = energie insuffisante (partiel ou vide) ; rouge = boucle.
-- La forme accompagne toujours la couleur : un conduit en manque defile lentement (et son chiffre affiche "reçu/jauge").
F.ETATS = {
	plein = { brin = Color3.fromRGB(110, 196, 255), aura = Color3.fromRGB(86, 182, 255), vitesse = 0.9 },
	partiel = { brin = Color3.fromRGB(242, 182, 75), aura = Color3.fromRGB(242, 170, 60), vitesse = 0.35 },
	vide = { brin = Color3.fromRGB(150, 120, 70), aura = Color3.fromRGB(120, 90, 40), vitesse = 0 },
	boucle = { brin = Color3.fromRGB(255, 110, 96), aura = Color3.fromRGB(255, 90, 80), vitesse = 0.5 },
}
function F.Teinter(conduit, etat, recu)
	local e = F.ETATS[etat] or F.ETATS.plein
	if conduit.etat == etat and conduit.recu == recu then return end
	conduit.etat, conduit.recu = etat, recu
	for _, b in ipairs(conduit.brins) do
		b.Color = ColorSequence.new(e.brin)
		b.TextureSpeed = e.vitesse
		b.Transparency = NumberSequence.new(etat == "vide" and 0.35 or 0.04)
	end
	if conduit.aura then conduit.aura.Color = ColorSequence.new(e.aura) end
	local t = conduit.chiffre and conduit.chiffre:FindFirstChildOfClass("TextLabel")
	if t then
		t.Text = (etat == "plein" or recu == nil) and tostring(conduit.jauge) or (tostring(recu) .. "/" .. tostring(conduit.jauge))
		t.TextColor3 = (etat == "plein") and Color3.fromRGB(200, 232, 255) or e.brin
	end
end

-- Conduit fantome (apercu avant pose) : brin en tirets clairs, sans chiffre, sans rail. Efface par F.Effacer.
function F.Fantome(monde, Monde, a, b, jauge, de, couleur)
	local src, dst = de or a, (de == b) and a or b
	local pa, pb = Monde.Point(monde, src), Monde.Point(monde, dst)
	local dir = (pb - pa).Unit
	local horizontal = math.abs(dir.X) > 0.5
	local h = horizontal and F.H_HORIZONTAL or F.H_VERTICAL
	local perp = horizontal and V(0, 0, 1) or V(1, 0, 0)
	local debut, fin = pa + dir * F.RETRAIT + V(0, h, 0), pb - dir * F.RETRAIT + V(0, h, 0)
	local c = { a = a, b = b, jauge = jauge, de = src, brins = {}, fantome = true }
	local col = couleur or Color3.fromRGB(190, 228, 255)
	-- (14/12/2026, correctif K-23) trace au sol sur toute la longueur : visible meme quand un socle haut masque le brin
	local longueur = (pb - pa).Magnitude
	local guide = Instance.new("Part")
	guide.Name = "GuideFantome"; guide.Anchored = true; guide.CanCollide = false; guide.CanTouch = false; guide.CanQuery = false
	guide.CastShadow = false; guide.Material = Enum.Material.Neon; guide.Color = col; guide.Transparency = 0.45
	local w = jauge == 2 and 0.9 or 0.55
	guide.Size = V(horizontal and longueur or w, 0.06, horizontal and w or longueur)
	guide.CFrame = CFrame.new((pa + pb) / 2 + V(0, 0.2, 0))
	guide.Parent = monde.flux
	c.rail = guide
	-- conduit d'une seule case : le brin droit (2 studs) disparait derriere la tour du generateur ; il passe en ARC
	-- au-dessus des socles (Beam courbe : axes des attaches vers le haut)
	local court = longueur <= (Monde.S or 6) + 0.1
	local decalages = jauge == 2 and { -F.ECART_DOUBLE, F.ECART_DOUBLE } or { 0 }
	for _, o in ipairs(decalages) do
		local b = faisceau(Monde, monde, debut + perp * o, fin + perp * o, 0.42, Monde.TEXTURES.chevrons, {
			Color = ColorSequence.new(col), Transparency = NumberSequence.new(0.35), Brightness = 1.4,
			TextureMode = Enum.TextureMode.Wrap, TextureLength = 0.9, TextureSpeed = 1.6,
		})
		if court then
			for _, at in ipairs({ b.Attachment0, b.Attachment1 }) do at.Axis = V(0, 1, 0); at.SecondaryAxis = horizontal and V(0, 0, 1) or V(1, 0, 0) end
			b.Segments = 14
			b.CurveSize0 = F.ARC_FANTOME; b.CurveSize1 = -F.ARC_FANTOME
			b.Width0 = 0.6; b.Width1 = 0.6
			b.Brightness = 2.4; b.Transparency = NumberSequence.new(0.12)
		end
		table.insert(c.brins, b)
	end
	return c
end

-- Vague de victoire : le conduit s'illumine (plus large, plus brillant) apres "delai" secondes, puis revient doucement.
function F.Eclat(conduit, delai)
	task.delay(delai or 0, function()
		for _, b in ipairs(conduit.brins) do
			if b.Parent then
				local w = b.Width0
				b.Brightness = 6; b.Width0 = w * 1.8; b.Width1 = w * 1.8
				game:GetService("TweenService"):Create(b, TweenInfo.new(0.9, Enum.EasingStyle.Quad), { Brightness = 3, Width0 = w * 1.15, Width1 = w * 1.15 }):Play()
			end
		end
		if conduit.aura and conduit.aura.Parent then
			conduit.aura.Transparency = NumberSequence.new(0.25)
			game:GetService("TweenService"):Create(conduit.aura, TweenInfo.new(1.1), { Brightness = 1 }):Play()
		end
	end)
end

function F.Effacer(conduit)
	for _, x in ipairs({ conduit.rail, conduit.aura, conduit.chiffre }) do
		if x then
			if x:IsA("Beam") then
				if x.Attachment0 then x.Attachment0:Destroy() end
				if x.Attachment1 then x.Attachment1:Destroy() end
			elseif x:IsA("BillboardGui") and x.Adornee then
				x.Adornee:Destroy()
			end
			x:Destroy()
		end
	end
	for _, b in ipairs(conduit.brins) do
		if b.Attachment0 then b.Attachment0:Destroy() end
		if b.Attachment1 then b.Attachment1:Destroy() end
		b:Destroy()
	end
end

return F
