-- SapphireTacticsClient.Animations : deplacements, attaques propres a chaque unite, capacites, degats, boucliers,
-- defaites d'unites, particules. Toutes les animations sont jouees UNE par UNE (file d'attente du client).
return function(ST, D)
	local K, C, R, Wm = D.K, D.C, D.R, D.Wm
	local SONS = D.SONS
	local RunService = game:GetService("RunService")
	local Debris = game:GetService("Debris")
	local V = Vector3.new

	local function animer(duree, fn)
		local t0 = os.clock()
		while true do
			local a = math.clamp((os.clock() - t0) / duree, 0, 1)
			fn(a)
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end
	end
	ST.animer = animer
	local function lisse(a) return a * a * (3 - 2 * a) end

	function ST:posCase(x, y) return Wm.Position(self.monde, x, y) end
	function ST:orientation(u) return u.camp == "J" and 0 or math.pi end
	function ST:cfCase(u, x, y, angle)
		return CFrame.new(self:posCase(x, y)) * CFrame.Angles(0, angle or self:orientation(u), 0)
	end
	local function angleVers(a, b)
		local d = b - a
		if d.Magnitude < 0.01 then return nil end
		return math.atan2(-d.X, -d.Z)
	end

	function ST:etincelles(pos, couleur, n, vitesse, taille)
		local att = Instance.new("Attachment"); att.WorldPosition = pos; att.Parent = workspace.Terrain
		local e = Wm.Eclats(att, att, couleur, 0, vitesse or 8, taille or 0.35)
		e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.35, 0.8)
		e:Emit(n or 18)
		Debris:AddItem(att, 1.5)
	end

	function ST:nombre(id, texte, couleur)
		local f = self.figs[id]
		if not f then return end
		local bb = K.new("BillboardGui", { Size = UDim2.fromOffset(160, 50), StudsOffsetWorldSpace = V(0, 6.6, 0), AlwaysOnTop = true, LightInfluence = 0 }, f.modele)
		bb.Adornee = f.modele:FindFirstChild("Socle")
		local t = K.texte(bb, texte, 34, { Size = UDim2.fromScale(1, 1), TextColor3 = couleur or Color3.new(1, 1, 1), FontFace = K.POLICE_CHIFFRES })
		K.contour(t, Color3.fromRGB(10, 6, 16), 3)
		task.spawn(function()
			animer(0.9, function(a)
				bb.StudsOffsetWorldSpace = V(0, 6.6 + a * 2.2, 0)
				t.TextTransparency = math.max(0, (a - 0.6) / 0.4)
			end)
			bb:Destroy()
		end)
	end

	function ST:flash(id, couleur)
		local f = self.figs[id]
		if not f then return end
		local h = Instance.new("Highlight"); h.FillColor = couleur or Color3.fromRGB(255, 60, 80); h.FillTransparency = 0.35; h.OutlineTransparency = 1
		h.DepthMode = Enum.HighlightDepthMode.Occluded; h.Parent = f.modele
		task.delay(0.22, function() h:Destroy() end)
	end

	-- deplacement case par case (petits bonds), la figurine se tourne dans le sens de la marche
	function ST:animDeplacement(id, chemin)
		local f = self.figs[id]
		local u = self.st.unites[id]
		if not f or not chemin or #chemin < 2 then return end
		for i = 2, #chemin do
			local a0 = self:posCase(chemin[i - 1][1], chemin[i - 1][2])
			local a1 = self:posCase(chemin[i][1], chemin[i][2])
			local ang = angleVers(a0, a1) or f.angle or 0
			f.angle = ang
			K.son(SONS.pas, 0.22, 1.1 + (i % 2) * 0.1)
			animer(0.17, function(a)
				local p = a0:Lerp(a1, lisse(a)) + V(0, math.sin(a * math.pi) * 0.7, 0)
				f.modele:PivotTo(CFrame.new(p) * CFrame.Angles(0, ang, 0))
			end)
		end
		task.wait(0.05)
		local fin = chemin[#chemin]
		f.angle = self:orientation(u)
		f.modele:PivotTo(self:cfCase(u, fin[1], fin[2], f.angle))
	end

	-- attaque : chaque unite a son geste
	function ST:animAttaque(id, cibleId, capacite)
		local f, fc = self.figs[id], self.figs[cibleId]
		local u, c = self.st.unites[id], self.st.unites[cibleId]
		if not f or not fc or not u then return end
		local a0 = f.modele:GetPivot().Position
		local a1 = fc.modele:GetPivot().Position
		local ang = angleVers(a0, a1) or 0
		local base = CFrame.new(a0) * CFrame.Angles(0, ang, 0)
		f.modele:PivotTo(base)
		local dir = (a1 - a0).Unit
		if u.type == "mage" then
			K.son(SONS.magie, 0.4, 1.1)
			animer(0.18, function(a) f.modele:PivotTo(base * CFrame.new(0, a * 0.5, 0)) end)
			local orbe = Instance.new("Part")
			orbe.Shape = Enum.PartType.Ball; orbe.Size = V(1.1, 1.1, 1.1); orbe.Material = Enum.Material.Neon
			orbe.Color = u.camp == "J" and Color3.fromRGB(120, 190, 255) or Color3.fromRGB(255, 80, 130)
			orbe.Anchored = true; orbe.CanCollide = false; orbe.CanQuery = false; orbe.CanTouch = false; orbe.CastShadow = false
			orbe.Parent = self.monde.dossier
			local depart, arrivee = a0 + V(0, 4.5, 0), a1 + V(0, 2.2, 0)
			animer(0.38, function(a) orbe.Position = depart:Lerp(arrivee, a) + V(0, math.sin(a * math.pi) * 2.5, 0) end)
			orbe:Destroy()
			self:etincelles(arrivee, orbe.Color, 26, 10)
			animer(0.15, function(a) f.modele:PivotTo(base * CFrame.new(0, (1 - a) * 0.5, 0)) end)
		else
			local recul = (u.type == "lancier") and 2.2 or 1.4
			K.son(u.type == "lancier" and SONS.lance or SONS.epee, 0.5, 0.95 + math.random() * 0.1)
			animer(0.12, function(a) f.modele:PivotTo(base * CFrame.new(0, 0, a * 0.5)) end)
			animer(0.12, function(a) f.modele:PivotTo(base * CFrame.new(0, math.sin(a * math.pi) * 0.4, 0.5 - a * (recul + 0.5))) end)
			self:etincelles(a1 + V(0, 2.4, 0) - dir * 1.2, Color3.fromRGB(255, 236, 180), 16, 9)
			animer(0.22, function(a) f.modele:PivotTo(base * CFrame.new(0, 0, -recul * (1 - lisse(a)))) end)
		end
		f.modele:PivotTo(self:cfCase(u, u.x, u.y))
		f.angle = self:orientation(u)
	end

	function ST:animDegats(id, degats, absorbe, mort)
		local f = self.figs[id]
		if not f then return end
		self:flash(id, Color3.fromRGB(255, 50, 70))
		self.secousse = os.clock() + 0.18
		if absorbe and absorbe > 0 then self:nombre(id, "🛡 " .. absorbe, Color3.fromRGB(255, 240, 190)) end
		if degats > 0 then self:nombre(id, "−" .. degats, Color3.fromRGB(255, 90, 100)) end
		local m = f.modele
		local cf = m:GetPivot()
		animer(0.16, function(a) m:PivotTo(cf * CFrame.new(math.sin(a * math.pi * 4) * 0.25, 0, 0)) end)
		m:PivotTo(cf)
		if mort then self:animMort(id) end
	end

	function ST:animMort(id)
		local f = self.figs[id]
		if not f or f.mort then return end
		f.mort = true
		K.son(SONS.mort, 0.45, 0.8)
		local m = f.modele
		local cf = m:GetPivot()
		local u = self.st.unites[id]
		self:etincelles(cf.Position + V(0, 2, 0), u and u.camp == "J" and Color3.fromRGB(140, 190, 255) or Color3.fromRGB(255, 90, 130), 40, 7, 0.45)
		local parts = {}
		for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then parts[#parts + 1] = { p = p, t = p.Transparency } end end
		animer(0.7, function(a)
			m:PivotTo(cf * CFrame.new(0, -a * 0.6, 0) * CFrame.Angles(lisse(a) * math.rad(80), 0, 0))
			for _, e in ipairs(parts) do e.p.Transparency = e.t + (1 - e.t) * math.max(0, (a - 0.35) / 0.65) end
		end)
		m.Parent = nil
		f.modele = m
	end

	function ST:animBouclier(id, valeur)
		local f = self.figs[id]
		if not f then return end
		if f.bulle then f.bulle:Destroy(); f.bulle = nil end
		if valeur and valeur > 0 then
			local b = Instance.new("Part")
			b.Shape = Enum.PartType.Ball; b.Size = V(0.5, 0.5, 0.5); b.Material = Enum.Material.ForceField
			b.Color = Color3.fromRGB(255, 226, 140); b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.CastShadow = false
			b.Position = f.modele:GetPivot().Position + V(0, 2.2, 0)
			b.Parent = self.monde.dossier
			f.bulle = b
			K.tween(b, 0.35, { Size = V(5.2, 5.2, 5.2) }, Enum.EasingStyle.Back)
		end
	end

	-- capacites
	function ST:animCapacite(e, effets)
		local u = self.st.unites[e.id]
		local f = self.figs[e.id]
		if not u or not f then return end
		if e.type == "gardien" then
			K.son(SONS.bouclier, 0.5, 0.9)
			local p = f.modele:GetPivot().Position
			local anneau = Instance.new("Part")
			anneau.Shape = Enum.PartType.Cylinder; anneau.Material = Enum.Material.Neon; anneau.Color = Color3.fromRGB(255, 220, 130)
			anneau.Anchored = true; anneau.CanCollide = false; anneau.CanQuery = false; anneau.CanTouch = false; anneau.CastShadow = false
			anneau.Size = V(0.2, 1, 1); anneau.CFrame = CFrame.new(p + V(0, 0.4, 0)) * CFrame.Angles(0, 0, math.pi / 2)
			anneau.Parent = self.monde.dossier
			animer(0.45, function(a) anneau.Size = V(0.2, 2 + a * 14, 2 + a * 14); anneau.Transparency = a end)
			anneau:Destroy()
			self:etincelles(p + V(0, 3, 0), Color3.fromRGB(255, 226, 140), 30, 6)
		elseif e.type == "lancier" then
			local cible
			for _, x in ipairs(effets) do if x.t == "degats" then cible = x.id end end
			if cible then self:animAttaque(e.id, cible, true) end
		elseif e.type == "mage" then
			K.son(SONS.magie, 0.55, 0.8)
			local centre = self:posCase(e.x, e.y)
			local orbe = Instance.new("Part")
			orbe.Shape = Enum.PartType.Ball; orbe.Material = Enum.Material.Neon; orbe.Size = V(1.6, 1.6, 1.6)
			orbe.Color = u.camp == "J" and Color3.fromRGB(110, 180, 255) or Color3.fromRGB(255, 70, 120)
			orbe.Anchored = true; orbe.CanCollide = false; orbe.CanQuery = false; orbe.CanTouch = false; orbe.CastShadow = false
			orbe.Parent = self.monde.dossier
			local depart = f.modele:GetPivot().Position + V(0, 5, 0)
			animer(0.5, function(a) orbe.Position = depart:Lerp(centre + V(0, 2, 0), a) + V(0, math.sin(a * math.pi) * 6, 0) end)
			orbe:Destroy()
			K.son(SONS.choc, 0.4, 0.7)
			-- croix de 5 cases
			local S = Wm.S
			local branches = {}
			for _, o in ipairs({ { 0, 0 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
				local x, y = e.x + o[1], e.y + o[2]
				if x >= 1 and x <= 7 and y >= 1 and y <= 7 then
					local p = Instance.new("Part")
					p.Material = Enum.Material.Neon; p.Color = orbe.Color; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
					p.Size = V(S - 0.6, 0.2, S - 0.6); p.Position = self:posCase(x, y) + V(0, 0.2, 0); p.Parent = self.monde.dossier
					branches[#branches + 1] = p
					self:etincelles(p.Position + V(0, 1, 0), orbe.Color, 14, 6)
				end
			end
			self.secousse = os.clock() + 0.3
			animer(0.5, function(a) for _, p in ipairs(branches) do p.Transparency = a; p.Size = V(S - 0.6, 0.2 + a * 3, S - 0.6) end end)
			for _, p in ipairs(branches) do p:Destroy() end
		end
	end

	function ST:animSaut(id, de, vers)
		local f = self.figs[id]
		local u = self.st.unites[id]
		if not f then return end
		K.son(SONS.saut, 0.45, 1.1)
		local a0, a1 = self:posCase(de[1], de[2]), self:posCase(vers[1], vers[2])
		local ang = angleVers(a0, a1) or 0
		self:etincelles(a0 + V(0, 1, 0), Color3.fromRGB(180, 160, 255), 16, 5)
		animer(0.55, function(a)
			local p = a0:Lerp(a1, lisse(a)) + V(0, math.sin(a * math.pi) * 6, 0)
			f.modele:PivotTo(CFrame.new(p) * CFrame.Angles(0, ang, 0) * CFrame.Angles(-math.sin(a * math.pi) * 0.5, 0, 0))
		end)
		self:etincelles(a1 + V(0, 0.5, 0), Color3.fromRGB(180, 160, 255), 22, 6)
		f.modele:PivotTo(self:cfCase(u, vers[1], vers[2]))
	end

	function ST:animRecul(id, de, vers)
		local f = self.figs[id]
		local u = self.st.unites[id]
		if not f then return end
		local a0, a1 = self:posCase(de[1], de[2]), self:posCase(vers[1], vers[2])
		K.son(SONS.choc, 0.3, 1.3)
		animer(0.25, function(a) f.modele:PivotTo(CFrame.new(a0:Lerp(a1, lisse(a))) * CFrame.Angles(0, self:orientation(u), 0)) end)
	end

	function ST:animChoc(id)
		local f = self.figs[id]
		if not f then return end
		K.son(SONS.choc, 0.5, 0.8)
		self.secousse = os.clock() + 0.25
		self:etincelles(f.modele:GetPivot().Position + V(0, 2, 0), Color3.fromRGB(255, 200, 120), 30, 10)
	end

	function ST:animEnergie(id, soin)
		local f = self.figs[id]
		if not f then return end
		K.son(SONS.energie, 0.3, 1.4)
		self:etincelles(f.modele:GetPivot().Position + V(0, 1, 0), Color3.fromRGB(130, 210, 255), 20, 4)
		if soin and soin > 0 then self:nombre(id, "+" .. soin, Color3.fromRGB(130, 255, 180)) end
	end

	-- celebration de fin : feux de cristal (victoire) ou eclairage qui baisse (defaite)
	function ST:animFin(gagnant)
		if gagnant == "J" then
			K.son(SONS.victoire, 0.5, 1); K.son(SONS.fanfare, 0.45, 1)
			for k = 1, 6 do
				task.delay(k * 0.35, function()
					if self.detruit then return end
					local p = self.origine + V(math.random(-14, 14), 10 + math.random() * 6, math.random(-14, 14))
					self:etincelles(p, k % 2 == 0 and Color3.fromRGB(255, 220, 130) or Color3.fromRGB(120, 180, 255), 60, 14, 0.5)
					K.son(SONS.magie, 0.2, 1 + k * 0.1)
				end)
			end
			for _, f in pairs(self.figs) do
				if not f.mort and f.camp == "J" then
					task.spawn(function()
						local cf = f.modele:GetPivot()
						for _ = 1, 3 do animer(0.3, function(a) f.modele:PivotTo(cf * CFrame.new(0, math.sin(a * math.pi) * 1.2, 0)) end) end
					end)
				end
			end
		else
			K.son(SONS.erreur, 0.4, 0.7)
			for _, l in ipairs(self.monde.dossier:GetDescendants()) do
				if l:IsA("Light") then K.tween(l, 1.5, { Brightness = l.Brightness * 0.35 }) end
			end
		end
	end
end
