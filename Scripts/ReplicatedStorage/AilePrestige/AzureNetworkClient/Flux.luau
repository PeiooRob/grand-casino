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
