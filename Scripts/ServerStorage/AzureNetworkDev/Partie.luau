--!optimize 2
-- Partie (SERVEUR uniquement) d'Azure Network : etat d'une partie, SEUL JUGE des resultats. Etape 3 du plan (10/12/2026).
-- Le client n'envoie que des INTENTIONS (poser, jauge, inverser, retirer, annuler, recommencer, activer). Tout est revalide ici :
-- regles (AzureNetworkLogique), quota de modifications (Hyper), viabilite (Avaries), chrono, score, etoiles.
-- Sera branche sur le moteur commun de l'Aile Prestige a l'etape 4 (Demarrer / Entree / Maj / Resultat / Etoiles / Record).
local RS = game:GetService("ReplicatedStorage")
local L = require(RS:WaitForChild("AilePrestige"):WaitForChild("AzureNetworkLogique"))
local A = require(script.Parent:WaitForChild("Avaries"))
local Gen = require(script.Parent:WaitForChild("Generateur"))

local P = {}
-- Bareme PROVISOIRE (reglable apres les simulations et les essais reels ; ira dans AzureNetworkConfig a l'etape 5)
P.BAREME = {
	base = { normal = 1000, avance = 1500, expert = 2200, hyper = 3000 },
	materielMax = 1500, materielPas = 250, -- 1 500 si materiel minimal, -250 par segment d'ecart (minimum 0)
	tempsMax = 1000,                      -- Expert et Hyper seulement
	tRefExpert = 480,                     -- 8 min, ajuste par le facteurTemps de la carte
}
P.HISTORIQUE_MAX = 200
local ACTIONS = { poser = true, jauge = true, inverser = true, retirer = true, annuler = true, recommencer = true, activer = true }

local function entier(v, a, b) return type(v) == "number" and v == v and v == math.floor(v) and v >= a and v <= b end
local function graphe(p) return p.def.phases[p.phase].g end

-- Nouvelle partie a partir d'une definition (A.Definition / A.Generer / A.DefinitionManuelle). t0 = horloge du serveur.
function P.Nouvelle(def, t0)
	return {
		def = def, diff = def.diff, phase = 1, reseau = {}, debut = {}, historique = {}, t0 = t0,
		limite = (def.diff == "hyper") and (def.limite or A.PARAMS.limite) or nil,
		quota = nil,            -- pas de quota en phase 1
		resultats = {}, fin = nil, cloture = false, refus = 0, journal = {},
	}
end

function P.Modifications(p)
	if not p.quota then return 0 end
	return (L.Difference(graphe(p), p.debut, p.reseau))
end

-- Chrono (Hyper) : la partie s'arrete d'elle-meme a la limite
function P.Maj(p, t)
	if not p.fin and p.limite and t - p.t0 > p.limite then
		p.fin = { reussi = false, raison = "temps", t = p.t0 + p.limite }
	end
	return p.fin
end

function P.Abandonner(p, t)
	if p.fin then return false end
	p.fin = { reussi = false, raison = "abandon", t = t }
	return true
end

-- Activation : reseau valide, puis (Hyper, phases 1 et 2) suite gagnante encore possible ; sinon refus SANS reveler la solution.
function P.Activer(p, t)
	local g = graphe(p)
	local E = L.Evaluer(g, p.reseau)
	if not E.valide then p.refus += 1; return false, "invalide", E.problemes end
	local nPh = #p.def.phases
	if p.phase < nPh then
		local ok, phaseEchec, certain = A.Viable(p.def, p.phase, p.reseau)
		if not ok and certain then p.refus += 1; return false, "non_viable", phaseEchec end
		if not ok then table.insert(p.journal, "viabilite incertaine en phase " .. p.phase .. " : activation acceptee") end
	end
	local ph = p.def.phases[p.phase]
	table.insert(p.resultats, { phase = p.phase, cout = E.cout, minimum = ph.minimum, ecart = E.cout - ph.minimum, t = t - p.t0,
		reseau = L.Copier(p.reseau) })
	if p.phase == nPh then
		p.fin = { reussi = true, raison = "victoire", t = t }
		return true, "victoire"
	end
	-- transition : avarie annoncee, conduits devenus impossibles coupes (sans cout), quota remis a zero
	local suivant = p.phase + 1
	local r2, coupes = A.Transposer(g, p.reseau, p.def.phases[suivant].g)
	p.phase = suivant
	p.reseau = r2
	p.debut = L.Copier(r2)
	p.historique = {}
	p.quota = p.def.quota
	return true, "phase", { phase = suivant, avarie = p.def.avaries[suivant - 1], coupes = coupes }
end

-- Intention du client. Renvoie ok, code, info. Aucune intention n'est crue sur parole.
function P.Action(p, it, t)
	if type(it) ~= "table" or not ACTIONS[it.action] then return false, "action_inconnue" end
	if P.Maj(p, t) or p.fin then return false, "terminee" end
	if it.action == "activer" then return P.Activer(p, t) end
	if it.action == "annuler" then
		local prec = table.remove(p.historique)
		if not prec then return false, "rien_a_annuler" end
		p.reseau = prec
		return true, nil, P.Modifications(p)
	end
	if it.action == "recommencer" then
		table.insert(p.historique, p.reseau)
		p.reseau = L.Copier(p.debut)
		return true, nil, 0
	end
	local g = graphe(p)
	if not entier(it.id, 1, #g.liens) then return false, "lien_inconnu" end
	local copie = L.Copier(p.reseau)
	local ok, code
	if it.action == "poser" then
		local j = it.j or 1
		if not entier(j, 1, 2) then return false, "jauge" end
		if it.de ~= nil and not entier(it.de, 1, g.n * g.n) then return false, "sens" end
		if it.de ~= nil and not L.SourcePermise(g.liens[it.id], it.de) and not g.liens[it.id].fixe then return false, "sens" end
		ok, code = L.Poser(g, copie, it.id, j, it.de)
	elseif it.action == "jauge" then
		if not entier(it.j, 1, 2) then return false, "jauge" end
		ok, code = L.Jauge(g, copie, it.id, it.j)
	elseif it.action == "inverser" then
		ok, code = L.Inverser(g, copie, it.id)
	else
		ok, code = L.Retirer(g, copie, it.id)
	end
	if not ok then return false, code end
	if p.quota then
		local m = L.Difference(g, p.debut, copie)
		if m > p.quota then return false, "quota", m end
	end
	table.insert(p.historique, p.reseau)
	if #p.historique > P.HISTORIQUE_MAX then table.remove(p.historique, 1) end
	p.reseau = copie
	return true, nil, P.Modifications(p)
end

-- Resultat calcule par le serveur : score detaille et etoiles. Les montants (Credits, XP) sont verses UNE SEULE FOIS par
-- le moteur commun de l'Aile (etape 4) a partir de cette liste d'etoiles.
function P.Resultat(p)
	local f = p.fin
	local res = { diff = p.diff, code = p.def.code, reussi = (f and f.reussi) or false, raison = f and f.raison or "en_cours",
		phases = {}, etoiles = {}, score = 0 }
	local ecart = 0
	for _, r in ipairs(p.resultats) do
		ecart += r.ecart
		table.insert(res.phases, { phase = r.phase, cout = r.cout, minimum = r.minimum, ecart = r.ecart, t = r.t })
	end
	res.ecartTotal = ecart
	res.temps = f and (f.t - p.t0) or nil
	if res.reussi then
		local B = P.BAREME
		local fac = p.def.facteurTemps or 1
		local base = B.base[p.diff]
		local mat = math.max(0, B.materielMax - B.materielPas * ecart)
		local tps = 0
		if p.diff == "expert" then tps = math.floor(B.tempsMax * math.max(0, 1 - res.temps / (B.tRefExpert * fac)))
		elseif p.diff == "hyper" then tps = math.floor(B.tempsMax * math.max(0, 1 - res.temps / (p.limite * fac))) end
		res.detail = { base = base, materiel = mat, temps = tps }
		res.score = base + mat + tps
		local e = {
			true,                                                   -- 1 : reseau retabli (Normal ou plus)
			p.diff ~= "normal",                                     -- 2 : Avance ou plus
			p.diff == "expert" or p.diff == "hyper",                -- 3 : Expert ou Hyper
			(p.diff == "expert" and ecart == 0) or (p.diff == "hyper" and ecart <= 1), -- 4 : materiel minimal
			p.diff == "hyper",                                      -- 5 : les 3 phases Hyper dans le temps
		}
		for k = 1, 5 do if e[k] then table.insert(res.etoiles, k) end end
	end
	return res
end

-- Cloture definitive (apres enregistrement du score, des etoiles et du record par le moteur). Plus rien n'est accepte.
function P.Cloturer(p)
	if not p.fin then return false end
	p.cloture = true
	return true
end
-- Reseau optimal (plan Hyper ou solution) : SEULEMENT apres la cloture definitive (decision D-46).
function P.Solution(p)
	if not p.cloture then return nil, "partie_non_close" end
	local out = {}
	for k, ph in ipairs(p.def.phases) do
		local r = (p.def.plan and p.def.plan[k]) or ph.solution
		out[k] = r and L.Encoder(ph.g, r) or nil
	end
	return out
end

-- Etat PUBLIC envoye au client : carte publique, reseau, quota, budget, chrono, bulletin d'avaries.
-- Ne contient jamais le minimum, le plan ni la solution.
function P.EtatPublic(p, t)
	local ph = p.def.phases[p.phase]
	return {
		phase = p.phase, phases = #p.def.phases, carte = Gen.Publique(ph.carte), reseau = L.Encoder(ph.g, p.reseau),
		modifications = P.Modifications(p), quota = p.quota, budget = ph.budget,
		restant = p.limite and math.max(0, p.limite - (t - p.t0)) or nil,
		bulletin = A.Bulletin(p.def), fin = p.fin and { reussi = p.fin.reussi, raison = p.fin.raison } or nil,
	}
end

return P
