-- TestsHyper (Studio uniquement, jamais charge par le jeu) : tests de l'etape 3 (avaries, transitions, quotas,
-- faisabilite, partie serveur, score et etoiles). Usage : require(ce module)(L, S, Gen, A, P) -> { ok, echecs, lignes }
local H = game:GetService("HttpService")

-- Intentions qui menent du reseau r0 au reseau r1 (ordre sur : retraits, baisses de jauge, inversions, poses, hausses)
local function intentions(g, r0, r1)
	local t1, t2, t3, t4, t5 = {}, {}, {}, {}, {}
	for id = 1, #g.liens do
		local a, b = r0[id], r1[id]
		if a and not b then table.insert(t1, { action = "retirer", id = id })
		elseif b and not a then table.insert(t4, { action = "poser", id = id, j = b.j, de = b.de })
		elseif a and b then
			if b.j < a.j then table.insert(t2, { action = "jauge", id = id, j = b.j }) end
			if b.de ~= a.de then table.insert(t3, { action = "inverser", id = id }) end
			if b.j > a.j then table.insert(t5, { action = "jauge", id = id, j = b.j }) end
		end
	end
	local out = {}
	for _, t in ipairs({ t1, t2, t3, t4, t5 }) do for _, x in ipairs(t) do table.insert(out, x) end end
	return out
end

local Tests = {}
Tests.Intentions = intentions

function Tests.Lancer(L, S, Gen, A, P)
	local res = { ok = 0, echecs = {}, lignes = {} }
	local groupe = "?"
	local function verif(c, msg) if c then res.ok += 1 else table.insert(res.echecs, groupe .. " : " .. msg) end end
	local function jouer(p, liste, t)
		for _, it in ipairs(liste) do
			local ok, code = P.Action(p, it, t)
			if not ok then return false, code, it end
		end
		return true
	end
	local LIGNES = { "G4 .  .  .  P2", ".  .  .  .  .", "R3 .  .  .  P1", ".  .  .  .  .", "G3 .  .  .  P1" }
	local function base() return L.DepuisTexte(LIGNES, false, 30) end
	local function idx(n, nom) return L.DepuisNom(n, nom) end

	-- ===== 1. Avaries et transposition =====
	groupe = "avaries"
	do
		local c = base()
		local g = L.Preparer(c)
		local r = {}
		L.Poser(g, r, L.Lien(g, "A1", "E1"), 2); L.Poser(g, r, L.Lien(g, "A5", "A3"), 1)
		L.Poser(g, r, L.Lien(g, "A3", "E3"), 1); L.Poser(g, r, L.Lien(g, "A5", "E5"), 1)
		verif(L.Evaluer(g, r).valide, "reseau de depart valide")
		-- faille
		local cF = A.Appliquer(c, { type = "faille", case = idx(5, "C1") })
		verif(c.cases[idx(5, "C1")] == nil and cF.cases[idx(5, "C1")].t == "F", "faille appliquee, carte d'origine intacte")
		local gF = L.Preparer(cF)
		local rF, coupes = A.Transposer(g, r, gF)
		verif(#coupes == 1 and coupes[1].a == idx(5, "A1") and coupes[1].b == idx(5, "E1"), "faille : le conduit qui la traverse est coupe")
		verif(#L.Encoder(gF, rF) == 3, "faille : les 3 autres conduits sont gardes")
		verif(L.Difference(gF, rF, rF) == 0, "un conduit coupe par l'avarie ne coute aucune modification")
		-- nouveau phare
		local cN = A.Appliquer(c, { type = "nouveau", case = idx(5, "C3"), valeur = 1 })
		local gN = L.Preparer(cN)
		local rN, coupesN = A.Transposer(g, r, gN)
		verif(#coupesN == 1 and L.Lien(gN, "A3", "E3") == nil and L.Lien(gN, "A3", "C3") ~= nil, "nouveau phare : la ligne traversee est coupee, un nouveau lien apparait")
		verif(L.Evaluer(gN, rN).noeuds[idx(5, "C3")].etat == "manque", "nouveau phare a alimenter")
		-- demande accrue
		local cD = A.Appliquer(c, { type = "demande", case = idx(5, "E5"), valeur = 2, avant = 1 })
		local gD = L.Preparer(cD)
		local rD, coupesD = A.Transposer(g, r, gD)
		verif(#coupesD == 0 and #L.Encoder(gD, rD) == 4, "demande : aucun conduit coupe")
		verif(L.Evaluer(gD, rD).noeuds[idx(5, "E5")].etat == "manque", "demande : le phare devient sous-alimente")
		-- generateur affaibli
		local cA = A.Appliquer(c, { type = "affaibli", case = idx(5, "A1"), valeur = 1, avant = 4 })
		verif(L.Evaluer(L.Preparer(cA), (A.Transposer(g, r, L.Preparer(cA)))).noeuds[idx(5, "A1")].etat == "trop", "affaibli : surregime")
		verif(not pcall(A.Appliquer, c, { type = "faille", case = idx(5, "A1") }), "faille sur un element : refusee")
	end

	-- ===== 2. Faisabilite (quota 1 : impossible ; quota 3 : possible) =====
	groupe = "faisabilite"
	local AV = { { type = "demande", case = idx(5, "E5"), valeur = 2, avant = 1 }, { type = "demande", case = idx(5, "E3"), valeur = 2, avant = 1 } }
	local function reseau1(g)
		local r = {}
		L.Poser(g, r, L.Lien(g, "A1", "E1"), 2); L.Poser(g, r, L.Lien(g, "A5", "A3"), 1)
		L.Poser(g, r, L.Lien(g, "A3", "E3"), 1); L.Poser(g, r, L.Lien(g, "A5", "E5"), 1)
		return r
	end
	do
		local def1 = A.DefinitionManuelle(base(), AV, 1)
		local ok, ph = A.Viable(def1, 1, reseau1(def1.phases[1].g))
		verif(not ok and ph == 3, "quota 1 : non viable, echec annonce en phase 3 (" .. tostring(ph) .. ")")
		local def3 = A.DefinitionManuelle(base(), AV, 3)
		verif((A.Viable(def3, 1, reseau1(def3.phases[1].g))), "quota 3 : viable")
		-- partie : l'activation d'un reseau condamne est refusee, sans solution revelee
		local p = P.Nouvelle(def1, 0)
		local okj = jouer(p, intentions(def1.phases[1].g, {}, reseau1(def1.phases[1].g)), 1)
		local okA, code, info = P.Action(p, { action = "activer" }, 2)
		verif(okj and not okA and code == "non_viable" and info == 3, "activation refusee : non_viable (phase 3)")
		verif(p.phase == 1 and p.refus == 1, "la partie reste en phase 1")
	end

	-- ===== 3. Transitions, quotas, victoire, etoiles =====
	groupe = "transitions"
	do
		local def = A.DefinitionManuelle(base(), AV, 3)
		local p = P.Nouvelle(def, 0)
		local ok, code = P.Action(p, { action = "activer" }, 1)
		verif(not ok and code == "invalide", "activer un reseau vide : invalide")
		local g1 = def.phases[1].g
		verif(jouer(p, intentions(g1, {}, reseau1(g1)), 2), "phase 1 : pose libre (pas de quota)")
		verif(P.Modifications(p) == 0, "phase 1 : aucun decompte")
		local okA, codeA, info = P.Action(p, { action = "activer" }, 60)
		verif(okA and codeA == "phase" and p.phase == 2 and info.avarie.type == "demande", "phase 1 activee -> phase 2, avarie annoncee appliquee")
		verif(p.quota == 3 and P.Modifications(p) == 0, "phase 2 : quota 3, compteur a 0")
		local g2 = def.phases[2].g
		local function lien(a, b) return L.Lien(g2, a, b) end
		local o1, _, m1 = P.Action(p, { action = "jauge", id = lien("A5", "E5"), j = 2 }, 61)
		local o2, _, m2 = P.Action(p, { action = "poser", id = lien("A1", "A3"), j = 1 }, 62)
		local o3, _, m3 = P.Action(p, { action = "retirer", id = lien("A5", "A3") }, 63)
		verif(o1 and o2 and o3 and m1 == 1 and m2 == 2 and m3 == 3, "3 modifications acceptees (1, 2, 3)")
		local o4, c4, m4 = P.Action(p, { action = "jauge", id = lien("A3", "E3"), j = 2 }, 64)
		verif(not o4 and c4 == "quota" and m4 == 4, "4e modification refusee : quota")
		local oa, _, ma = P.Action(p, { action = "annuler" }, 65)
		verif(oa and ma == 2, "annuler rend une modification (2)")
		local oz, _, mz = P.Action(p, { action = "recommencer" }, 66)
		verif(oz and mz == 0 and P.Modifications(p) == 0, "recommencer : retour au debut de phase (0)")
		local ou = P.Action(p, { action = "annuler" }, 67)
		verif(ou and P.Modifications(p) == 2, "annuler apres recommencer : on retrouve l'etat precedent")
		P.Action(p, { action = "recommencer" }, 68)
		-- phase 2 : une seule modification suffit
		P.Action(p, { action = "jauge", id = lien("A5", "E5"), j = 2 }, 70)
		local okB, codeB = P.Action(p, { action = "activer" }, 120)
		verif(okB and codeB == "phase" and p.phase == 3 and p.quota == 3 and P.Modifications(p) == 0, "phase 2 activee -> phase 3, quota remis a zero")
		local g3 = def.phases[3].g
		P.Action(p, { action = "poser", id = L.Lien(g3, "A1", "A3"), j = 1 }, 121)
		P.Action(p, { action = "jauge", id = L.Lien(g3, "A3", "E3"), j = 2 }, 122)
		local okC, codeC = P.Action(p, { action = "activer" }, 200)
		verif(okC and codeC == "victoire" and p.fin and p.fin.reussi, "phase 3 activee : victoire")
		local R = P.Resultat(p)
		verif(R.reussi and #R.phases == 3 and R.temps == 200, "resultat : 3 phases, temps serveur")
		local attendu = R.ecartTotal <= 1 and "1,2,3,4,5" or "1,2,3,5"
		verif(table.concat(R.etoiles, ",") == attendu, "etoiles Hyper : " .. table.concat(R.etoiles, ",") .. " (ecart total " .. R.ecartTotal .. ")")
		verif(R.score == R.detail.base + R.detail.materiel + R.detail.temps and R.detail.base == 3000, "score = base + materiel + temps")
		local okX, codeX = P.Action(p, { action = "poser", id = 1 }, 201)
		verif(not okX and codeX == "terminee", "apres la victoire : plus aucune action")
		verif(P.Solution(p) == nil, "solution refusee avant la cloture")
		P.Cloturer(p)
		local sol = P.Solution(p)
		verif(sol and #sol == 3, "solution disponible apres la cloture definitive")
		local pub = H:JSONEncode(P.EtatPublic(p, 201))
		verif(not string.find(pub, "minimum") and not string.find(pub, "plan") and not string.find(pub, "solution"), "etat public : ni minimum, ni plan, ni solution")
	end

	-- ===== 4. Chrono et intentions invalides =====
	groupe = "chrono_et_securite"
	do
		local def = A.DefinitionManuelle(base(), AV, 3)
		local p = P.Nouvelle(def, 1000)
		verif(p.limite == 720, "chrono Hyper : 720 s")
		local tests = {
			{ "x", "action_inconnue" }, { { action = "pirater" }, "action_inconnue" }, { { action = "poser", id = 0 }, "lien_inconnu" },
			{ { action = "poser", id = 1.5 }, "lien_inconnu" }, { { action = "poser", id = "1" }, "lien_inconnu" },
			{ { action = "poser", id = 999 }, "lien_inconnu" }, { { action = "poser", id = 1, j = 3 }, "jauge" },
			{ { action = "poser", id = 1, de = -1 }, "sens" }, { { action = "jauge", id = 1, j = 2 }, "absent" },
			{ { action = "retirer", id = 1 }, "absent" }, { { action = "annuler" }, "rien_a_annuler" },
		}
		for _, tc in ipairs(tests) do
			local ok, code = P.Action(p, tc[1], 1001)
			verif(not ok and code == tc[2], "intention invalide refusee : " .. tc[2] .. " (obtenu " .. tostring(code) .. ")")
		end
		verif(P.Action(p, { action = "poser", id = 1, j = 1 }, 1719), "action acceptee a 719 s")
		verif(P.Maj(p, 1721) and p.fin.raison == "temps" and not p.fin.reussi, "au-dela de 720 s : fin par le temps")
		local ok2, code2 = P.Action(p, { action = "activer" }, 1722)
		verif(not ok2 and code2 == "terminee", "apres le temps : plus aucune action")
		local R = P.Resultat(p)
		verif(not R.reussi and #R.etoiles == 0 and R.score == 0, "temps depasse : ni score, ni etoile, sans penalite")
		local p2 = P.Nouvelle(def, 0)
		verif(P.Abandonner(p2, 10) and #P.Resultat(p2).etoiles == 0, "abandon : aucune etoile")
	end

	-- ===== 5. Difficultes simples (Expert) : etoiles 3 et 4 =====
	groupe = "expert"
	do
		local def = A.Definition("expert", 3)
		local ph = def.phases[1]
		local p = P.Nouvelle(def, 0)
		jouer(p, intentions(ph.g, {}, ph.solution), 10)
		local ok, code = P.Action(p, { action = "activer" }, 100)
		local R = P.Resultat(p)
		verif(ok and code == "victoire" and table.concat(R.etoiles, ",") == "1,2,3,4" and R.detail.materiel == 1500, "Expert optimal : etoiles 1 a 4, materiel 1 500")
		verif(p.quota == nil and p.limite == nil, "Expert : ni quota, ni limite de temps")
		local E = S.Enumerer(ph.g, { plafond = ph.budget, capEnum = 500, collecter = 500 })
		local sub
		for _, s in ipairs(E.solutions) do if s.cout > ph.minimum then sub = s; break end end
		if sub then
			local p2 = P.Nouvelle(def, 0)
			jouer(p2, intentions(ph.g, {}, sub.r), 10)
			P.Action(p2, { action = "activer" }, 100)
			local R2 = P.Resultat(p2)
			local ec = sub.cout - ph.minimum
			verif(R2.reussi and table.concat(R2.etoiles, ",") == "1,2,3" and R2.detail.materiel == math.max(0, 1500 - 250 * ec),
				"Expert non optimal (ecart " .. ec .. ") : etoiles 1 a 3, materiel " .. tostring(R2.detail and R2.detail.materiel))
		end
	end

	-- ===== 6. Verification de secours (JH-3) : jamais de validation sans confirmation, jamais de penalite =====
	groupe = "secours"
	do
		local sauve = { A.PARAMS.limiteNoeuds, A.PARAMS.capViable, A.PARAMS.secours }
		local def, proche, loin, condamne
		for graine = 1, 30 do
			def = A.Generer(graine)
			if def then
				proche, loin, condamne = nil, nil, nil
				local ph = def.phases[1]
				local E = S.Enumerer(ph.g, { plafond = ph.budget, capEnum = 500, collecter = 80 })
				for _, s in ipairs(E.solutions) do
					local ok = A.Viable(def, 1, s.r)
					if ok and A.VersPlan(def, 1, s.r) then proche = proche or s.r
					elseif ok then loin = loin or s.r
					else condamne = condamne or s.r end
				end
				if proche and loin and condamne then break end
			end
		end
		verif(proche and loin and condamne, "carte de test trouvee (reseau proche du plan, viable eloigne, condamne)")
		if proche and loin and condamne then
			local g1 = def.phases[1].g
			local function essai(r, horloge)
				local p = P.Nouvelle(def, 0, horloge)
				for _, it in ipairs(intentions(g1, {}, r)) do P.Action(p, it, 1) end
				local ok, code, info = P.Action(p, { action = "activer" }, 2)
				return p, ok, code, info
			end
			A.PARAMS.limiteNoeuds = 1 -- le controle principal ne peut plus conclure
			local p1, o1, c1 = essai(proche)
			verif(o1 and c1 == "phase" and string.find(p1.journal[1] or "", "secours_plan"), "principal sans conclusion -> secours par le plan : accepte")
			local p2, o2, c2 = essai(loin)
			verif(o2 and c2 == "phase" and string.find(p2.journal[1] or "", "secours_elargi"), "principal sans conclusion -> secours elargi : viable, accepte")
			local p3, o3, c3, i3 = essai(condamne)
			verif(not o3 and c3 == "non_viable" and type(i3) == "number" and p3.refus == 1, "secours elargi : non viable confirme, refuse")
			A.PARAMS.secours = { limiteNoeuds = 1, capViable = 1 } -- le secours elargi ne peut plus conclure non plus
			local fauxTemps = 100
			local p4, o4, c4 = essai(loin, function() fauxTemps += 7; return fauxTemps end)
			verif(not o4 and c4 == "non_confirme" and p4.phase == 1, "faisabilite non confirmee : JAMAIS validee automatiquement")
			verif(p4.refus == 0 and p4.nonConfirmes == 1, "non confirme : aucun refus compte, aucune penalite")
			verif(p4.t0 == 7 and not p4.verification, "duree de la verification non decomptee du chrono (+7 s rendues)")
			verif(P.Action(p4, { action = "recommencer" }, 3), "le joueur peut continuer a jouer apres un non_confirme")
			local p5, o5, c5 = essai(proche)
			verif(o5 and c5 == "phase", "meme sans aucune limite utile, le reseau proche du plan reste confirme")
			local pv = P.Nouvelle(def, 0)
			pv.verification = true
			local ov, cv = P.Action(pv, { action = "poser", id = 1 }, 1)
			verif(not ov and cv == "verification_en_cours", "pendant une verification : actions mises en attente")
			verif(P.Maj(pv, 99999) == nil, "pendant une verification : le chrono ne fait pas perdre")
		end
		A.PARAMS.limiteNoeuds, A.PARAMS.capViable, A.PARAMS.secours = sauve[1], sauve[2], sauve[3]
	end
	return res
end

return Tests
