-- AzureNetworkClient.Aides : ergonomie et comprehension d'Azure Network (etape 7 bis, 14/12/2026 ; maquettes validees).
-- Affichage seulement : aucune regle, aucune carte, aucun calcul du serveur n'est touche. Tout vient de l'evaluation
-- locale (AzureNetworkLogique.Evaluer), deja utilisee par le client pour l'apercu.
--   * Selection : la tour ENTIERE (socle, corps, cristal, badge) est une zone de selection, mesuree a l'ecran a partir
--     de la camera reelle (aucun decalage fixe) ; petite tolerance ; a egalite, la tour la plus proche de la camera.
--   * Badges : la forme dit le role (hexagone or + eclair = produit ; losange saphir = transporte ; rond azur = recoit),
--     la couleur et le symbole disent l'etat (vert + coche, ambre + triangle, rouge + losange : code D-56).
--   * Bilan d'energie : produite, attendue, livree, manque, surplus, perdue en route, bloquee dans les relais, reserve.
--     Les chiffres respectent la conservation : produite = reserve + perdue + bloquee + recue par les phares.
local AP = script.Parent.Parent
local L = require(AP:WaitForChild("AzureNetworkLogique"))

local A = {}
A.PLANCHE = "rbxassetid://109309205433856" -- planche originale (Assets/UI/Azure Network/icones/planche_7bis.py)
A.P = { eclair = 0, hexa_plein = 1, hexa_contour = 2, losange_plein = 3, losange_contour = 4, rond_plein = 5, rond_contour = 6,
	anneau = 7, phare = 8, relais = 9, instable = 10, echangeur = 11, faille = 12, oeil = 13, surplus = 14, manque = 15, ok = 16,
	fleche = 17, aide = 18, doigt = 19, source = 20, bloque = 21 }
local V = Vector3.new
local RGB = Color3.fromRGB
A.C = {
	nuit = RGB(8, 14, 34), or_ = RGB(200, 166, 108), orp = RGB(236, 210, 150), azur = RGB(86, 182, 255), azurp = RGB(176, 224, 255),
	saphir = RGB(112, 150, 255), texte = RGB(236, 240, 248), doux = RGB(170, 186, 216), eteint = RGB(64, 82, 122),
	ok = RGB(143, 227, 201), ambre = RGB(242, 182, 75), alerte = RGB(255, 122, 102),
}
local C = A.C
-- hauteur (studs au-dessus du plateau) : haut de la tour et pastille, par type ; rayons de la silhouette (studs)
A.HAUT = { G = 6.1, P = 4.5, R = 4.2, U = 3.6 }
A.BADGE = { G = 6.56, P = 4.96, R = 4.56, U = 4.46 }
A.NOMS = { G = "GÉNÉRATEUR", P = "PHARE", R = "RELAIS", U = "NŒUD INSTABLE", X = "ÉCHANGEUR", F = "FAILLE" }
A.ROLES = {
	G = "Produit l'énergie : c'est une source.",
	R = "Transporte l'énergie : tout ce qu'il reçoit doit repartir.",
	U = "Transporte l'énergie, sans dépasser son débit maximum.",
	P = "Reçoit l'énergie : c'est une destination.",
}

function A.Picto(parent, nom, couleur, props)
	local k = A.P[nom] or A.P.aide
	local i = Instance.new("ImageLabel")
	i.Name = "Picto_" .. nom
	i.BackgroundTransparency = 1
	i.Image = A.PLANCHE
	i.ImageRectSize = Vector2.new(128, 128)
	i.ImageRectOffset = Vector2.new((k % 8) * 128, (k // 8) * 128)
	i.ImageColor3 = couleur or C.azurp
	i.ScaleType = Enum.ScaleType.Fit
	i.Size = UDim2.fromScale(1, 1)
	for kk, v in pairs(props or {}) do i[kk] = v end
	i.Parent = parent
	return i
end
function A.ChangerPicto(img, nom)
	local k = A.P[nom] or A.P.aide
	img.ImageRectOffset = Vector2.new((k % 8) * 128, (k // 8) * 128)
end

-- ================= selection : silhouette de la tour a l'ecran =================
-- pos : position d'une entree (InputObject.Position), dans le repere de l'ecran sous la barre Roblox.
-- Camera:WorldToScreenPoint renvoie exactement ce repere : la barre (quelle que soit sa hauteur) est prise en compte
-- par le moteur, sans decalage fixe. Chaque tour = une pile de disques (socle large, corps, cristal, badge).
local function echantillons(t)
	local h, hb = A.HAUT[t], A.BADGE[t]
	return { { 0.3, 2.35 }, { 0.85, 2.0 }, { h * 0.4, 1.15 }, { h * 0.7, 1.0 }, { h, 0.9 }, { hb, 1.25 } }
end
A.Echantillons = echantillons
-- renvoie l'index du noeud vise (ou nil), et le detail { coeur = bool, d = ecart en pixels }
function A.NoeudSous(cam, monde, carte, Wm, pos, tolerance)
	local focale = (cam.ViewportSize.Y / 2) / math.tan(math.rad(cam.FieldOfView / 2))
	local coeur, profCoeur, proche, dProche = nil, math.huge, nil, math.huge
	for i = 1, carte.n * carte.n do
		local e = carte.cases[i]
		if e and L.NOEUD[e.t] then
			local base = Wm.Point(monde, i)
			local ecart, prof = math.huge, nil
			for _, s in ipairs(echantillons(e.t)) do
				local p = cam:WorldToScreenPoint(base + V(0, s[1], 0))
				if p.Z > 0 then
					local r = s[2] * focale / p.Z
					local d = (Vector2.new(p.X, p.Y) - pos).Magnitude - r
					if d < ecart then ecart = d end
					prof = prof or p.Z
				end
			end
			if prof then
				if ecart <= 0 then
					if prof < profCoeur then coeur, profCoeur = i, prof end
				elseif ecart <= tolerance and ecart < dProche then
					proche, dProche = i, ecart
				end
			end
		end
	end
	if coeur then return coeur, true end
	return proche, false
end

-- ================= badges =================
-- BillboardGui de 104 x 52 (ajuste a l'ecran par le client, comme les autres pastilles) :
-- ligne 1 = forme du role + valeur ; ligne 2 = etiquette d'etat (seulement si utile).
local function cadreScale(parent, nom, x, y, w, h, props)
	local f = Instance.new("Frame")
	f.Name = nom; f.BackgroundTransparency = 1; f.BorderSizePixel = 0
	f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h)
	for k, v in pairs(props or {}) do f[k] = v end
	f.Parent = parent
	return f
end
local function texteScale(parent, nom, taille, couleur, props)
	local t = Instance.new("TextLabel")
	t.Name = nom; t.BackgroundTransparency = 1; t.TextSize = taille; t.TextColor3 = couleur
	t.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
	t.TextStrokeTransparency = 0.55; t.TextStrokeColor3 = C.nuit
	t.Size = UDim2.fromScale(1, 1)
	for k, v in pairs(props or {}) do t[k] = v end
	t.Parent = parent
	return t
end

-- anneau de progression (deux moities decoupees, degrade a bord franc : aucune image tournee)
local function anneauProgression(parent)
	local fond = A.Picto(parent, "anneau", C.eteint, { Name = "AnneauFond", ImageTransparency = 0.25, ZIndex = 2 })
	local moities = {}
	for k = 1, 2 do
		local clip = cadreScale(parent, "Moitie" .. k, (k == 1) and 0.5 or 0, 0, 0.5, 1, { ClipsDescendants = true, ZIndex = 3 })
		local img = A.Picto(clip, "anneau", C.azur, { Size = UDim2.fromScale(2, 1), Position = UDim2.fromScale((k == 1) and -1 or 0, 0), ZIndex = 3 })
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0),
			NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = img
		moities[k] = { img = img, g = g }
	end
	return { fond = fond, moities = moities }
end
local function majAnneau(a, f, couleur)
	f = math.clamp(f, 0, 1)
	local theta = f * 360
	a.moities[1].g.Rotation = math.clamp(theta, 0, 180)
	a.moities[2].g.Rotation = 180 + math.clamp(theta - 180, 0, 180)
	a.moities[1].img.Visible = theta > 0.5
	a.moities[2].img.Visible = theta > 180.5
	a.moities[1].img.ImageColor3 = couleur
	a.moities[2].img.ImageColor3 = couleur
end

local FORMES = {
	G = { plein = "hexa_plein", contour = "hexa_contour", picto = "eclair", coul = C.orp, pictoCoul = RGB(255, 214, 120) },
	R = { plein = "losange_plein", contour = "losange_contour", picto = "relais", coul = C.saphir, pictoCoul = C.azurp },
	U = { plein = "losange_plein", contour = "losange_contour", picto = "instable", coul = C.or_, pictoCoul = C.azurp },
	P = { plein = "rond_plein", contour = nil, picto = "phare", coul = C.azur, pictoCoul = C.azur },
}
A.FORMES = FORMES

function A.CreerBadge(Wm, monde, parent, i, e)
	local b = Instance.new("BillboardGui")
	b.Name = "BadgeRole"
	b.LightInfluence = 0; b.AlwaysOnTop = false; b.MaxDistance = 250
	b.Size = UDim2.fromOffset(104, 52)
	b:SetAttribute("TailleBase", Vector2.new(104, 52))
	b.Adornee = Wm.Attache(monde, Wm.Point(monde, i) + V(0, A.BADGE[e.t] - 0.35, 0))
	local racine = Instance.new("CanvasGroup")
	racine.Name = "Racine"; racine.BackgroundTransparency = 1; racine.Size = UDim2.fromScale(1, 1)
	racine.Parent = b
	local echelle = Instance.new("UIScale"); echelle.Name = "Pop"; echelle.Parent = racine
	local fo = FORMES[e.t]
	-- forme du role (carre a gauche)
	local forme = cadreScale(racine, "Forme", 0, 0, 0.32, 0.62)
	A.Picto(forme, fo.plein, C.nuit, { Name = "Fond", ImageTransparency = 0.06, ZIndex = 1 })
	local contour = fo.contour and A.Picto(forme, fo.contour, fo.coul, { Name = "Contour", ZIndex = 2 })
	local anneau = (e.t == "P") and anneauProgression(forme) or nil
	local picto = A.Picto(forme, fo.picto, fo.pictoCoul, { Name = "Role", Size = UDim2.fromScale(0.54, 0.54), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), ZIndex = 4 })
	-- valeur (pilule a droite)
	local pil = cadreScale(racine, "Valeur", 0.27, 0.08, 0.7, 0.46, { BackgroundTransparency = 0.12, BackgroundColor3 = C.nuit, ZIndex = 0 })
	local coin = Instance.new("UICorner"); coin.CornerRadius = UDim.new(0.5, 0); coin.Parent = pil
	local trait = Instance.new("UIStroke"); trait.Color = fo.coul; trait.Thickness = 1.4; trait.Transparency = 0.25; trait.Parent = pil
	local valeur = texteScale(pil, "Texte", 16, C.texte, { Position = UDim2.fromScale(0.14, 0), Size = UDim2.fromScale(0.84, 1), RichText = true })
	local pips
	if e.t == "R" or e.t == "U" then
		pips = cadreScale(pil, "Ports", 0.16, 0.22, 0.8, 0.56)
		local l = Instance.new("UIListLayout"); l.FillDirection = Enum.FillDirection.Horizontal; l.Padding = UDim.new(0.04, 0)
		l.VerticalAlignment = Enum.VerticalAlignment.Center; l.SortOrder = Enum.SortOrder.LayoutOrder; l.Parent = pips
		for k = 1, (e.k or 4) do
			local p = A.Picto(pips, "losange_plein", C.eteint, { Name = "Port" .. k, LayoutOrder = k, Size = UDim2.fromScale(0.15, 0.72) })
			local ar = Instance.new("UIAspectRatioConstraint"); ar.Parent = p
		end
		if e.t == "U" then valeur.Size = UDim2.fromScale(0.36, 1); valeur.Position = UDim2.fromScale(0.62, 0); pips.Size = UDim2.fromScale(0.5, 0.56) end
	end
	-- etiquette d'etat (ligne 2)
	local tag = cadreScale(racine, "Etat", 0.04, 0.64, 0.94, 0.36, { BackgroundTransparency = 0.1, BackgroundColor3 = C.nuit, Visible = false })
	local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0.5, 0); c2.Parent = tag
	local sym = A.Picto(tag, "manque", C.ambre, { Name = "Symbole", Size = UDim2.fromScale(0.2, 0.86), Position = UDim2.fromScale(0.03, 0.07) })
	local tagTexte = texteScale(tag, "Texte", 12, C.ambre, { Position = UDim2.fromScale(0.22, 0), Size = UDim2.fromScale(0.76, 1), TextXAlignment = Enum.TextXAlignment.Left })
	b.Parent = parent
	return { b = b, racine = racine, pop = echelle, contour = contour, anneau = anneau, picto = picto, pilule = pil, trait = trait, valeur = valeur,
		pips = pips, tag = tag, sym = sym, tagTexte = tagTexte, t = e.t, i = i }
end

-- etat d'un noeud pour l'affichage : "ok" (vert), "manque" (ambre), "trop" (rouge), "attente" (ambre : energie a envoyer), nil
function A.EtatNoeud(e, N)
	if not N then return nil end
	if N.etat == "trop" then
		if (e.t == "R" or e.t == "U") and not N.surchauffe and N.ports <= L.Ports(e) and (N.fuite or 0) > 0 then return "attente" end
		return "trop"
	end
	if e.t == "P" then return (N.etat == "ok") and "ok" or ((N.entree > 0) and "manque" or nil) end
	if e.t == "G" then return nil end
	if N.etat == "manque" and (N.entree > 0 or N.demande > 0) then return "manque" end
	if N.entree > 0 and N.etat == "ok" then return "ok" end
	return nil
end
local COUL_ETAT = { ok = C.ok, manque = C.ambre, attente = C.ambre, trop = C.alerte }
local SYMB_ETAT = { ok = "ok", manque = "manque", attente = "manque", trop = "surplus" }
A.COUL_ETAT, A.SYMB_ETAT = COUL_ETAT, SYMB_ETAT

-- met a jour un badge d'apres l'evaluation (informations dynamiques)
function A.MajBadge(bd, e, N, attenue)
	if not bd or not bd.b.Parent then return end
	local fo = FORMES[e.t]
	local etat = A.EtatNoeud(e, N)
	local coulEtat = etat and COUL_ETAT[etat] or fo.coul
	bd.trait.Color = coulEtat
	bd.trait.Transparency = etat and 0 or 0.25
	if bd.contour then bd.contour.ImageColor3 = (etat == "trop") and C.alerte or fo.coul end
	bd.racine.GroupTransparency = attenue and 0.62 or 0
	local tag, tagCoul = nil, nil
	if e.t == "G" then
		local dispo = e.p - (N and N.demande or 0)
		local coul = (dispo < 0) and "#FF7A66" or ((dispo == 0) and "#AAB8D8" or "#F4E0AE")
		bd.valeur.Text = string.format('<font color="%s">%d</font><font size="11" color="#AAB8D8"> / %d</font>', coul, math.max(dispo, 0), e.p)
		if dispo < 0 then tag, tagCoul = "surrégime : " .. (-dispo) .. " de trop", C.alerte end
	elseif e.t == "P" then
		local recu = N and N.entree or 0
		local coul = (etat == "ok") and "#8FE3C9" or ((etat == "trop") and "#FF7A66" or ((recu > 0) and "#F2B64B" or "#ECF0F8"))
		bd.valeur.Text = string.format('<font color="%s">%d</font><font size="11" color="#AAB8D8"> / %d</font>', coul, recu, e.d)
		majAnneau(bd.anneau, (e.d > 0) and (recu / e.d) or 0, (etat == "ok") and C.ok or ((etat == "trop") and C.alerte or C.ambre))
		bd.picto.ImageColor3 = (etat == "ok") and C.ok or C.azur
		if etat == "trop" then tag, tagCoul = (recu - e.d) .. " de trop", C.alerte
		elseif etat == "manque" then tag, tagCoul = "manque " .. (e.d - recu), C.ambre end
	else
		local ports = N and N.ports or 0
		for k, p in ipairs(bd.pips:GetChildren()) do
			if p:IsA("ImageLabel") then
				local n = tonumber(string.match(p.Name, "%d+")) or 0
				p.ImageColor3 = (n <= ports) and ((ports > L.Ports(e)) and C.alerte or C.azurp) or C.eteint
			end
		end
		if e.t == "U" then bd.valeur.Text = string.format('<font size="11" color="#AAB8D8">max</font> %d', e.max or 0) else bd.valeur.Text = "" end
		if N then
			if ports > L.Ports(e) then tag, tagCoul = "ports : " .. ports .. " / " .. L.Ports(e), C.alerte
			elseif N.surchauffe then tag, tagCoul = "surchauffe : " .. N.entree .. " / " .. e.max, C.alerte
			elseif etat == "attente" then tag, tagCoul = N.fuite .. " à envoyer", C.ambre
			elseif etat == "manque" then tag, tagCoul = "manque " .. (N.demande - N.entree), C.ambre
			elseif etat == "ok" then tag, tagCoul = "équilibré", C.ok end
		end
	end
	bd.tag.Visible = tag ~= nil
	if tag then
		bd.tagTexte.Text = tag
		bd.tagTexte.TextColor3 = tagCoul
		bd.sym.ImageColor3 = tagCoul
		A.ChangerPicto(bd.sym, (tagCoul == C.alerte) and "surplus" or ((tagCoul == C.ok) and "ok" or "manque"))
	end
	return etat
end

-- ================= bilan d'energie =================
-- Toujours exact : produite = reserve + perdue + bloquee + recue par les phares (aucune energie creee ni oubliee).
-- En cas de boucle, la circulation n'a pas de sens : le bilan n'est pas affiche (plutot que des chiffres trompeurs).
function A.Bilan(carte, g, E)
	if not E or E.boucle then return { boucle = true } end
	local b = { production = 0, attendue = 0, recue = 0, livree = 0, manque = 0, surplus = 0, perdue = 0, bloquee = 0, reserve = 0 }
	for _, i in ipairs(g.noeuds) do
		local e, N = carte.cases[i], E.noeuds[i]
		if e.t == "G" then b.production += e.p; b.reserve += (e.p - N.sortie)
		elseif e.t == "P" then
			b.attendue += e.d
			b.recue += N.entree
			b.livree += math.min(N.entree, e.d)
			b.manque += math.max(0, e.d - N.entree)
			b.surplus += math.max(0, N.entree - e.d)
		else b.bloquee += math.max(0, N.entree - N.sortie) end
	end
	for _, x in pairs(E.liens) do b.perdue += x.perdu end
	b.coherent = (b.production == b.reserve + b.perdue + b.bloquee + b.recue)
	return b
end
function A.TexteBilan(b, court)
	if b.boucle then return "Bilan indisponible : le réseau forme une boucle." end
	local t = { (court and "" or "Énergie : ") .. "livrée " .. b.livree .. " / " .. b.attendue }
	if b.manque > 0 then t[#t + 1] = "manque " .. b.manque end
	if b.surplus > 0 then t[#t + 1] = "surplus " .. b.surplus end
	if b.perdue > 0 then t[#t + 1] = "perdue en route " .. b.perdue end
	if b.bloquee > 0 then t[#t + 1] = "bloquée " .. b.bloquee end
	-- (7 bis) energie restee aux generateurs : sans elle, la somme affichee ne retomberait pas sur la production
	if (b.reserve or 0) > 0 and b.reserve < b.production then t[#t + 1] = "non envoyée " .. b.reserve end
	-- surregime : les generateurs envoient plus qu'ils ne produisent (le reseau n'est pas valide) ; on le dit tel quel
	if (b.reserve or 0) < 0 then t[#t + 1] = "surrégime " .. -b.reserve end
	t[#t + 1] = "produite " .. b.production
	return table.concat(t, "  ·  ")
end

-- ================= etat du reseau (lignes cliquables) =================
-- niveau : "phrases" ou "symboles". Renvoie { { texte, couleur, picto, i } }
function A.LignesEtat(carte, g, E, niveau, nom)
	local lignes = {}
	local function ajout(texte, coul, picto, i) lignes[#lignes + 1] = { texte, coul, picto, i } end
	for _, p in ipairs(E.problemes) do
		local n = p.i and nom(p.i)
		local court = niveau == "symboles"
		if p.code == "phare_manque" then ajout(court and (n .. "  " .. p.v .. "/" .. p.d) or ("Phare " .. n .. " : " .. p.v .. " / " .. p.d .. ", manque " .. (p.d - p.v)), C.ambre, "manque", p.i)
		elseif p.code == "phare_trop" then ajout(court and (n .. "  " .. p.v .. "/" .. p.d) or ("Phare " .. n .. " : " .. p.v .. " / " .. p.d .. ", " .. (p.v - p.d) .. " de trop"), C.alerte, "surplus", p.i)
		elseif p.code == "surregime" then ajout(court and (n .. "  " .. p.v .. "/" .. p.d) or ("Générateur " .. n .. " : ses conduits demandent " .. p.v .. " pour " .. p.d), C.alerte, "surplus", p.i)
		elseif p.code == "deficit" then ajout(court and (n .. "  −" .. (p.d - p.v)) or ("Relais " .. n .. " : doit envoyer " .. p.d .. ", reçoit " .. p.v), C.ambre, "manque", p.i)
		elseif p.code == "fuite" then ajout(court and (n .. "  " .. (p.v - p.d) .. " à envoyer") or ("Relais " .. n .. " : " .. (p.v - p.d) .. " bloquée (reçoit " .. p.v .. ", envoie " .. p.d .. ")"), C.ambre, "manque", p.i)
		elseif p.code == "surchauffe" then ajout(court and (n .. "  " .. p.v .. "/" .. p.d) or ("Nœud instable " .. n .. " : " .. p.v .. " pour un maximum de " .. p.d), C.alerte, "surplus", p.i)
		elseif p.code == "ports" then ajout(court and (n .. "  ports " .. p.v .. "/" .. p.d) or ("Trop de conduits sur " .. n .. " : " .. p.v .. " pour " .. p.d .. " ports"), C.alerte, "surplus", p.i)
		elseif p.code == "croisement" then
			local l = g.liens[p.lien]
			ajout(court and "croisement" or ("Deux conduits se croisent près de " .. nom(l.a)), C.alerte, "surplus", l.a)
		elseif p.code == "boucle" then
			local i
			for _, x in pairs(E.liens) do if x.boucle then i = x.de; break end end
			ajout(court and "boucle" or "Le réseau forme une boucle", C.alerte, "surplus", i)
		elseif p.code == "budget" then ajout(court and ("matériel " .. p.v .. "/" .. p.d) or ("Matériel dépassé : " .. p.v .. " / " .. p.d), C.alerte, "surplus", nil) end
	end
	if #lignes == 0 then ajout(niveau == "symboles" and "prêt" or "Aucun problème : le réseau semble prêt", C.ok, "ok", nil) end
	if niveau == "phrases" then
		for _, i in ipairs(g.noeuds) do
			local e, N = carte.cases[i], E.noeuds[i]
			if e.t == "P" and N.etat == "ok" then ajout("Phare " .. nom(i) .. " : " .. N.entree .. " / " .. e.d, C.ok, "ok", i) end
		end
	end
	return lignes
end

-- cause courte d'un probleme (explique la regle, jamais quel conduit poser)
function A.Cause(e, N)
	if not N then return nil end
	if e.t == "P" then
		if N.etat == "trop" then return "Un conduit porte 1 (simple) ou 2 (double), sans valeur intermédiaire." end
		if N.etat == "manque" and N.entree > 0 then return "Il doit recevoir exactement sa demande." end
	elseif e.t == "G" then
		if N.etat == "trop" then return "Un générateur ne crée pas plus que sa production." end
	else
		if N.surchauffe then return "Un nœud instable ne supporte pas plus que son maximum." end
		if N.ports > L.Ports(e) then return "Un port accueille un seul conduit." end
		if (N.fuite or 0) > 0 then return "Toute l'énergie reçue par un relais doit repartir." end
		if N.etat == "manque" and N.demande > 0 then return "Un relais n'envoie jamais plus qu'il ne reçoit." end
	end
	return nil
end

return A
