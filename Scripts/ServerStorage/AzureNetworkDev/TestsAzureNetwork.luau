-- TestsAzureNetwork (Studio uniquement, jamais charge par le jeu) : tests unitaires de AzureNetworkLogique.
-- Usage (barre de commande / outil) : require(ce module)(L) -> { ok = n, echecs = {...}, lignes = {...} }
return function(L)
	local res = { ok = 0, echecs = {}, lignes = {} }
	local groupe = "?"
	local function verif(cond, msg)
		if cond then res.ok += 1 else table.insert(res.echecs, groupe .. " : " .. msg) end
	end
	local function carte(lignes, pertes, budget) local c = L.DepuisTexte(lignes, pertes, budget); return c, L.Preparer(c) end
	local function id(g, a, b) return L.Lien(g, a, b) end
	local function idx(g, nom) return L.DepuisNom(g.n, nom) end

	-- ===== 1. Liens possibles =====
	groupe = "liens"
	do
		local c, g = carte({ "G3 .  P2", ".  .  .", "P1 .  ." })
		verif(#g.liens == 2, "2 liens attendus, obtenu " .. #g.liens)
		local l = g.liens[id(g, "A1", "C1")]
		verif(l and l.L == 2 and l.h and l.fixe == idx(g, "A1"), "G-P horizontal, longueur 2, source imposee G")
		local v = g.liens[id(g, "A1", "A3")]
		verif(v and not v.h and v.fixe == idx(g, "A1"), "G-P vertical, source G")
	end
	do
		local c, g = carte({ "G3 .  G2", ".  .  .", "P1 .  P1" })
		verif(id(g, "A1", "C1") == nil, "pas de lien G-G")
		verif(id(g, "A3", "C3") == nil, "pas de lien P-P")
	end
	do
		local c, g = carte({ "G3 #  P2", ".  .  .", ".  .  ." })
		verif(#g.liens == 0, "la faille bloque le lien")
	end
	do
		local c, g = carte({ "G3 P1 P2", ".  .  .", ".  .  ." })
		verif(id(g, "A1", "B1") ~= nil and id(g, "A1", "C1") == nil, "un lien s'arrete au premier noeud")
	end
	do
		local c, g = carte({ ".  G2 .", "R2 X  P1", ".  P1 ." })
		local v, h = id(g, "B1", "B3"), id(g, "A2", "C2")
		verif(v and h, "les deux liens traversent l'echangeur")
		verif(v and #g.conflits[v] == 0, "croisement permis sur l'echangeur")
		verif(h and g.liens[h].fixe == idx(g, "A2"), "R-P : source imposee au relais")
	end
	do
		local c, g = carte({ ".  G2 .", "R2 .  P1", ".  P1 ." })
		local v, h = id(g, "B1", "B3"), id(g, "A2", "C2")
		verif(v and h and g.conflits[v][1] == h and g.conflits[h][1] == v, "croisement interdit sur une case vide")
	end
	do
		local c, g = carte({ "R2 R2 .", ".  .  .", ".  .  ." })
		verif(g.liens[1] and g.liens[1].fixe == nil, "R-R : sens libre")
	end
	do
		local lignes = { "G2 .  .  .  P1", ".  .  .  .  .", "G2 .  .  P1 .", ".  .  .  .  .", ".  .  .  .  ." }
		local c, g = carte(lignes, true)
		verif(g.liens[id(g, "A1", "E1")].perte == 1, "perte : conduit de 4 cases")
		verif(g.liens[id(g, "A3", "D3")].perte == 0, "pas de perte a 3 cases")
		local c2, g2 = carte(lignes, false)
		verif(g2.liens[id(g2, "A1", "E1")].perte == 0, "pas de perte hors Expert et Hyper")
	end

	-- ===== 2. Pose, ports, budget, sens =====
	groupe = "pose"
	do
		local c, g = carte({ ".  G2 .", "R2 .  P1", ".  P1 ." }, false, 20)
		local r = {}
		local v, h = id(g, "B1", "B3"), id(g, "A2", "C2")
		verif(L.Poser(g, r, v, 1) == true, "pose simple acceptee")
		verif(L.Cout(g, r) == 2, "cout = longueur x jauge (2)")
		local ok, code = L.Poser(g, r, h, 1, idx(g, "A2"))
		verif(not ok and code == "croisement", "croisement refuse (" .. tostring(code) .. ")")
		ok, code = L.Poser(g, r, v, 1)
		verif(not ok and code == "existe", "pas deux conduits sur le meme lien")
		verif(L.Jauge(g, r, v, 2) == true and L.Cout(g, r) == 4, "passage en double : cout 4")
	end
	do
		local c, g = carte({ "G2 .  .", ".  .  .", ".  .  P1" }, false, 5)
		local c2, g2 = carte({ "G3 .  P2", ".  .  .", "P1 .  ." }, false, 5)
		local r = {}
		verif(L.Poser(g2, r, id(g2, "A1", "C1"), 2) == true, "pose dans le budget (4/5)")
		local ok, code = L.Poser(g2, r, id(g2, "A1", "A3"), 1)
		verif(not ok and code == "budget", "budget : plafond strict (" .. tostring(code) .. ")")
	end
	do
		local c, g = carte({ ".  P1 .", "P1 R2 P1", ".  G3 ." })
		local r = {}
		verif(L.Poser(g, r, id(g, "B3", "B2"), 2) == true, "G -> relais")
		verif(L.Poser(g, r, id(g, "B2", "B1"), 1) == true, "relais -> phare (2e port)")
		local ok, code = L.Poser(g, r, id(g, "B2", "A2"), 1)
		verif(not ok and code == "ports", "3e conduit refuse : relais a 2 ports (" .. tostring(code) .. ")")
	end
	do
		local c, g = carte({ "G3 .  P2", ".  .  .", ".  .  ." })
		local r = {}
		local l = id(g, "A1", "C1")
		L.Poser(g, r, l, 1, idx(g, "C1"))
		verif(r[l].de == idx(g, "A1"), "sens impose : toujours depuis le generateur")
		local ok, code = L.Inverser(g, r, l)
		verif(not ok and code == "fixe", "inversion refusee si le sens est impose")
		local c2, g2 = carte({ "R2 R2 .", ".  .  .", ".  .  ." })
		local r2 = {}
		L.Poser(g2, r2, 1, 1, idx(g2, "B1"))
		verif(r2[1].de == idx(g2, "B1"), "R-R : sens du trace")
		verif(L.Inverser(g2, r2, 1) == true and r2[1].de == idx(g2, "A1"), "R-R : inversion")
		local ok2, code2 = L.Verifier(g2, r2, 1, 1, 99)
		verif(not ok2 and code2 == "sens", "source hors du lien refusee")
		verif(not L.Verifier(g2, r2, 1, 3, idx(g2, "A1")), "jauge 3 refusee")
	end

	-- ===== 3. Circulation et etats =====
	groupe = "circulation"
	do
		local c, g = carte({ "G3 .  P2", ".  .  .", ".  .  ." })
		local r = {}; L.Poser(g, r, 1, 2)
		local E = L.Evaluer(g, r)
		verif(E.valide and E.noeuds[idx(g, "C1")].etat == "ok", "phare alimente exactement : valide")
		verif(E.noeuds[idx(g, "A1")].reserve == 1, "le generateur garde 1 en reserve")
		r[1].j = 1
		E = L.Evaluer(g, r)
		verif(not E.valide and E.noeuds[idx(g, "C1")].etat == "manque" and E.noeuds[idx(g, "C1")].entree == 1, "phare sous-alimente 1/2")
		local c2, g2 = carte({ "G3 .  P1", ".  .  .", ".  .  ." })
		local r2 = {}; L.Poser(g2, r2, 1, 2)
		E = L.Evaluer(g2, r2)
		verif(not E.valide and E.noeuds[idx(g2, "C1")].etat == "trop" and E.problemes[1].code == "phare_trop", "surcharge 2/1")
	end
	do -- surregime + priorite N, E, S, O
		local c, g = carte({ ".  P2 .", "P2 G2 .", ".  .  ." })
		local r = {}
		L.Poser(g, r, id(g, "B2", "B1"), 2); L.Poser(g, r, id(g, "B2", "A2"), 2)
		local E = L.Evaluer(g, r)
		verif(E.noeuds[idx(g, "B2")].etat == "trop", "surregime : 4 demandes pour 2 produits")
		verif(E.noeuds[idx(g, "B1")].entree == 2 and E.noeuds[idx(g, "A2")].entree == 0, "priorite au Nord avant l'Ouest")
		verif(E.liens[id(g, "B2", "A2")].etat == "vide", "conduit Ouest vide")
		verif(E.noeuds[idx(g, "B2")].sortie == 2, "le generateur n'emet pas plus que sa production")
	end
	do -- bifurcation equilibree
		local c, g = carte({ "G2 R3 P1", ".  P1 .", ".  .  ." })
		local r = {}
		L.Poser(g, r, id(g, "A1", "B1"), 2); L.Poser(g, r, id(g, "B1", "C1"), 1); L.Poser(g, r, id(g, "B1", "B2"), 1)
		local E = L.Evaluer(g, r)
		verif(E.valide, "bifurcation au relais : 2 = 1 + 1, valide")
		verif(E.noeuds[idx(g, "B1")].etat == "ok" and E.noeuds[idx(g, "B1")].fuite == 0, "relais equilibre")
		-- fuite : on retire une sortie
		L.Retirer(g, r, id(g, "B1", "B2"))
		E = L.Evaluer(g, r)
		verif(E.noeuds[idx(g, "B1")].etat == "trop" and E.noeuds[idx(g, "B1")].fuite == 1 and not E.valide, "fuite +1 au relais : invalide")
		verif(E.bilan.fuites == 1, "fuite comptee au bilan")
		-- deficit : entree simple, deux sorties
		L.Jauge(g, r, id(g, "A1", "B1"), 1); L.Poser(g, r, id(g, "B1", "B2"), 1)
		E = L.Evaluer(g, r)
		local R = E.noeuds[idx(g, "B1")]
		verif(R.etat == "manque" and R.entree == 1 and R.sortie == 1, "deficit : le relais ne redistribue que ce qu'il recoit (1)")
		verif(E.liens[id(g, "B1", "C1")].recu == 1 and E.liens[id(g, "B1", "B2")].recu == 0, "priorite a l'Est avant le Sud")
		verif(E.liens[id(g, "B1", "B2")].etat == "vide" and E.noeuds[idx(g, "B2")].etat == "manque", "aval du deficit sous-alimente")
	end
	do -- jonction
		local c, g = carte({ "G1 P2 G1", ".  .  .", ".  .  ." })
		local r = {}
		L.Poser(g, r, id(g, "A1", "B1"), 1); L.Poser(g, r, id(g, "C1", "B1"), 1)
		verif(L.Evaluer(g, r).valide, "jonction : 1 + 1 alimente un phare de 2")
	end
	do -- pertes
		local c, g = carte({ "G2 .  .  .  P1", ".  .  .  .  .", ".  .  .  .  .", ".  .  .  .  .", ".  .  .  .  ." }, true)
		local r = {}; L.Poser(g, r, 1, 2)
		local E = L.Evaluer(g, r)
		verif(E.valide and E.liens[1].arrivee == 1 and E.liens[1].perdu == 1, "double long : 2 partent, 1 arrive, 1 perdu")
		verif(E.bilan.pertes == 1 and E.bilan.emis == 2 and E.bilan.livre == 1, "bilan : emis 2 = livre 1 + perte 1")
		r[1].j = 1
		E = L.Evaluer(g, r)
		verif(E.liens[1].arrivee == 0 and E.noeuds[idx(g, "E1")].etat == "manque", "simple long : rien n'arrive")
	end
	do -- boucle : des relais "equilibres" ne doivent rien creer
		local c, g = carte({ "R2 R2 .", "R2 R2 .", ".  .  ." })
		local r = {}
		L.Poser(g, r, id(g, "A1", "B1"), 2, idx(g, "A1")); L.Poser(g, r, id(g, "B1", "B2"), 2, idx(g, "B1"))
		L.Poser(g, r, id(g, "B2", "A2"), 2, idx(g, "B2")); L.Poser(g, r, id(g, "A2", "A1"), 2, idx(g, "A2"))
		local E = L.Evaluer(g, r)
		verif(E.boucle and not E.valide, "boucle detectee : invalide")
		local tot = 0
		for _, i in ipairs(g.noeuds) do tot += E.noeuds[i].entree end
		verif(tot == 0 and E.bilan.emis == 0, "aucune energie creee dans la boucle")
		verif(E.liens[id(g, "A1", "B1")].boucle == true, "conduits de la boucle reperes")
	end
	do -- noeud instable
		local c, g = carte({ "G2 U2 P2", ".  G1 .", ".  P1 ." })
		local r = {}
		L.Poser(g, r, id(g, "A1", "B1"), 2); L.Poser(g, r, id(g, "B2", "B1"), 1); L.Poser(g, r, id(g, "B1", "C1"), 2)
		local E = L.Evaluer(g, r)
		verif(E.noeuds[idx(g, "B1")].surchauffe and not E.valide, "surchauffe : 3 traversent un noeud limite a 2")
	end
	do -- echangeur : reseau valide avec croisement
		local c, g = carte({ ".  G2 .", "G1 X  P1", ".  P2 ." })
		local r = {}
		verif(L.Poser(g, r, id(g, "B1", "B3"), 2) and L.Poser(g, r, id(g, "A2", "C2"), 1), "deux conduits croises sur l'echangeur")
		verif(L.Evaluer(g, r).valide, "reseau croise valide")
	end
	do -- controles de securite d'Evaluer (reseau force sans passer par Poser)
		local c, g = carte({ ".  G2 .", "G1 .  P1", ".  P2 ." })
		local r = { [id(g, "B1", "B3")] = { j = 2, de = idx(g, "B1") }, [id(g, "A2", "C2")] = { j = 1, de = idx(g, "A2") } }
		local E = L.Evaluer(g, r)
		local vu = false
		for _, p in ipairs(E.problemes) do if p.code == "croisement" then vu = true end end
		verif(vu and not E.valide, "croisement force detecte par Evaluer")
		c.budget = 3
		E = L.Evaluer(g, r)
		verif(not E.valide and E.problemes[#E.problemes].code == "budget", "budget depasse detecte par Evaluer")
	end

	-- ===== 4. Mode Hyper : modifications =====
	groupe = "modifications"
	do
		local c, g = carte({ "R3 R3 P1", "G2 .  .", ".  .  ." })
		local a, b, p = id(g, "A1", "B1"), id(g, "A2", "A1"), id(g, "B1", "C1")
		local r0 = {}
		L.Poser(g, r0, b, 1); L.Poser(g, r0, a, 1, idx(g, "A1"))
		local r = L.Copier(r0)
		verif(L.Difference(g, r0, r) == 0, "aucun changement : 0")
		L.Poser(g, r, p, 1)
		verif(L.Difference(g, r0, r) == 1, "ajout : 1")
		L.Retirer(g, r, p)
		verif(L.Difference(g, r0, r) == 0, "annuler rend la modification")
		L.Jauge(g, r, a, 2)
		verif(L.Difference(g, r0, r) == 1, "changement de jauge : 1")
		L.Inverser(g, r, a)
		local n, det = L.Difference(g, r0, r)
		verif(n == 2 and det[1].type == "jauge" and det[2].type == "inversion", "jauge + inversion du meme conduit : 2")
		local r2 = L.Copier(r0); L.Retirer(g, r2, b)
		verif(L.Difference(g, r0, r2) == 1, "suppression : 1")
		L.Poser(g, r2, b, 1)
		verif(L.Difference(g, r0, r2) == 0, "retirer puis reposer a l'identique : 0")
		local r3 = L.Copier(r0); L.Retirer(g, r3, b); L.Poser(g, r3, b, 2)
		verif(L.Difference(g, r0, r3) == 1, "retirer puis reposer en double = changement de jauge : 1")
	end

	-- ===== 5. Outils =====
	groupe = "outils"
	do
		local c, g = carte({ ".  G2 .", "G1 X  P1", ".  P2 ." })
		local r = {}; L.Poser(g, r, id(g, "B1", "B3"), 2); L.Poser(g, r, id(g, "A2", "C2"), 1)
		local r2 = L.Decoder(g, L.Encoder(g, r))
		verif(L.Difference(g, r, r2) == 0, "encodage / decodage fidele")
		verif(#L.Decoder(g, { { 999, 1, 1 }, "x" }) == 0 and next(L.Decoder(g, "x")) == nil, "decodage : entrees invalides ignorees")
		verif(L.Signature(c) == L.Signature(L.DepuisTexte({ ".  G2 .", "G1 X  P1", ".  P2 ." })), "signature stable")
		verif(L.Texte(L.DepuisTexte({ ".  G2 .", "G1 X  P1", ".  P2 ." })) == L.Texte(c), "texte stable")
		verif(L.Nom(7, L.DepuisNom(7, "G7")) == "G7" and L.DepuisNom(5, "F1") == nil, "coordonnees A1..G7")
	end

	-- ===== 6. Proprietes sur 400 reseaux aleatoires =====
	-- (a) rien ne se cree : emis = livre + pertes + fuites, sorties <= entrees, generateurs <= production
	-- (b) valide  <=>  contraintes locales nominales (chaque conduit plein) + aucune boucle. Le solveur repose sur (b).
	groupe = "proprietes"
	local rnd = Random.new(20261209)
	local kinds = { "G", "P", "P", "R", "U", "X", "F" }
	local viol, eqv, nbValides, nbTests = 0, 0, 0, 0
	for essai = 1, 400 do
		local n = rnd:NextInteger(3, 6)
		local c = { n = n, cases = {}, pertes = rnd:NextNumber() < 0.5 }
		for i = 1, n * n do
			if rnd:NextNumber() < 0.55 then
				local t = kinds[rnd:NextInteger(1, #kinds)]
				if t == "G" then c.cases[i] = { t = "G", p = rnd:NextInteger(1, 5) }
				elseif t == "P" then c.cases[i] = { t = "P", d = rnd:NextInteger(1, 3) }
				elseif t == "R" then c.cases[i] = { t = "R", k = rnd:NextInteger(2, 4) }
				elseif t == "U" then c.cases[i] = { t = "U", k = 4, max = rnd:NextInteger(1, 3) }
				else c.cases[i] = { t = t } end
			end
		end
		local g = L.Preparer(c)
		local r = {}
		for _, l in ipairs(g.liens) do
			if rnd:NextNumber() < 0.6 then
				local de = l.fixe or ((rnd:NextNumber() < 0.5) and l.a or l.b)
				L.Poser(g, r, l.id, rnd:NextInteger(1, 2), de)
			end
		end
		local E = L.Evaluer(g, r)
		nbTests += 1
		local b = E.bilan
		if b.emis ~= b.livre + b.pertes + b.fuites or b.emis > b.production then viol += 1 end
		for _, i in ipairs(g.noeuds) do
			local e, N = c.cases[i], E.noeuds[i]
			if e.t == "G" and N.sortie > e.p then viol += 1 end
			if (e.t == "R" or e.t == "U") and N.sortie > N.entree then viol += 1 end
		end
		for id2, x in E.liens do if x.recu > x.j or x.arrivee > x.recu or x.recu < 0 then viol += 1 end end
		-- (b) controle nominal independant
		local nomIn, nomOut = {}, {}
		for _, i in ipairs(g.noeuds) do nomIn[i], nomOut[i] = 0, 0 end
		for _, l in ipairs(g.liens) do
			local s = r[l.id]
			if s then
				nomOut[s.de] += s.j
				nomIn[L.Vers(l, s.de)] += s.j - l.perte
			end
		end
		local nominal = not E.boucle
		for _, i in ipairs(g.noeuds) do
			local e = c.cases[i]
			if e.t == "P" and nomIn[i] ~= e.d then nominal = false end
			if e.t == "G" and nomOut[i] > e.p then nominal = false end
			if (e.t == "R" or e.t == "U") and nomIn[i] ~= nomOut[i] then nominal = false end
			if e.t == "U" and nomIn[i] > e.max then nominal = false end
		end
		if nominal ~= E.valide then eqv += 1 end
		if E.valide then
			nbValides += 1
			for _, x in E.liens do if x.recu ~= x.j then viol += 1 end end
		end
	end
	verif(viol == 0, "conservation respectee sur " .. nbTests .. " reseaux (" .. viol .. " violations)")
	verif(eqv == 0, "valide <=> contraintes nominales + sans boucle (" .. eqv .. " ecarts)")
	table.insert(res.lignes, "reseaux aleatoires : " .. nbTests .. ", dont valides : " .. nbValides)
	-- des reseaux valides aleatoires sont rares : on en construit en posant un reseau solution connu puis en verifiant (b)
	do
		local c, g = carte({ "G2 R3 P1", ".  P1 .", ".  .  ." })
		local r = {}
		L.Poser(g, r, id(g, "A1", "B1"), 2); L.Poser(g, r, id(g, "B1", "C1"), 1); L.Poser(g, r, id(g, "B1", "B2"), 1)
		verif(L.Evaluer(g, r).valide, "temoin valide")
	end

	-- ===== 7. Determinisme et performance =====
	groupe = "performance"
	do
		local c, g = carte({ "G3 .  R3 .  P2 .  .", ".  .  .  .  .  .  .", "P1 .  X  .  G2 .  P1", ".  .  .  .  .  .  .", "R4 .  P2 .  U3 .  .", ".  .  .  .  .  .  .", "P1 .  .  .  P2 .  G3" }, true, 60)
		local r = {}
		for _, l in ipairs(g.liens) do L.Poser(g, r, l.id, 1, l.fixe or l.a) end
		local a = game:GetService("HttpService"):JSONEncode(L.Evaluer(g, r).problemes)
		local b2 = game:GetService("HttpService"):JSONEncode(L.Evaluer(g, r).problemes)
		verif(a == b2, "evaluation deterministe")
		local t0 = os.clock()
		for _ = 1, 1000 do L.Evaluer(g, r) end
		local ms = (os.clock() - t0)
		table.insert(res.lignes, string.format("Evaluer 7x7 (%d liens, %d conduits) : %.3f ms par appel", #g.liens, #L.Encoder(g, r), ms))
		verif(ms < 1, "Evaluer < 1 ms sur 7x7")
	end
	return res
end
