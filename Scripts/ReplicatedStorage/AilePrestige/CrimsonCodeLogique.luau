-- CrimsonCodeLogique : runes et regles PARTAGEES de Crimson Code (serveur : generation et controle ; client : dessin, tutoriel).
-- Une rune = une base (dessin original) dans l'un de ses deux sens : id impair = rune droite, id pair = son REFLET (miroir gauche/droite).
-- Coordonnees des traits dans un carre 0..1 (x vers la droite, y vers le bas).
local L = {}

-- l = ligne (x1, y1, x2, y2) ; c = cercle (cx, cy, rayon) ; p = point (cx, cy)
-- toutes les bases sont dissymetriques : leur reflet est un symbole different
L.RUNES = {
	{ nom = "Ansa", t = { { "l", 0.36, 0.12, 0.36, 0.88 }, { "l", 0.36, 0.14, 0.68, 0.36 }, { "l", 0.36, 0.42, 0.68, 0.64 } } },
	{ nom = "Kauna", t = { { "l", 0.34, 0.12, 0.34, 0.88 }, { "l", 0.34, 0.5, 0.72, 0.16 }, { "l", 0.34, 0.5, 0.72, 0.84 } } },
	{ nom = "Thurs", t = { { "l", 0.34, 0.12, 0.34, 0.88 }, { "l", 0.34, 0.28, 0.7, 0.5 }, { "l", 0.7, 0.5, 0.34, 0.72 } } },
	{ nom = "Fulgur", t = { { "l", 0.62, 0.12, 0.36, 0.46 }, { "l", 0.36, 0.46, 0.66, 0.54 }, { "l", 0.66, 0.54, 0.4, 0.88 } } },
	{ nom = "Oculus", t = { { "c", 0.48, 0.56, 0.2 }, { "l", 0.6, 0.38, 0.8, 0.12 }, { "p", 0.48, 0.56 } } },
	{ nom = "Turris", t = { { "l", 0.3, 0.88, 0.3, 0.18 }, { "l", 0.3, 0.18, 0.7, 0.18 }, { "l", 0.7, 0.18, 0.7, 0.46 }, { "c", 0.62, 0.7, 0.12 } } },
	{ nom = "Falx", t = { { "l", 0.26, 0.86, 0.5, 0.14 }, { "l", 0.5, 0.14, 0.78, 0.38 }, { "p", 0.66, 0.66 } } },
	{ nom = "Tridens", t = { { "l", 0.5, 0.88, 0.5, 0.12 }, { "l", 0.5, 0.42, 0.24, 0.16 }, { "l", 0.5, 0.42, 0.8, 0.32 } } },
	{ nom = "Gradus", t = { { "l", 0.18, 0.8, 0.42, 0.8 }, { "l", 0.42, 0.8, 0.42, 0.5 }, { "l", 0.42, 0.5, 0.62, 0.5 }, { "l", 0.62, 0.5, 0.62, 0.2 }, { "l", 0.62, 0.2, 0.84, 0.2 } } },
	{ nom = "Luna", t = { { "c", 0.44, 0.52, 0.24 }, { "p", 0.8, 0.22 } } },
	{ nom = "Ancora", t = { { "l", 0.42, 0.12, 0.42, 0.88 }, { "l", 0.42, 0.88, 0.76, 0.7 }, { "c", 0.64, 0.3, 0.1 } } },
	{ nom = "Crux", t = { { "l", 0.2, 0.2, 0.8, 0.8 }, { "l", 0.5, 0.5, 0.8, 0.2 }, { "l", 0.2, 0.8, 0.36, 0.64 } } },
	{ nom = "Zeta", t = { { "l", 0.22, 0.2, 0.8, 0.2 }, { "l", 0.8, 0.2, 0.28, 0.8 }, { "l", 0.28, 0.8, 0.8, 0.8 }, { "p", 0.22, 0.48 } } },
	{ nom = "Clavis", t = { { "c", 0.34, 0.3, 0.15 }, { "l", 0.45, 0.41, 0.8, 0.82 }, { "l", 0.64, 0.62, 0.78, 0.5 } } },
	{ nom = "Corona", t = { { "l", 0.2, 0.8, 0.2, 0.3 }, { "l", 0.2, 0.3, 0.42, 0.54 }, { "l", 0.42, 0.54, 0.62, 0.24 }, { "l", 0.62, 0.24, 0.82, 0.58 } } },
	{ nom = "Vexillum", t = { { "c", 0.5, 0.66, 0.17 }, { "l", 0.5, 0.49, 0.5, 0.12 }, { "l", 0.5, 0.14, 0.76, 0.26 }, { "l", 0.76, 0.26, 0.5, 0.36 } } },
	{ nom = "Flamma", t = { { "l", 0.3, 0.88, 0.3, 0.42 }, { "l", 0.3, 0.42, 0.54, 0.12 }, { "l", 0.54, 0.12, 0.72, 0.56 }, { "p", 0.72, 0.8 } } },
	{ nom = "Porta", t = { { "l", 0.28, 0.86, 0.28, 0.16 }, { "l", 0.28, 0.16, 0.72, 0.86 }, { "l", 0.72, 0.86, 0.72, 0.44 } } },
}
L.NB = #L.RUNES

function L.Base(id) return (id + 1) // 2 end
function L.EstReflet(id) return id % 2 == 0 end
function L.Jumelle(id) return (id % 2 == 1) and id + 1 or id - 1 end
function L.Id(base, reflet) return base * 2 - (reflet and 0 or 1) end
function L.Nom(id)
	local r = L.RUNES[L.Base(id)]
	return r and (r.nom .. (L.EstReflet(id) and " (reflet)" or "")) or "?"
end

-- traits de la rune (le reflet inverse les x)
function L.Traits(id)
	local r = L.RUNES[L.Base(id)]
	if not r then return {} end
	local m = L.EstReflet(id)
	local out = {}
	for i, t in ipairs(r.t) do
		if t[1] == "l" then
			out[i] = { "l", m and 1 - t[2] or t[2], t[3], m and 1 - t[4] or t[4], t[5] }
		else
			out[i] = { t[1], m and 1 - t[2] or t[2], t[3], t[4] }
		end
	end
	return out
end

-- reponse attendue : les runes ROUGES (les dorees sont deja ecartees), puis l'ordre inverse, puis le reflet
function L.Attendu(rouges, regles)
	local a = {}
	local n = #rouges
	for i = 1, n do a[i] = regles.inverse and rouges[n + 1 - i] or rouges[i] end
	if regles.miroir then for i = 1, n do a[i] = L.Jumelle(a[i]) end end
	return a
end

-- ================= TEXTES DES REGLES =================
function L.Titre(regles)
	local t = {}
	t[#t + 1] = regles.inverse and "ORDRE INVERSE" or "ORDRE NORMAL"
	if regles.miroir then t[#t + 1] = "MIROIR" end
	if regles.ignorer then t[#t + 1] = "LEURRES DORÉS" end
	if regles.melange then t[#t + 1] = (regles.melange == "leger") and "MÉLANGE LÉGER" or "MÉLANGE" end
	return table.concat(t, "  ·  ")
end

-- lignes { titre court, explication } dans l'ordre ou le joueur doit y penser
function L.Explications(regles)
	local l = {}
	if regles.ignorer then l[#l + 1] = { "LEURRES DORÉS", "Les runes qui s'allument en OR sont des pièges : ne retiens que les ROUGES." } end
	if regles.inverse then l[#l + 1] = { "ORDRE INVERSE", "Touche les runes en partant de la DERNIÈRE allumée." }
	else l[#l + 1] = { "ORDRE NORMAL", "Touche les runes rouges dans l'ordre où elles se sont allumées." } end
	if regles.miroir then l[#l + 1] = { "MIROIR", "Pour chaque rune, touche son REFLET : le même symbole retourné gauche-droite." } end
	if regles.melange then l[#l + 1] = { regles.melange == "leger" and "MÉLANGE LÉGER" or "MÉLANGE", "Les plaques changent de place : retiens les SYMBOLES, pas les positions." } end
	return l
end

-- ================= GENERATION D'UNE MANCHE =================
local function melanger(rnd, t)
	for i = #t, 2, -1 do
		local j = rnd:NextInteger(1, i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end
L.Melanger = melanger

-- spec = { n = runes rouges, inverse, miroir, dorees = nombre de leurres, melange = true | "leger" }
function L.GenererManche(taille, spec, rnd)
	local cases = taille * taille
	local bases = {}
	for b = 1, L.NB do bases[b] = b end
	melanger(rnd, bases)
	local runes = {}
	if spec.miroir then
		local paires = cases // 2
		for i = 1, paires do
			runes[#runes + 1] = L.Id(bases[i], false)
			runes[#runes + 1] = L.Id(bases[i], true)
		end
		if #runes < cases then runes[#runes + 1] = L.Id(bases[paires + 1], rnd:NextInteger(0, 1) == 1) end
	else
		for i = 1, cases do runes[i] = L.Id(bases[i], rnd:NextInteger(0, 1) == 1) end
	end
	melanger(rnd, runes)
	local plateau = runes
	local caseDe = {}
	for c, id in ipairs(plateau) do caseDe[id] = c end
	local cand = {}
	for c, id in ipairs(plateau) do
		if not spec.miroir or caseDe[L.Jumelle(id)] then cand[#cand + 1] = c end
	end
	local n = spec.n
	local rougesC, compte = {}, {}
	local distinctes = n <= #cand - 1
	for i = 1, n do
		local choix = {}
		for _, c in ipairs(cand) do
			local ok = c ~= rougesC[i - 1] and (compte[c] or 0) < (distinctes and 1 or 2)
			if ok then choix[#choix + 1] = c end
		end
		if #choix == 0 then for _, c in ipairs(cand) do if c ~= rougesC[i - 1] then choix[#choix + 1] = c end end end
		local c = choix[rnd:NextInteger(1, #choix)]
		rougesC[i] = c
		compte[c] = (compte[c] or 0) + 1
	end
	local montre = {}
	for i, c in ipairs(rougesC) do montre[i] = { c = c, dore = false } end
	local nbD = spec.dorees or 0
	if nbD > 0 then
		local libres = {}
		for c = 1, cases do if not compte[c] then libres[#libres + 1] = c end end
		melanger(rnd, libres)
		for k = 1, math.min(nbD, #libres) do
			local pos
			for essai = 1, 20 do
				pos = rnd:NextInteger(2, #montre + 1)
				local avant, apres = montre[pos - 1], montre[pos]
				if not (avant and avant.dore) and not (apres and apres.dore) then break end
			end
			table.insert(montre, pos, { c = libres[k], dore = true })
		end
	end
	local perm
	if spec.melange then
		perm = {}
		for c = 1, cases do perm[c] = c end
		if spec.melange == "leger" then
			local idx = {}
			for c = 1, cases do idx[c] = c end
			melanger(rnd, idx)
			perm[idx[1]], perm[idx[2]] = idx[2], idx[1]
			perm[idx[3]], perm[idx[4]] = idx[4], idx[3]
		else
			for essai = 1, 30 do
				local p = {}
				for c = 1, cases do p[c] = c end
				melanger(rnd, p)
				local bouge = 0
				for c = 1, cases do if p[c] ~= c then bouge += 1 end end
				perm = p
				if bouge >= math.ceil(cases * 0.8) then break end
			end
		end
	end
	local apres = {}
	for c = 1, cases do apres[perm and perm[c] or c] = plateau[c] end
	local rouges = {}
	for i, c in ipairs(rougesC) do rouges[i] = plateau[c] end
	local regles = { inverse = spec.inverse == true, miroir = spec.miroir == true, ignorer = nbD > 0, melange = spec.melange or false }
	return {
		taille = taille, plateau = plateau, apres = apres, perm = perm, montre = montre,
		rouges = rouges, attendu = L.Attendu(rouges, regles), regles = regles,
	}
end

-- version envoyee au client : le plateau, ce qui s'allume et le melange (tout ce que le joueur VOIT), jamais la reponse
function L.Publique(m)
	return { taille = m.taille, plateau = m.plateau, montre = m.montre, perm = m.perm, regles = m.regles }
end

return L
