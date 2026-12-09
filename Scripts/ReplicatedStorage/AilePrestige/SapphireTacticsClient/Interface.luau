-- SapphireTacticsClient.Interface : interface de jeu de Sapphire Tactics (canevas 1920 x 1080, mis a l'echelle par le
-- client commun). Bandeau d'objectif, tour et chrono, armees, fiche de l'unite, previsions, journal, confirmations,
-- pause, presentation du scenario, ecran de fin. Affichage uniquement.
return function(ST, D)
	local K, C, R = D.K, D.C, D.R
	local SONS = D.SONS
	local function v2(x, y) return UDim2.fromOffset(x, y) end
	local NUIT = Color3.fromRGB(8, 16, 42)
	local PANNEAU = Color3.fromRGB(14, 30, 74)
	local SAPHIR = Color3.fromRGB(36, 96, 230)
	local CLAIR = Color3.fromRGB(170, 210, 255)
	local OR = Color3.fromRGB(230, 186, 104)
	local OR_CLAIR = Color3.fromRGB(255, 230, 170)
	local BLANC = Color3.fromRGB(244, 246, 252)
	local GRIS = Color3.fromRGB(150, 164, 196)
	local ROUGE = Color3.fromRGB(235, 70, 100)
	local VERT = Color3.fromRGB(110, 225, 150)
	ST.COUL = { NUIT = NUIT, PANNEAU = PANNEAU, SAPHIR = SAPHIR, CLAIR = CLAIR, OR = OR, OR_CLAIR = OR_CLAIR, BLANC = BLANC, GRIS = GRIS, ROUGE = ROUGE, VERT = VERT }
	ST.GLYPHES = { gardien = "🛡", lancier = "🔱", mage = "🔮", eclaireur = "🗡" }
	local GLY = ST.GLYPHES

	local function txt(parent, t, taille, props)
		local l = K.texte(parent, t, taille, props)
		l.TextScaled = false; l.TextSize = taille
		return l
	end
	local function panneau(parent, pos, taille, props)
		local f = K.new("Frame", { Position = pos, Size = taille, BackgroundColor3 = PANNEAU, BorderSizePixel = 0, BackgroundTransparency = 0.08 }, parent)
		for k, v in pairs(props or {}) do f[k] = v end
		K.coins(f, 14)
		K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(24, 48, 110), Color3.fromRGB(8, 16, 44)) }, f)
		K.trait(f, OR, 1.5, 0.25)
		return f
	end
	ST.panneau = panneau
	local function bouton(parent, texte, pos, taille, style)
		local b = K.new("TextButton", { Position = pos, Size = taille, AutoButtonColor = false, Text = "", BorderSizePixel = 0, Selectable = true,
			BackgroundColor3 = style == "or" and OR or SAPHIR }, parent)
		K.coins(b, 12)
		if style == "or" then K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 226, 150), Color3.fromRGB(196, 140, 56)) }, b)
		elseif style == "danger" then b.BackgroundColor3 = Color3.fromRGB(150, 30, 56); K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(190, 50, 80), Color3.fromRGB(90, 14, 34)) }, b)
		else K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(70, 130, 255), Color3.fromRGB(20, 52, 150)) }, b) end
		K.trait(b, style == "or" and Color3.fromRGB(255, 244, 210) or OR, 2, 0.15)
		local l = txt(b, texte, math.floor(taille.Y.Offset * 0.36), { Size = UDim2.fromScale(1, 1), TextColor3 = style == "or" and Color3.fromRGB(40, 24, 6) or BLANC, Name = "Libelle" })
		local sc = K.new("UIScale", { Scale = 1 }, b)
		b.MouseEnter:Connect(function() K.tween(sc, 0.1, { Scale = 1.04 }) end)
		b.MouseLeave:Connect(function() K.tween(sc, 0.1, { Scale = 1 }) end)
		b.MouseButton1Down:Connect(function() K.tween(sc, 0.05, { Scale = 0.95 }) end)
		b.MouseButton1Up:Connect(function() K.tween(sc, 0.12, { Scale = 1.04 }) end)
		return b, l
	end
	ST.bouton = bouton

	-- ===================== construction =====================
	function ST:construireHud()
		local sc = self.scene
		local h = {}
		self.hud = h
		-- tour et chrono
		local pt = panneau(sc, v2(24, 18), v2(360, 104))
		h.tour = txt(pt, "TOUR 1", 34, { Position = v2(20, 10), Size = v2(320, 40), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR_CLAIR, FontFace = K.POLICE_CHIFFRES })
		h.camp = txt(pt, "PRÉPARATION", 20, { Position = v2(20, 54), Size = v2(240, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = CLAIR })
		h.chrono = txt(pt, "", 20, { Position = v2(220, 54), Size = v2(120, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = GRIS, FontFace = K.POLICE_CHIFFRES })
		h.unitesTxt = txt(pt, "", 16, { Position = v2(20, 78), Size = v2(320, 20), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GRIS, FontFace = K.POLICE_FINE })
		-- objectif (toujours visible)
		local po = panneau(sc, v2(560, 14), v2(800, 108))
		h.scenario = txt(po, "", 18, { Position = v2(0, 8), Size = v2(800, 22), TextColor3 = OR, FontFace = K.POLICE_FINE })
		h.objectif = txt(po, "", 26, { Position = v2(0, 32), Size = v2(800, 32), TextColor3 = BLANC })
		h.progression = txt(po, "", 19, { Position = v2(20, 70), Size = v2(760, 28), TextColor3 = CLAIR, FontFace = K.POLICE_FINE, TextWrapped = true })
		-- prevision (degats, capacite)
		h.prevision = panneau(sc, v2(560, 132), v2(800, 70), { Visible = false })
		h.previsionTxt = txt(h.prevision, "", 21, { Position = v2(16, 6), Size = v2(768, 58), TextColor3 = OR_CLAIR, TextWrapped = true })
		-- armees (gauche : la tienne ; droite : l'ennemie)
		h.rosters = { J = {}, I = {} }
		for camp, x in pairs({ J = 24, I = 1536 }) do
			txt(sc, camp == "J" and "TON ARMÉE  ·  SAPHIR" or "ARMÉE ENNEMIE  ·  OBSIDIENNE", 18, { Position = v2(x, 134), Size = v2(360, 22), TextColor3 = camp == "J" and CLAIR or Color3.fromRGB(255, 150, 170), TextXAlignment = Enum.TextXAlignment.Left })
			for i, t in ipairs(C.ORDRE_UNITES) do
				local f = K.new("TextButton", { Text = "", AutoButtonColor = false, Position = v2(x, 160 + (i - 1) * 88), Size = v2(360, 80), BackgroundColor3 = PANNEAU, BackgroundTransparency = 0.1, BorderSizePixel = 0 }, sc)
				K.coins(f, 12)
				local tr = K.trait(f, camp == "J" and OR or Color3.fromRGB(200, 70, 100), 1.5, 0.4)
				local forme = K.new("Frame", { Position = v2(10, 12), Size = v2(56, 56), BackgroundColor3 = camp == "J" and SAPHIR or Color3.fromRGB(120, 20, 50), BorderSizePixel = 0, Rotation = camp == "J" and 0 or 45 }, f)
				K.coins(forme, camp == "J" and 28 or 6)
				local gl = txt(f, GLY[t], 28, { Position = v2(10, 12), Size = v2(56, 56), TextColor3 = BLANC })
				local nom = txt(f, C.UNITES[t].nom, 21, { Position = v2(78, 8), Size = v2(200, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = BLANC })
				local pvTxt = txt(f, "", 18, { Position = v2(250, 8), Size = v2(96, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = OR_CLAIR, FontFace = K.POLICE_CHIFFRES })
				local fond = K.new("Frame", { Position = v2(78, 36), Size = v2(268, 12), BackgroundColor3 = Color3.fromRGB(10, 14, 30), BorderSizePixel = 0 }, f)
				K.coins(fond, 6)
				local barre = K.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = camp == "J" and Color3.fromRGB(90, 160, 255) or ROUGE, BorderSizePixel = 0 }, fond)
				K.coins(barre, 6)
				local bouclier = K.new("Frame", { Size = UDim2.fromScale(0, 1), Position = UDim2.fromScale(0, 0), BackgroundColor3 = Color3.fromRGB(255, 240, 190), BackgroundTransparency = 0.2, BorderSizePixel = 0 }, fond)
				K.coins(bouclier, 6)
				local etat = txt(f, "", 16, { Position = v2(78, 54), Size = v2(268, 20), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GRIS, FontFace = K.POLICE_FINE })
				local id = camp .. t
				h.rosters[camp][id] = { f = f, tr = tr, nom = nom, pv = pvTxt, barre = barre, bouclier = bouclier, etat = etat, gl = gl, forme = forme }
				f.MouseButton1Click:Connect(function()
					if self.phaseClient == "joueur" or self.phaseClient == "tuto" then
						local u = self.st and self.st.unites[id]
						if u and u.vivant and camp == "J" then self:selectionner(id) elseif u and u.vivant then self:montrerInfoUnite(id) end
					end
				end)
				f.MouseEnter:Connect(function() if self.st and self.st.unites[id] then self:montrerInfoUnite(id, true) end end)
			end
		end
		-- journal des actions
		local pj = panneau(sc, v2(24, 528), v2(360, 300))
		txt(pj, "HISTORIQUE", 18, { Position = v2(16, 8), Size = v2(328, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR })
		h.journal = {}
		for i = 1, 9 do
			h.journal[i] = txt(pj, "", 15, { Position = v2(16, 34 + (i - 1) * 29), Size = v2(332, 28), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = BLANC, FontFace = K.POLICE_FINE, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		end
		self.lignesJournal = {}
		-- fiche de l'unite selectionnee
		local pc = panneau(sc, v2(440, 862), v2(1040, 200))
		h.carte = pc
		h.carteGly = txt(pc, "", 56, { Position = v2(16, 20), Size = v2(90, 90), TextColor3 = OR_CLAIR })
		h.carteNom = txt(pc, "Sélectionne une unité", 30, { Position = v2(120, 12), Size = v2(520, 36), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = BLANC })
		h.carteRole = txt(pc, "Clique sur une de tes figurines (ou touches 1 à 4).", 17, { Position = v2(120, 48), Size = v2(530, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = CLAIR, FontFace = K.POLICE_FINE, TextTruncate = Enum.TextTruncate.AtEnd })
		h.carteStats = txt(pc, "", 19, { Position = v2(120, 74), Size = v2(520, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR_CLAIR, FontFace = K.POLICE_CHIFFRES })
		h.cartePassif = txt(pc, "", 15, { Position = v2(120, 100), Size = v2(530, 42), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = GRIS, FontFace = K.POLICE_FINE, TextWrapped = true })
		h.carteCap = txt(pc, "", 15, { Position = v2(120, 144), Size = v2(530, 50), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = CLAIR, FontFace = K.POLICE_FINE, TextWrapped = true })
		h.bAttaque = bouton(pc, "ATTAQUE", v2(670, 22), v2(170, 70), "bleu")
		h.bCapacite = bouton(pc, "CAPACITÉ", v2(852, 22), v2(170, 70), "or")
		h.bAnnuler = bouton(pc, "ANNULER", v2(670, 108), v2(170, 70), "bleu")
		h.bConfirmer = bouton(pc, "CONFIRMER", v2(852, 108), v2(170, 70), "or")
		h.bAttaque.MouseButton1Click:Connect(function() self:changerMode("normal") end)
		h.bCapacite.MouseButton1Click:Connect(function() self:changerMode("capacite") end)
		h.bAnnuler.MouseButton1Click:Connect(function() self:annuler() end)
		h.bConfirmer.MouseButton1Click:Connect(function() self:confirmerAttente() end)
		-- fin du tour
		h.bFin, h.bFinTxt = bouton(sc, "FIN DU TOUR", v2(1536, 900), v2(360, 120), "or")
		h.bFin.MouseButton1Click:Connect(function() self:demanderFinTour() end)
		h.aide = txt(sc, "", 13, { Position = v2(1536, 1024), Size = v2(360, 52), TextColor3 = GRIS, FontFace = K.POLICE_FINE, TextWrapped = true })
		-- pause et vue
		h.bPause = bouton(sc, "PAUSE", v2(1712, 18), v2(184, 58), "bleu")
		h.bPause.MouseButton1Click:Connect(function() self:ouvrirPause() end)
		h.bVue = bouton(sc, "VUE", v2(1536, 18), v2(160, 58), "bleu")
		h.bVue.MouseButton1Click:Connect(function() self.vue = (self.vue == 1) and 2 or 1; K.son(SONS.selection, 0.25, 1.2) end)
		-- info de case (survol)
		h.infoCase = txt(sc, "", 17, { Position = v2(440, 828), Size = v2(1040, 28), TextColor3 = CLAIR, FontFace = K.POLICE_FINE })
		-- annonces
		h.toast = txt(sc, "", 34, { Position = v2(360, 230), Size = v2(1200, 50), TextColor3 = OR_CLAIR, TextTransparency = 1 })
		K.contour(h.toast, Color3.fromRGB(6, 12, 30), 3)
		h.banniere = K.new("Frame", { Position = v2(0, 440), Size = v2(1920, 150), BackgroundColor3 = NUIT, BackgroundTransparency = 1, BorderSizePixel = 0 }, sc)
		h.banniereTxt = txt(h.banniere, "", 70, { Size = UDim2.fromScale(1, 1), TextColor3 = OR_CLAIR, TextTransparency = 1 })
		K.contour(h.banniereTxt, Color3.fromRGB(6, 12, 30), 4)
		self:majAppareil(self.appareil)
	end

	-- ===================== mises a jour =====================
	local function etatUnite(u)
		if not u.vivant then return "Hors de combat" end
		local l = {}
		if u.camp == "J" then
			l[#l + 1] = u.bouge and "déplacé" or "peut bouger"
			l[#l + 1] = u.agi and "a agi" or "peut agir"
		end
		l[#l + 1] = (u.rech or 0) > 0 and ("capacité dans " .. u.rech) or "capacité prête"
		if (u.bouclier or 0) > 0 then l[#l + 1] = "bouclier " .. u.bouclier end
		if u.chef then l[#l + 1] = "COMMANDANT" end
		return table.concat(l, "  ·  ")
	end
	ST.etatUnite = etatUnite

	function ST:majRosters()
		local st = self.st
		if not st then return end
		for camp, l in pairs(self.hud.rosters) do
			for id, r in pairs(l) do
				local u = st.unites[id]
				r.f.Visible = u ~= nil
				if u then
					r.pv.Text = u.pv .. " / " .. u.pvMax
					K.tween(r.barre, 0.25, { Size = UDim2.fromScale(math.clamp(u.pv / u.pvMax, 0, 1), 1) })
					r.bouclier.Size = UDim2.fromScale(math.clamp((u.bouclier or 0) / u.pvMax, 0, 1), 1)
					r.etat.Text = etatUnite(u)
					r.f.BackgroundTransparency = u.vivant and 0.1 or 0.6
					r.nom.TextColor3 = u.vivant and BLANC or GRIS
					r.nom.Text = C.UNITES[u.type].nom .. (u.chef and "  👑" or "")
					local sel = self.sel == id
					r.tr.Thickness = sel and 3 or 1.5
					r.tr.Transparency = sel and 0 or 0.4
					local fini = camp == "J" and u.vivant and u.bouge and u.agi
					r.gl.TextTransparency = fini and 0.5 or 0
				end
			end
		end
	end

	local function texteObjectif(self)
		local st = self.st
		local sc = self.scenario
		if not st or not sc then return "" end
		local o = st.objectif
		if o == "zones" then return ("Points de zones : toi %d  ·  ennemi %d   (objectif %d)"):format(st.points.J, st.points.I, st.objectifPoints or 0)
		elseif o == "defense" then return ("Sceaux de l'autel : %d / %d   ·   tiens jusqu'à la fin du tour %d"):format(math.max(0, (st.objectifPoints or 3) - st.points.I), st.objectifPoints or 3, st.limite)
		elseif o == "priorite" then return "Abats le Commandant ennemi (couronne)  ·  avant la fin du tour " .. st.limite
		elseif o == "cristal" then
			local t = "Capture le cristal rouge  ·  protège ton cristal bleu"
			if st.attente.J then t = "Ton unité est sur le cristal ennemi : tiens-le jusqu'à ton prochain tour !" end
			if st.attente.I then t = "DANGER : l'ennemi tient ton cristal, chasse-le avant la fin de ton tour !" end
			return t
		end
		return "Élimine toute l'armée ennemie  ·  limite : tour " .. st.limite
	end

	function ST:majHud()
		local st = self.st
		local h = self.hud
		if not st or not h then return end
		h.tour.Text = ("TOUR %d / %d"):format(st.tour, st.limite)
		local nJ, nI = #R.Vivantes(st, "J"), #R.Vivantes(st, "I")
		h.unitesTxt.Text = ("Unités : %d alliées  ·  %d ennemies   ·   référence %d tours"):format(nJ, nI, st.ref or 0)
		local monTour = self.phaseClient == "joueur" or self.phaseClient == "tuto"
		if self.phaseClient == "intro" then h.camp.Text = "PRÉSENTATION"; h.camp.TextColor3 = OR
		elseif monTour then h.camp.Text = "À TOI DE JOUER"; h.camp.TextColor3 = VERT
		elseif self.phaseClient == "fin" then h.camp.Text = "PARTIE TERMINÉE"; h.camp.TextColor3 = OR
		else h.camp.Text = "TOUR ENNEMI"; h.camp.TextColor3 = ROUGE end
		h.scenario.Text = self.scenario and ((self.scenario.nom or "") .. "   ·   " .. ((C.ENVIRONNEMENTS[self.scenario.env] or {}).nom or "") .. "   ·   " .. (C.DIFFICULTES[self.diff or 1] or C.DIFFICULTES[1]).nom) or ""
		h.objectif.Text = (C.OBJECTIFS[st.objectif] or {}).nom and string.upper((C.OBJECTIFS[st.objectif]).nom) or ""
		h.progression.Text = texteObjectif(self)
		h.bFin.Visible = monTour
		h.bFin.Active = monTour and not self.occupe
		h.bFinTxt.TextTransparency = (monTour and not self.occupe) and 0 or 0.5
		self:majRosters()
		self:majCarte()
	end

	function ST:majCarte()
		local h = self.hud
		local st = self.st
		local id = self.sel or self.info
		local u = id and st and st.unites[id]
		local monTour = self.phaseClient == "joueur" or self.phaseClient == "tuto"
		if not u then
			h.carteGly.Text = ""; h.carteNom.Text = monTour and "Sélectionne une unité" or "Observe le plateau"
			h.carteRole.Text = monTour and "Clique sur une de tes figurines (ou touches 1 à 4)." or "L'adversaire réfléchit et agit..."
			h.carteStats.Text = ""; h.cartePassif.Text = ""; h.carteCap.Text = ""
			for _, b in ipairs({ h.bAttaque, h.bCapacite, h.bAnnuler, h.bConfirmer }) do b.Visible = false end
			return
		end
		local Dd = C.UNITES[u.type]
		h.carteGly.Text = GLY[u.type]
		h.carteGly.TextColor3 = u.camp == "J" and Color3.fromRGB(120, 180, 255) or ROUGE
		h.carteNom.Text = Dd.nom .. (u.camp == "J" and "" or "  (ennemi)") .. (u.chef and "  👑 Commandant" or "")
		h.carteRole.Text = Dd.role .. "   ·   " .. etatUnite(u)
		h.carteStats.Text = ("PV %d/%d   ·   ATQ %d   ·   MOUV %d   ·   PORTÉE %d-%d%s"):format(u.pv, u.pvMax, Dd.atq, Dd.mouv, Dd.portee[1], Dd.portee[2], Dd.ligne and " (ligne)" or (Dd.vue and " (vue)" or ""))
		h.cartePassif.Text = "Passif — " .. Dd.passif.nom .. " : " .. Dd.passif.texte
		local cap = Dd.capacite
		h.carteCap.Text = "Capacité — " .. cap.nom .. ((u.rech or 0) > 0 and ("  (recharge : " .. u.rech .. " tour(s))") or "  (PRÊTE)") .. " : " .. cap.texte
		local mienne = u.camp == "J" and monTour and self.sel == id
		h.bAttaque.Visible = mienne
		h.bCapacite.Visible = mienne
		h.bAnnuler.Visible = mienne
		h.bConfirmer.Visible = mienne and self.attente ~= nil
		if mienne then
			local capOk = not u.agi and (u.rech or 0) == 0
			h.bCapacite.Active = capOk
			h.bCapacite.Libelle.TextTransparency = capOk and 0 or 0.55
			h.bAttaque.Libelle.TextTransparency = u.agi and 0.55 or 0
			h.bCapacite.Libelle.Text = self.mode == "capacite" and "▶ CAPACITÉ" or "CAPACITÉ"
			h.bAttaque.Libelle.Text = self.mode == "normal" and "▶ ATTAQUE" or "ATTAQUE"
		end
	end

	function ST:journal(texte, couleur)
		table.insert(self.lignesJournal, 1, { t = texte, c = couleur or BLANC })
		while #self.lignesJournal > 9 do table.remove(self.lignesJournal) end
		for i, l in ipairs(self.hud.journal) do
			local e = self.lignesJournal[i]
			l.Text = e and e.t or ""
			l.TextColor3 = e and e.c or BLANC
			l.TextTransparency = e and math.min(0.6, (i - 1) * 0.07) or 0
		end
	end

	function ST:toast(texte, couleur, duree)
		local t = self.hud.toast
		t.Text = texte; t.TextColor3 = couleur or OR_CLAIR
		t.TextTransparency = 0
		self.toastId = (self.toastId or 0) + 1
		local n = self.toastId
		task.delay(duree or 2.2, function()
			if self.toastId == n and t.Parent then K.tween(t, 0.5, { TextTransparency = 1 }) end
		end)
	end

	function ST:banniereTour(texte, couleur)
		local b, t = self.hud.banniere, self.hud.banniereTxt
		t.Text = texte; t.TextColor3 = couleur or OR_CLAIR
		b.BackgroundTransparency = 0.35; t.TextTransparency = 0
		b.Position = v2(-1920, 440)
		K.tween(b, 0.35, { Position = v2(0, 440) }, Enum.EasingStyle.Quart)
		K.son(SONS.tour, 0.35, 1)
		task.delay(1.15, function()
			if b.Parent then
				K.tween(b, 0.35, { Position = v2(1920, 440), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
				K.tween(t, 0.35, { TextTransparency = 1 })
			end
		end)
	end

	function ST:prevision(texte)
		local h = self.hud
		h.prevision.Visible = texte ~= nil
		h.previsionTxt.Text = texte or ""
	end

	function ST:montrerInfoUnite(id, survol)
		if survol and self.sel then return end
		self.info = id
		self:majCarte()
	end

	-- ===================== fenetres =====================
	function ST:fermerFenetre()
		if self.fenetre then self.fenetre:Destroy(); self.fenetre = nil end
	end
	function ST:confirmer(texte, oui, non)
		self:fermerFenetre()
		local voile = K.new("TextButton", { Text = "", AutoButtonColor = false, Size = v2(1920, 1080), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 80 }, self.scene)
		self.fenetre = voile
		local p = panneau(voile, v2(560, 380), v2(800, 300), { ZIndex = 81 })
		local t = txt(p, texte, 28, { Position = v2(40, 30), Size = v2(720, 150), TextWrapped = true, TextColor3 = BLANC, ZIndex = 82 })
		local bOui = bouton(p, "OUI", v2(120, 200), v2(240, 72), "or"); bOui.ZIndex = 82; bOui.Libelle.ZIndex = 83
		local bNon = bouton(p, "NON", v2(440, 200), v2(240, 72), "bleu"); bNon.ZIndex = 82; bNon.Libelle.ZIndex = 83
		for _, o in ipairs(p:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex = 82 end end
		self.ouiAttente = oui
		bOui.MouseButton1Click:Connect(function() self.ouiAttente = nil; self:fermerFenetre(); if oui then oui() end end)
		bNon.MouseButton1Click:Connect(function() self:fermerFenetre(); if non then non() end end)
		game:GetService("GuiService").SelectedObject = bNon
	end

	function ST:ouvrirPause()
		if self.phaseClient == "fin" then return end
		self:fermerFenetre()
		K.son(SONS.selection, 0.25, 0.9)
		local voile = K.new("TextButton", { Text = "", AutoButtonColor = false, Size = v2(1920, 1080), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, ZIndex = 80 }, self.scene)
		self.fenetre = voile
		local p = panneau(voile, v2(560, 170), v2(800, 740), { ZIndex = 81 })
		local t = txt(p, "PAUSE", 54, { Position = v2(0, 24), Size = v2(800, 60), TextColor3 = OR_CLAIR, ZIndex = 82 })
		local regles = {
			"Chaque unité peut se déplacer UNE fois et agir UNE fois par tour, dans l'ordre de ton choix.",
			"Dégâts prévisibles : hauteur +25 %, encerclement +15 %, couvert −25 % à distance, zone protectrice −30 %, Gardien voisin −20 %, boucliers.",
			"Cases énergétiques : capacité rechargée d'un tour et +10 PV au début de ton tour. Glace et hauteur coûtent 2 mouvements.",
			(C.OBJECTIFS[self.st and self.st.objectif or "elimination"] or {}).texte or "",
		}
		txt(p, table.concat(regles, "\n\n"), 19, { Position = v2(50, 100), Size = v2(700, 330), TextWrapped = true, TextColor3 = BLANC, FontFace = K.POLICE_FINE, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 82 })
		local bR = bouton(p, "REPRENDRE", v2(200, 450), v2(400, 80), "or")
		local bA = bouton(p, "ABANDONNER", v2(200, 560), v2(400, 80), "danger")
		txt(p, "La partie continue pendant la pause (tour limité à " .. C.TOUR_JOUEUR_MAX .. " s).", 16, { Position = v2(0, 660), Size = v2(800, 40), TextColor3 = GRIS, FontFace = K.POLICE_FINE, ZIndex = 82 })
		for _, o in ipairs(p:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex = 82 end end
		bR.MouseButton1Click:Connect(function() self:fermerFenetre() end)
		bA.MouseButton1Click:Connect(function()
			self:confirmer("Abandonner la partie ?\nAucun record ni étoile ne sera accordé.", function() if self.surQuitter then self.surQuitter() end end)
		end)
		game:GetService("GuiService").SelectedObject = bR
	end

	-- presentation du scenario avant la partie
	function ST:afficherIntro(diff)
		local sc = self.scenario
		local voile = K.new("Frame", { Size = v2(1920, 1080), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, ZIndex = 70 }, self.scene)
		self.intro = voile
		local p = panneau(voile, v2(460, 150), v2(1000, 720), { ZIndex = 71 })
		local D = C.DIFFICULTES[diff] or C.DIFFICULTES[1]
		local env = C.ENVIRONNEMENTS[sc.env] or {}
		local ob = C.OBJECTIFS[sc.objectif] or {}
		local titre = txt(p, string.upper(sc.nom), 56, { Position = v2(0, 26), Size = v2(1000, 64), TextColor3 = BLANC })
		K.or_(titre, 90)
		txt(p, (env.nom or "") .. "   ·   Adversaire : " .. D.nom, 24, { Position = v2(0, 94), Size = v2(1000, 30), TextColor3 = D.couleur, FontFace = K.POLICE_FINE })
		local lignes = {
			{ "OBJECTIF  ·  " .. string.upper(ob.nom or ""), ob.texte or "", OR_CLAIR },
			{ "TERRAIN", env.texte or "", CLAIR },
			{ "TOURS", ("Limite : %d tours   ·   référence (étoile Hyper) : %d tours"):format(sc.limite, sc.ref), CLAIR },
			{ "ADVERSAIRE", D.texte .. ". L'IA utilise les mêmes unités et les mêmes règles que toi.", CLAIR },
		}
		for i, l in ipairs(lignes) do
			local y = 150 + (i - 1) * 108
			txt(p, l[1], 20, { Position = v2(60, y), Size = v2(880, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR })
			txt(p, l[2], 21, { Position = v2(60, y + 28), Size = v2(880, 72), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = l[3], TextWrapped = true, FontFace = K.POLICE_FINE })
		end
		local b = bouton(p, "COMMENCER", v2(330, 600), v2(340, 90), "or")
		for _, o in ipairs(voile:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex = 72 end end
		b.MouseButton1Click:Connect(function() self:commencerPartie() end)
		game:GetService("GuiService").SelectedObject = b
		K.son(SONS.souffle, 0.3, 1)
	end
	function ST:cacherIntro()
		if self.intro then
			local i = self.intro
			self.intro = nil
			for _, o in ipairs(i:GetDescendants()) do
				if o:IsA("TextLabel") or o:IsA("TextButton") then K.tween(o, 0.3, { TextTransparency = 1 }) end
				if o:IsA("GuiObject") then K.tween(o, 0.3, { BackgroundTransparency = 1 }) end
			end
			K.tween(i, 0.3, { BackgroundTransparency = 1 })
			task.delay(0.35, function() i:Destroy() end)
		end
	end

	-- ecran de fin (avant les resultats du client commun)
	function ST:ecranFin(gagnant, raison)
		local voile = K.new("Frame", { Size = v2(1920, 1080), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 75 }, self.scene)
		self.voileFin = voile
		K.tween(voile, 0.6, { BackgroundTransparency = gagnant == "J" and 0.75 or 0.45 })
		local mot = gagnant == "J" and "VICTOIRE" or (gagnant == "I" and "DÉFAITE" or "ÉGALITÉ")
		local t = txt(voile, mot, 140, { Position = v2(0, 330), Size = v2(1920, 170), TextColor3 = gagnant == "J" and BLANC or (gagnant == "I" and Color3.fromRGB(255, 120, 140) or CLAIR), ZIndex = 76 })
		if gagnant == "J" then K.or_(t, 90) end
		K.contour(t, Color3.fromRGB(6, 12, 30), 4)
		local sc = K.new("UIScale", { Scale = 0.3 }, t)
		K.tween(sc, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
		local r = txt(voile, raison or "", 32, { Position = v2(0, 510), Size = v2(1920, 40), TextColor3 = OR_CLAIR, TextTransparency = 1, ZIndex = 76 })
		task.delay(0.5, function() if r.Parent then K.tween(r, 0.5, { TextTransparency = 0 }) end end)
	end

	-- barre de vie au-dessus d'une figurine
	function ST:creerEtiquette(id, modele)
		local u = self.st.unites[id]
		local bb = K.new("BillboardGui", { Name = "Etiquette", Size = UDim2.fromOffset(120, 34), StudsOffsetWorldSpace = Vector3.new(0, 5.6, 0), AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 400 }, modele)
		bb.Adornee = modele:FindFirstChild("Socle")
		local forme = K.new("Frame", { Position = v2(0, 6), Size = v2(22, 22), BackgroundColor3 = u.camp == "J" and SAPHIR or Color3.fromRGB(140, 20, 50), BorderSizePixel = 0, Rotation = u.camp == "J" and 0 or 45 }, bb)
		K.coins(forme, u.camp == "J" and 11 or 3)
		K.trait(forme, OR, 1.5, 0)
		local fond = K.new("Frame", { Position = v2(28, 10), Size = v2(90, 14), BackgroundColor3 = Color3.fromRGB(6, 10, 24), BorderSizePixel = 0 }, bb)
		K.coins(fond, 5)
		local barre = K.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = u.camp == "J" and Color3.fromRGB(90, 170, 255) or ROUGE, BorderSizePixel = 0 }, fond)
		K.coins(barre, 5)
		local bouc = K.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 240, 190), BorderSizePixel = 0, BackgroundTransparency = 0.15 }, fond)
		K.coins(bouc, 5)
		local rech = txt(bb, "", 13, { Position = v2(28, -6), Size = v2(90, 14), TextColor3 = OR_CLAIR, TextXAlignment = Enum.TextXAlignment.Right, FontFace = K.POLICE_CHIFFRES })
		return { bb = bb, barre = barre, bouc = bouc, rech = rech }
	end
	function ST:majEtiquette(id)
		local f = self.figs[id]
		local u = self.st.unites[id]
		if not f or not u or not f.etiquette then return end
		local e = f.etiquette
		e.bb.Enabled = u.vivant
		K.tween(e.barre, 0.3, { Size = UDim2.fromScale(math.clamp(u.pv / u.pvMax, 0, 1), 1) })
		e.bouc.Size = UDim2.fromScale(math.clamp((u.bouclier or 0) / u.pvMax, 0, 1), 1)
		e.rech.Text = (u.rech or 0) > 0 and ("⟳" .. u.rech) or "★"
		e.rech.TextColor3 = (u.rech or 0) > 0 and GRIS or OR_CLAIR
	end

	function ST:majAppareil(app)
		self.appareil = app or self.appareil
		if not self.hud then return end
		local t = {
			clavier = "Clic : choisir / agir  ·  1-4 : unités  ·  C : capacité  ·  Espace : fin du tour  ·  Échap : annuler",
			tactile = "Touche une figurine puis une case  ·  deux touches pour confirmer une attaque",
			manette = "Croix : curseur  ·  A : agir  ·  B : annuler  ·  X : capacité  ·  Y : fin du tour  ·  LB/RB : unités",
		}
		self.hud.aide.Text = t[self.appareil] or t.clavier
	end
end
