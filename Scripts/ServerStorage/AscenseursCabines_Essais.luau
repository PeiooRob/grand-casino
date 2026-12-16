-- AscenseursCabines_Essais (J2, D-77 ; J3) : essais de l'Ordonnanceur en temps simule (aucun joueur, aucun profil).
-- unitaires() : 19 situations (T17-T19 en J3) ; chevauchement(mode, duree) : departs successifs (J3) ; affluence(scenario, tirages, graine) : forte affluence sur le VRAI Ordonnanceur.
-- Outil de developpement (ServerStorage) : jamais utilise par le jeu.
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local M = {}

local function charger()
	return require(SSS.AscenseursCabines.Ordonnanceur:Clone()), require(RS.AscenseursConfig:Clone())
end

-- monde simule : l'adaptateur est remplace par des tables (dans, seuil) et un journal
function M.Monde(opt)
	local O, CFG = charger()
	opt = opt or {}
	local cfg = table.clone(CFG)
	for k, v in pairs(opt.cfg or {}) do cfg[k] = v end
	local w = { t = 0, refus = {}, dans = {}, seuil = {}, npc = {}, arr = {}, paliers = {}, retours = {}, secours = {}, sorties = {}, rep = {}, msgs = {}, creer = {}, retirer = {}, embarques = {}, refusDepart = {}, saturations = {} }
	w.o = O.nouveau(cfg, function(id, e) return not (w.refus[id] and w.refus[id][e]) end)
	for _, a in ipairs({ "Est", "Ouest" }) do
		for n = 0, 4 do
			w.o:ajouterCabine(a, n)
			w.dans[a .. "_" .. n] = {}
			w.seuil[a .. "_" .. n] = {}
		end
		for i = 1, cfg.TRANSIT_INITIAUX do w.o:ajouterTransit(a, i, 0) end
	end
	local function liste(s)
		local l = {}
		for id in pairs(s) do table.insert(l, id) end
		table.sort(l)
		return l
	end
	function w.exec(acts)
		for _, a in ipairs(acts) do
			if a.type == "embarquer" then
				for _, id in ipairs(a.ids) do w.dans[a.cle][id] = nil; w.embarques[id] = { t = w.t, trajet = a.trajet } end
			elseif a.type == "arriver" then
				for _, id in ipairs(a.ids) do w.dans[a.cle][id] = true; w.arr[id] = { t = w.t, cle = a.cle } end
				if not opt.sansConfirmer then w.o:confirmer(a.trajet, a.cle, #a.ids) end
			elseif a.type == "palier" then
				for _, id in ipairs(a.ids) do w.paliers[id] = { t = w.t, niveau = a.niveau } end
				if not opt.sansConfirmer then w.o:confirmer(a.trajet) end
			elseif a.type == "retour" then
				for _, id in ipairs(a.ids) do w.retours[id] = { t = w.t, niveau = a.niveau } end
				if not opt.sansConfirmer then w.o:confirmer(a.trajet) end
			elseif a.type == "secours" then
				for _, id in ipairs(a.ids) do w.secours[id] = w.t end
			elseif a.type == "sortir" then
				w.dans[a.cle][a.id] = nil; w.sorties[a.id] = w.t
			elseif a.type == "repousser" then
				for _, id in ipairs(a.ids) do w.seuil[a.cle][id] = nil; table.insert(w.rep, { t = w.t, id = id }) end
			elseif a.type == "message" then
				w.msgs[a.id] = w.t
			elseif a.type == "refus" then
				w.refusDepart[a.id] = w.t
			elseif a.type == "saturation" or a.type == "differe" then
				table.insert(w.saturations, w.t)
			elseif a.type == "creerTransit" then
				table.insert(w.creer, a.index)
			elseif a.type == "retirerTransit" then
				table.insert(w.retirer, a.index)
			end
			if opt.surAction then opt.surAction(w, a) end
		end
	end
	function w.pas(n)
		for _ = 1, (n or 1) do
			w.t = math.round((w.t + 0.1) * 10) / 10
			if opt.avant then opt.avant(w) end
			for cle, s in pairs(w.dans) do w.o:observer(cle, liste(s), liste(w.seuil[cle]), w.npc[cle] or false, w.t) end
			w.exec(w.o:tick(w.t))
		end
	end
	function w.jusqua(t)
		while w.t < t - 1e-6 do w.pas(1) end
	end
	function w.propre()
		local b = w.o:bilan()
		return b.trajets == 0 and b.transitsOccupes == 0 and b.reserves == 0 and b.arrivants == 0,
			string.format("trajets %d transits %d reserves %d arrivants %d", b.trajets, b.transitsOccupes, b.reserves, b.arrivants)
	end
	return w
end

function M.unitaires()
	local Monde = M.Monde
	local R = {}
	local function test(nom, f)
		local ok, res = pcall(f)
		table.insert(R, (ok and "OK    " or "ECHEC ") .. nom .. " : " .. tostring(res))
	end
	local function attendu(c, m) if not c then error(m, 2) end end
	local function fin(w)
		w.jusqua(w.t + 12)
		local p, d = w.propre()
		attendu(p, "reservations non liberees : " .. d)
	end

	test("T1 trajet simple 0->3", function()
		local w = Monde()
		w.dans.Est_0[1] = true; w.pas(10)
		attendu(w.o:choisir(1, 3, w.t), "choix refuse")
		local tc = w.t
		w.jusqua(15)
		attendu(w.arr[1] and w.arr[1].cle == "Est_3", "pas arrive")
		local e = w.embarques[1].t
		attendu(math.abs(e - (tc + 2.5 + 0.8)) < 0.15, "depart a " .. e)
		attendu(math.abs(w.arr[1].t - (e + 1.5 + 0.6 * 3)) < 0.15, "arrivee a " .. w.arr[1].t)
		fin(w)
		return string.format("choix %.1f s, depart %.1f s (annonce 2,5 + portes 0,8), trajet %.1f s (1,5 + 3 x 0,6)", tc, e, w.arr[1].t - e)
	end)
	test("T2 destinations multiples", function()
		local w = Monde()
		for i = 1, 5 do w.dans.Est_0[i] = true end
		w.pas(10)
		for i, d in ipairs({ 1, 2, 2, 4, 4 }) do attendu(w.o:choisir(i, d, w.t), "choix " .. i) end
		w.jusqua(20)
		for i, d in ipairs({ 1, 2, 2, 4, 4 }) do attendu(w.arr[i] and w.arr[i].cle == "Est_" .. d, "id " .. i) end
		attendu(w.o.stats.transitsMax.Est == 3, "transits " .. tostring(w.o.stats.transitsMax.Est))
		fin(w)
		return "3 destinations, 3 transits simultanes, chacun a son etage"
	end)
	test("T3 modifier, annuler, annuler pendant la fermeture", function()
		local w = Monde()
		w.dans.Est_0[1] = true; w.dans.Est_0[2] = true; w.pas(10)
		w.o:choisir(1, 2, w.t); w.o:choisir(2, 3, w.t); w.pas(4)
		attendu(w.o:choisir(1, 4, w.t), "modification")
		attendu(w.o:annuler(2, w.t), "annulation")
		w.jusqua(12)
		attendu(w.arr[1] and w.arr[1].cle == "Est_4", "id1 pas au 4e")
		attendu(not w.embarques[2] and w.dans.Est_0[2], "id2 parti")
		local w2 = Monde()
		w2.dans.Ouest_2[7] = true; w2.pas(10); w2.o:choisir(7, 0, w2.t); w2.jusqua(w2.t + 2.6)
		attendu(w2.o.cabines.Ouest_2.etat == "fermeture", "pas en fermeture")
		attendu(w2.o:annuler(7, w2.t), "annulation en fermeture")
		w2.pas(1)
		attendu(w2.o.cabines.Ouest_2.etat ~= "fermeture", "fermeture poursuivie")
		w2.jusqua(w2.t + 10)
		attendu(not w2.embarques[7], "parti malgre l'annulation")
		fin(w); fin(w2)
		return "modification prise, annulations respectees, portes rouvertes"
	end)
	test("T4 capacite 9", function()
		local w = Monde()
		for i = 1, 10 do w.dans.Est_0[i] = true end
		w.pas(10)
		local n, code = 0, nil
		for i = 1, 10 do
			local ok, c = w.o:choisir(i, 1, w.t)
			if ok then n += 1 else code = c end
		end
		attendu(n == 9 and code == "complet", n .. " " .. tostring(code))
		w.jusqua(20)
		local a = 0
		for i = 1, 10 do if w.arr[i] then a += 1 end end
		attendu(a == 9, "arrives " .. a)
		fin(w)
		return "9 acceptes, le 10e recoit 'complet'"
	end)
	test("T5 acces au choix, au depart, a l'arrivee", function()
		local w = Monde()
		for i = 1, 3 do w.dans.Est_0[i] = true end
		w.pas(10)
		w.refus[1] = { [4] = true }
		local ok, c = w.o:choisir(1, 4, w.t)
		attendu(not ok and c == "refus", "choix " .. tostring(c))
		attendu(w.o:choisir(2, 4, w.t) and w.o:choisir(3, 2, w.t), "choix 2 et 3")
		w.refus[2] = { [4] = true }
		w.jusqua(w.t + 3.4)
		attendu(w.refusDepart[2] and w.dans.Est_0[2], "refus au depart")
		w.refus[3] = { [2] = true }
		w.jusqua(w.t + 6)
		attendu(w.retours[3] and w.retours[3].niveau == 0 and not w.arr[3], "refus a l'arrivee")
		local e = w.o.cabines.Est_0.etat
		attendu(e == "ouverture" or e == "ouverte", "portes de depart non rouvertes")
		fin(w)
		return "refuse au choix ; reste au depart (portes rouvertes) ; renvoye au depart a l'arrivee"
	end)
	test("T6 portes : 2 reouvertures, replacement, anti-blocage", function()
		-- l'avatar entre dans le passage a chaque fermeture et recule quand les portes se rouvrent
		local w = Monde({ surAction = function(w, a)
			if a.type == "portes" and a.cle == "Est_0" and a.ouvrir then w.seuil.Est_0[9] = nil end
			if a.type == "portes" and a.cle == "Est_0" and not a.ouvrir and w.bloquer then w.seuil.Est_0[9] = true end
		end })
		w.bloquer = true
		w.dans.Est_0[1] = true; w.pas(10); w.o:choisir(1, 2, w.t)
		w.jusqua(w.t + 12)
		attendu(w.o.stats.reouvertures == 2, "reouvertures " .. w.o.stats.reouvertures)
		attendu(#w.rep == 1 and w.rep[1].id == 9, "replacements " .. #w.rep)
		attendu(w.arr[1], "id1 jamais parti")
		-- 2e voyage dans les 10 s : l'avatar recommence, il est replace sans reouverture
		local r0 = w.o.stats.reouvertures
		w.dans.Est_0[5] = true; w.pas(3); w.o:choisir(5, 3, w.t)
		w.jusqua(w.t + 8)
		attendu(w.o.stats.reouvertures == r0, "reouverture malgre l'anti-blocage")
		attendu(#w.rep == 2 and w.arr[5], "pas replace ou pas parti")
		w.bloquer = false
		fin(w)
		return string.format("2 reouvertures puis replacement (depart %.1f s apres le choix) ; au 2e voyage : replacement immediat", w.embarques[1].t - 1.0)
	end)
	test("T6b avatar non joueur dans le passage", function()
		local w = Monde()
		w.dans.Est_1[1] = true; w.pas(10); w.o:choisir(1, 4, w.t); w.jusqua(w.t + 2.6)
		w.npc.Est_1 = true; w.pas(40)
		attendu(not w.embarques[1], "depart avec un avatar dans le passage")
		w.npc.Est_1 = false; w.jusqua(w.t + 8)
		attendu(w.embarques[1], "pas parti apres degagement")
		fin(w)
		return "aucune fermeture tant que le passage est occupe"
	end)
	test("T7 cabine d'arrivee complete", function()
		local w = Monde()
		for i = 11, 19 do w.dans.Est_3[i] = true end
		w.dans.Est_0[1] = true; w.pas(10); w.o:choisir(1, 3, w.t)
		w.jusqua(w.t + 15)
		local e = w.embarques[1].t + 1.5 + 1.8
		attendu(w.paliers[1] and math.abs(w.paliers[1].t - (e + 4)) < 0.25, "pas de palier a 4 s")
		local w2 = Monde()
		for i = 11, 17 do w2.dans.Est_3[i] = true end
		for i = 1, 4 do w2.dans.Est_0[i] = true end
		w2.pas(10)
		for i = 1, 4 do w2.o:choisir(i, 3, w2.t) end
		w2.jusqua(w2.t + 15)
		local dans, pal = 0, 0
		for i = 1, 4 do
			if w2.arr[i] then dans += 1 end
			if w2.paliers[i] then pal += 1 end
		end
		attendu(dans == 2 and pal == 2, dans .. " / " .. pal)
		for i = 11, 19 do w.dans.Est_3[i] = nil end
		for i = 11, 17 do w2.dans.Est_3[i] = nil end
		fin(w); fin(w2)
		return string.format("attente %.1f s puis palier ; partiel : 2 en cabine, 2 sur le palier", w.paliers[1].t - e)
	end)
	test("T7b cabine d'arrivee en annonce de depart", function()
		local w = Monde()
		w.dans.Est_0[1] = true; w.dans.Est_2[2] = true; w.pas(10)
		-- le second choix tombe pendant le trajet du premier : son annonce couvre l'arrivee
		w.o:choisir(1, 2, w.t); w.pas(45); w.o:choisir(2, 4, w.t)
		w.jusqua(w.t + 15)
		attendu(w.arr[1] and w.arr[1].cle == "Est_2" and w.arr[2], "arrivees")
		attendu(w.embarques[2].t > w.arr[1].t, "scenario : le depart precede l'arrivee")
		attendu(not w.paliers[1], "arrivee sur le palier")
		attendu(w.embarques[2].t >= w.arr[1].t + 4.8 - 0.05, "depart avant la sortie des arrivants")
		attendu(not w.embarques[1] or w.embarques[1].t < w.arr[1].t, "l'arrivant est reparti sans choix")
		fin(w)
		return string.format("arrivee en cabine pendant l'annonce ; depart retarde de %.1f s pour laisser sortir l'arrivant", w.embarques[2].t - w.arr[1].t)
	end)
	test("T8 echange croise 0->3 / 3->0", function()
		local w = Monde()
		w.dans.Ouest_0[1] = true; w.dans.Ouest_3[2] = true; w.pas(10)
		w.o:choisir(1, 3, w.t); w.o:choisir(2, 0, w.t)
		w.jusqua(w.t + 15)
		attendu(w.arr[1] and w.arr[1].cle == "Ouest_3" and w.arr[2] and w.arr[2].cle == "Ouest_0", "echange")
		fin(w)
		return "aucune attente mutuelle"
	end)
	test("T9 saturation (plafond reduit a 4)", function()
		local w = Monde({ cfg = { TRANSIT_MAX = 4 } })
		for i = 1, 3 do w.dans.Est_0[i] = true end
		for i = 4, 6 do w.dans.Est_4[i] = true end
		w.pas(10)
		for i, d in ipairs({ 1, 2, 3 }) do w.o:choisir(i, d, w.t) end
		for i, d in ipairs({ 0, 1, 2 }) do w.o:choisir(i + 3, d, w.t) end
		w.jusqua(w.t + 30)
		for i = 1, 6 do attendu(w.arr[i] or w.paliers[i], "id " .. i .. " jamais arrive") end
		attendu(#w.saturations >= 1 and w.o.stats.transitsMax.Est <= 4, "saturation")
		fin(w)
		local a, b = w.embarques[1].t, w.embarques[4].t
		return string.format("depart differe portes ouvertes ; second groupe parti %.1f s apres le premier", math.abs(a - b))
	end)
	test("T10 reserve extensible puis retour a 4", function()
		local w = Monde()
		for i = 1, 3 do w.dans.Est_0[i] = true end
		for i = 4, 6 do w.dans.Est_1[i] = true end
		w.pas(10)
		for i, d in ipairs({ 1, 2, 3 }) do w.o:choisir(i, d, w.t) end
		for i, d in ipairs({ 0, 2, 4 }) do w.o:choisir(i + 3, d, w.t) end
		w.jusqua(w.t + 20)
		attendu(#w.creer == 2, "crees " .. #w.creer)
		w.jusqua(w.t + 65)
		attendu(#w.retirer == 2 and w.o:bilan().transitsTotal == 8, "retires " .. #w.retirer)
		fin(w)
		return "6 trajets simultanes : 2 transits crees (5, 6), retires 60 s apres le pic"
	end)
	test("T11 mort ou deconnexion pendant le vol", function()
		local w = Monde()
		w.dans.Est_0[1] = true; w.dans.Est_0[2] = true; w.pas(10)
		w.o:choisir(1, 4, w.t); w.o:choisir(2, 4, w.t)
		w.jusqua(w.t + 3.5)
		attendu(w.embarques[1], "pas parti")
		w.o:retirerJoueur(1, w.t); w.o:retirerJoueur(2, w.t)
		local b = w.o:bilan()
		attendu(b.trajets == 0 and b.transitsOccupes == 0, "transit non libere")
		w.jusqua(w.t + 10)
		attendu(not w.arr[1] and not w.arr[2], "arrivee fantome")
		fin(w)
		return "trajet clos et transit libere aussitot"
	end)
	test("T12 chien de garde", function()
		local w = Monde({ sansConfirmer = true })
		w.dans.Est_0[1] = true; w.pas(10); w.o:choisir(1, 2, w.t)
		w.jusqua(w.t + 25)
		attendu(w.secours[1], "pas de secours")
		local dt = w.secours[1] - w.embarques[1].t
		w.dans.Est_2[1] = nil
		fin(w)
		local c = w.o.cabines.Est_2
		attendu(c.arrivants == 0, "places attendues non rendues")
		return string.format("secours %.1f s apres le depart (echeance 2,7 + 4 + 6) ; transit et places rendus", dt)
	end)
	test("T13 inactivite", function()
		local w = Monde()
		w.dans.Ouest_1[1] = true; w.pas(1)
		local t0 = w.t
		w.jusqua(t0 + 61)
		attendu(w.msgs[1] and math.abs(w.msgs[1] - t0 - 45) < 0.15, "avertissement " .. tostring(w.msgs[1] and w.msgs[1] - t0))
		attendu(w.sorties[1] and math.abs(w.sorties[1] - t0 - 60) < 0.15, "sortie")
		fin(w)
		return string.format("avertissement a %.1f s, placement sur le palier a %.1f s", w.msgs[1] - t0, w.sorties[1] - t0)
	end)
	test("T14 demandes forcees", function()
		local w = Monde()
		w.dans.Est_0[1] = true; w.pas(5)
		attendu(w.o:choisir(1, 1, w.t), "premier choix")
		local ok, c = w.o:choisir(1, 2, w.t)
		attendu(not ok and c == "trop_rapide", tostring(c))
		for _, v in ipairs({ 0 / 0, 1.5, -1, 5, "2", math.huge, 0 }) do
			w.t += 0.4
			local ok2 = w.o:choisir(1, v, w.t)
			attendu(not ok2, "accepte " .. tostring(v))
		end
		local w2 = Monde()
		w2.dans.Est_0[1] = true; w2.pas(5)
		local n, code = 0, nil
		for k = 1, 11 do
			w2.t += 0.31
			local ok3, c3 = w2.o:choisir(1, (k % 2) + 1, w2.t)
			if ok3 then n += 1 else code = c3 end
		end
		attendu(n == 10 and code == "limite", n .. " " .. tostring(code))
		local w3 = Monde()
		local ok4, c4 = w3.o:choisir(42, 2, 1)
		attendu(not ok4 and c4 == "hors_cabine", "hors cabine")
		return "0,3 s ; NaN, 1,5, -1, 5, '2', inf, meme etage refuses ; 10 changements ; hors cabine refuse"
	end)
	test("T15 appel et fermeture d'une cabine vide", function()
		local w = Monde()
		w.o:appel("Ouest", 3, w.t); w.pas(1)
		attendu(w.o.cabines.Ouest_3.etat == "ouverture", "pas d'ouverture")
		w.jusqua(w.t + 8.5)
		attendu(w.o.cabines.Ouest_3.etat == "ouverte", "fermee trop tot")
		w.jusqua(w.t + 1.5)
		attendu(w.o.cabines.Ouest_3.etat == "repos", "pas refermee")
		return "ouverte 0,8 s + 8 s, puis refermee"
	end)
	test("T16 joueur enferme : ouverture automatique", function()
		local w = Monde()
		w.dans.Est_4[3] = true; w.pas(1)
		attendu(w.o.cabines.Est_4.etat == "ouverture", "cabine fermee sur un joueur")
		return "une cabine au repos s'ouvre des qu'un joueur s'y trouve"
	end)
	-- J3
	test("T17 previsions = transits reellement pris (K-54)", function()
		local reel = {}
		local w = Monde({ surAction = function(w, a)
			if a.type == "embarquer" then reel[a.cle .. ">" .. a.dest] = a.transit end
		end })
		w.dans.Est_0[1] = true; w.dans.Est_0[2] = true; w.dans.Est_2[3] = true; w.dans.Est_3[4] = true
		w.pas(10)
		w.o:choisir(1, 3, w.t); w.o:choisir(2, 1, w.t); w.pas(3)
		w.o:choisir(3, 4, w.t); w.pas(3); w.o:choisir(4, 0, w.t); w.pas(1)
		local prev = w.o:previsions()
		local attendus = { { "Est_0", 3 }, { "Est_0", 1 }, { "Est_2", 4 }, { "Est_3", 0 } }
		w.jusqua(w.t + 8)
		local d = {}
		for _, e in ipairs(attendus) do
			local p = prev[e[1]] and prev[e[1]][e[2]]
			local r = reel[e[1] .. ">" .. e[2]]
			attendu(p ~= nil and p == r, ("%s>%d prevu %s, pris %s"):format(e[1], e[2], tostring(p), tostring(r)))
			table.insert(d, ("%s>%d:%d"):format(e[1], e[2], r))
		end
		fin(w)
		return "4 departs, prevision exacte : " .. table.concat(d, " ")
	end)
	test("T18 avatar non joueur immobile : replace apres 2 reouvertures (K-55)", function()
		local nPNJ = 0
		local w = Monde({ surAction = function(w, a)
			if a.type == "repousserPNJ" then nPNJ += 1; w.npc[a.cle] = false end
		end })
		w.dans.Est_1[1] = true; w.pas(10); w.o:choisir(1, 4, w.t)
		local t0 = w.t
		w.npc.Est_1 = true
		w.jusqua(w.t + 15)
		attendu(nPNJ == 1, "repousserPNJ x" .. nPNJ)
		attendu(w.embarques[1], "pas parti apres le replacement")
		fin(w)
		return ("%d reouvertures, avatar replace une fois, depart %.1f s apres le choix"):format(w.o.stats.reouvertures, w.embarques[1].t - t0)
	end)
	test("T19 trajet interrompu : annonce d'arrivee retiree (fleche, carillon)", function()
		local annul = {}
		local w = Monde({ surAction = function(w, a)
			if a.type == "annulerArrivee" then table.insert(annul, a) end
		end })
		w.dans.Est_0[1] = true; w.dans.Est_0[2] = true; w.pas(10)
		w.o:choisir(1, 3, w.t); w.o:choisir(2, 2, w.t)
		w.jusqua(w.t + 3.6)
		attendu(w.embarques[1] and w.embarques[2], "pas partis")
		w.o:retirerJoueur(1, w.t) -- mort pendant le vol
		w.pas(1)
		attendu(#annul == 1 and annul[1].niveau == 3 and annul[1].asc == "Est", "annonce non retiree (" .. #annul .. ")")
		w.jusqua(w.t + 8)
		attendu(#annul == 1 and w.arr[2], "l'autre trajet doit arriver sans annulation")
		fin(w)
		return "annonce du palier 3 retiree a la mort ; le trajet vers 2 arrive normalement"
	end)
	return table.concat(R, "\n")
end

-- ===== departs successifs qui se chevauchent (J3) : le plafond TRANSIT_MAX suffit-il ? =====
-- mode "etage" : la cabine Est_0 est remplie sans arret (9 places, 4 destinations a chaque voyage) ;
-- mode "colonne" : les 5 cabines Est le sont en meme temps (pire cas d'un ascenseur). Duree en secondes simulees.
function M.chevauchement(mode, duree)
	duree = duree or 180
	local cles = mode == "colonne" and { "Est_0", "Est_1", "Est_2", "Est_3", "Est_4" } or { "Est_0" }
	local id, sorties, prochain = 0, {}, {}
	local arrives, embarques = 0, 0
	local w = M.Monde({ avant = function(w)
		local t = w.t
		for i = #sorties, 1, -1 do
			local s = sorties[i]
			if t >= s.t then w.dans[s.cle][s.id] = nil; table.remove(sorties, i) end
		end
		if t > duree then return end
		for _, cle in ipairs(cles) do
			local c = w.o.cabines[cle]
			local n = 0
			for _ in pairs(w.dans[cle]) do n += 1 end
			if c.etat == "repos" then w.o:appel(c.asc, c.niveau, t) end
			if (c.etat == "ouverte" or c.etat == "ouverture") and n < 9 and t >= (prochain[cle] or 0) then
				id += 1
				w.dans[cle][id] = true
				prochain[cle] = t + 0.3
				local dest = (c.niveau + 1 + (id % 4)) % 5 -- les 4 autres etages a tour de role
				w.choixDiffere = w.choixDiffere or {}
				table.insert(w.choixDiffere, { t = t + 0.2, id = id, dest = dest })
			end
		end
		if w.choixDiffere then
			for i = #w.choixDiffere, 1, -1 do
				local d = w.choixDiffere[i]
				if t >= d.t then w.o:choisir(d.id, d.dest, t); table.remove(w.choixDiffere, i) end
			end
		end
	end, surAction = function(w, a)
		if a.type == "arriver" then
			arrives += #a.ids
			for _, j in ipairs(a.ids) do table.insert(sorties, { t = w.t + 1.5, cle = a.cle, id = j }) end
		elseif a.type == "embarquer" then
			embarques += #a.ids
		end
	end })
	local k = 0
	while w.t < duree + 30 do
		w.pas(1)
		k += 1
		if k % 600 == 0 then task.wait() end
	end
	local p, d = w.propre()
	return {
		mode = mode, duree = duree, joueurs = id, embarques = embarques, arrives = arrives,
		transitsMax = w.o.stats.transitsMax.Est or 0, plafond = w.o.cfg.TRANSIT_MAX, crees = w.o.stats.crees,
		saturations = #w.saturations, departs = w.o.stats.departs, secours = w.o.stats.secours, paliers = w.o.stats.paliers,
		propre = p, detail = d,
	}
end

-- ===== forte affluence (simulation, VRAI Ordonnanceur ; joueurs simules) =====
-- scenario : { montee = N au depart du RDC, descente = M depuis les etages vers le RDC }
function M.affluence(scenario, tirages, graine)
	local rnd = Random.new(graine or 1)
	local DIST = { { 1, 0.40 }, { 2, 0.25 }, { 3, 0.20 }, { 4, 0.15 } }
	local function tirerEtage()
		local x, s = rnd:NextNumber(), 0
		for _, d in ipairs(DIST) do
			s += d[2]
			if x <= s then return d[1] end
		end
		return 4
	end
	local res = { derniers = {}, moyennes = {}, transitsMax = 0, paliers = {}, saturations = 0, secours = 0, nonArrives = 0, propres = 0, refuses = 0, paliersRdc = 0, descenteMax = 0 }
	for k = 1, tirages do
		local joueurs = {} -- [id] = { asc, depart, dest, refuse, etat, tEntree, tChoix, tSortie }
		local files = {} -- [cle] = { ids en attente }
		local id = 0
		local function ajouter(depart, dest, refuse)
			id += 1
			local asc = (id % 2 == 0) and "Est" or "Ouest"
			joueurs[id] = { asc = asc, depart = depart, dest = dest, refuse = refuse, etat = "file" }
			local cle = asc .. "_" .. depart
			files[cle] = files[cle] or {}
			table.insert(files[cle], id)
		end
		for _ = 1, scenario.montee do
			local d = tirerEtage()
			ajouter(0, d, rnd:NextNumber() < 0.10)
		end
		for i = 1, (scenario.descente or 0) do ajouter(((i - 1) % 4) + 1, 0, false) end
		local prochaineEntree = {}
		local w
		w = M.Monde({ avant = function(w)
			local t = w.t
			for cle, file in pairs(files) do
				local c = w.o.cabines[cle]
				if #file > 0 then
					if c.etat == "repos" then w.o:appel(c.asc, c.niveau, t) end
					local n = 0
					for _ in pairs(w.dans[cle]) do n += 1 end
					if (c.etat == "ouverte" or (c.etat == "ouverture" and t - c.t > 0.5)) and n < 9 and t >= (prochaineEntree[cle] or 0) then
						local j = table.remove(file, 1)
						w.dans[cle][j] = true
						joueurs[j].etat = "cabine"
						joueurs[j].tChoix = t + rnd:NextNumber(1, 3)
						prochaineEntree[cle] = t + 0.5
					end
				end
			end
			for j, p in pairs(joueurs) do
				if p.etat == "cabine" and p.tChoix and t >= p.tChoix then
					p.tChoix = nil
					if p.refuse then w.refus[j] = { [p.dest] = true } end
					local ok = w.o:choisir(j, p.dest, t)
					if not ok then p.etat = "refuse"; p.tSortie = t + 1 end
				elseif p.etat == "refuse" and t >= p.tSortie then
					w.dans[p.asc .. "_" .. p.depart][j] = nil
					p.etat = "escalier"
					res.refuses += 1
				elseif p.etat == "arrive" and t >= p.tSortie then
					w.dans[p.asc .. "_" .. p.dest][j] = nil
					p.etat = "fini"
				end
			end
		end, surAction = function(w, a)
			if a.type == "arriver" then
				for _, j in ipairs(a.ids) do
					joueurs[j].etat = "arrive"; joueurs[j].tArrivee = w.t; joueurs[j].tSortie = w.t + rnd:NextNumber(1.5, 3)
				end
			elseif a.type == "palier" then
				for _, j in ipairs(a.ids) do joueurs[j].etat = "fini"; joueurs[j].tArrivee = w.t; joueurs[j].palier = true end
			end
		end })
		w.jusqua(120)
		local dernier, somme, n, pal = 0, 0, 0, 0
		for j, p in pairs(joueurs) do
			if not p.refuse and p.depart == 0 then
				if p.tArrivee then
					dernier = math.max(dernier, p.tArrivee); somme += p.tArrivee; n += 1
				else
					res.nonArrives += 1
				end
			end
			if p.palier then
				pal += 1
				if p.dest == 0 then res.paliersRdc += 1 end
			end
			if p.depart > 0 and p.tArrivee then res.descenteMax = math.max(res.descenteMax, p.tArrivee) end
		end
		table.insert(res.derniers, dernier)
		table.insert(res.moyennes, n > 0 and somme / n or 0)
		table.insert(res.paliers, pal)
		res.transitsMax = math.max(res.transitsMax, w.o.stats.transitsMax.Est or 0, w.o.stats.transitsMax.Ouest or 0)
		res.saturations += #w.saturations
		res.secours += w.o.stats.secours
		if w.propre() then res.propres += 1 end
		if k % 10 == 0 then task.wait() end
	end
	local function centile(l, q)
		table.sort(l)
		return l[math.clamp(math.ceil(#l * q), 1, #l)]
	end
	local sm = 0
	for _, v in ipairs(res.moyennes) do sm += v end
	local pmax, psum = 0, 0
	for _, v in ipairs(res.paliers) do pmax = math.max(pmax, v); psum += v end
	return {
		mediane = centile(res.derniers, 0.5), c95 = centile(res.derniers, 0.95), pire = centile(res.derniers, 1),
		moyenne = sm / #res.moyennes, transitsMax = res.transitsMax, paliersMoy = psum / tirages, paliersMax = pmax,
		saturations = res.saturations, secours = res.secours, nonArrives = res.nonArrives, propres = res.propres, tirages = tirages,
		paliersRdcMoy = res.paliersRdc / tirages, descenteMax = res.descenteMax, refusesMoy = res.refuses / tirages,
	}
end

return M
