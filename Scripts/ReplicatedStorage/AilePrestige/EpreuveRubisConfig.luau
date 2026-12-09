-- EpreuveRubisConfig : reglages PARTAGES de l'epreuve finale du Salon Rubis (le Coeur de Rubis).
-- Lu par le serveur (deroulement, vies, recompenses) et par le client (interface, briefing).
local C = {}

C.ID = "EpreuveRubis"           -- sauvegarde : AilePrestige.Rubis.EpreuveRubis
C.SALON = "Rubis"
C.ATTRIBUT_BORNE = "EPREUVE_RUBIS"
C.JEU_STATS = "epreuverubis"
C.TITRE = "LE CŒUR DE RUBIS"
C.SOUS_TITRE = "Épreuve finale  ·  Salon Rubis  ·  Solo"
C.ETOILES_REQUISES = 15

-- deroulement (secondes)
C.VIES = 3
C.INTRO = 9                -- ecran d'introduction avant la phase 1
C.TRANSITION = 7           -- entre deux phases (le chronometre general est arrete)
C.FINALE_VICTOIRE = 11
C.FINALE_DEFAITE = 9

C.PHASES = {
	{ id = "pulse", nom = "RUBY PULSE", talent = "RÉFLEXES",
		regle = "Frappe les impulsions au bon moment, doubles comprises. Ne touche jamais les impulsions noires.",
		vie = "Toutes les 8 fautes (impulsion manquée, impulsion noire touchée, maintien relâché) : une vie perdue." },
	{ id = "prism", nom = "RUBY PRISM", talent = "LOGIQUE",
		regle = "Deux énigmes de rayons de niveau Expert : miroirs, prismes, filtres et obsidienne.",
		vie = "2 min 30 par énigme. Temps écoulé : une vie perdue et une nouvelle énigme." },
	{ id = "code", nom = "CRIMSON CODE", talent = "MÉMOIRE",
		regle = "Quatre manches de runes : ordre inverse, miroir, leurres dorés et mélanges combinés.",
		vie = "Une manche perdue (2 erreurs ou temps écoulé) : une vie perdue." },
}

-- phase 1 : Ruby Pulse (partition generee par le module Ruby Pulse, sur la base de sa difficulte Expert)
C.PULSE = { base = 3, duree = 55, leurre = 0.6, noire = { 0.18, 0.28 }, fautesParVie = 8 }
-- phase 2 : Ruby Prism (enigmes de la reserve Expert du module Ruby Prism)
C.PRISM = { diff = 3, enigmes = 2, limiteEnigme = 150 }
-- phase 3 : Crimson Code (manches generees par le module Crimson Code)
C.CODE = {
	id = "epreuve", nom = "ÉPREUVE", taille = 4, erreursManche = 2, allume = 0.58, pause = 0.24, acceleration = 0.02,
	limiteBase = 5, limiteParRune = 1.3, bonusMiroir = 3, mult = 3,
	manches = {
		{ n = 7, inverse = true, melange = true },
		{ n = 7, dorees = 3, melange = true },
		{ n = 6, miroir = true, melange = true },
		{ n = 8, inverse = true, dorees = 3 },
	},
}

-- premiere reussite : recompenses uniques (plafond economique du casino : 10 000 credits par operation)
C.RECOMPENSE = { credits = 10000, xp = 3000, titre = "Maître Rubis", objet = "aura_rubis" }

-- une seule "difficulte" pour l'ecran commun des jeux de l'Aile
C.DIFFICULTES = {
	{ id = "epreuve", nom = "L'ÉPREUVE", texte = "Pulse, Prism puis Code  ·  3 vies partagées", couleur = Color3.fromRGB(255, 70, 100) },
}
C.ETOILES = {}
function C.EtoilesRemplies() return {} end

-- temps : 4:12,3
function C.Temps(s)
	s = math.max(0, s or 0)
	local m = math.floor(s / 60)
	local r = s - m * 60
	return (string.format("%d:%04.1f", m, r):gsub("%.", ","))
end
-- le classement mondial garde le plus grand nombre : on y range (10 000 000 - temps en centiemes)
function C.ValeurClassement(temps) return 10000000 - math.floor((temps or 0) * 100 + 0.5) end
function C.TempsClassement(v) return (10000000 - (tonumber(v) or 10000000)) / 100 end

function C.InfoCarte() return "3 phases   ·   3 vies   ·   chronomètre général" end
function C.TexteRecord(r)
	if not r or not r.temps then return nil end
	return C.Temps(r.temps), (r.vies or 0) .. " vie" .. ((r.vies or 0) > 1 and "s" or "") .. " restante" .. ((r.vies or 0) > 1 and "s" or "")
end
function C.LignePrincipale(res)
	if res.victoire then return "TEMPS FINAL", C.Temps(res.temps) end
	return "PHASE ATTEINTE", tostring(res.phase or 1) .. " / 3"
end
function C.LignesResultats(res)
	return {
		{ "RÉSULTAT", res.victoire and "CŒUR DE RUBIS MAÎTRISÉ" or "ÉPREUVE ÉCHOUÉE" },
		{ "PHASES RÉUSSIES", (res.phasesReussies or 0) .. " / 3" },
		{ "VIES RESTANTES", (res.vies or 0) .. " / " .. C.VIES },
		{ "PULSE  ·  PRISM  ·  CODE", (res.fautesPulse or 0) .. " fautes  ·  " .. (res.enigmes or 0) .. " énigmes  ·  " .. (res.manches or 0) .. " manches" },
		{ "CHRONOMÈTRE", C.Temps(res.temps or 0) },
	}
end

C.LIBELLE_CARTES = "ÉPREUVE FINALE"
-- bilan personnel du menu (lu sur le profil et les attributs poses par le serveur pour CE joueur)
function C.BilanMenu(player, profil)
	local r = profil and profil.records and profil.records.epreuve
	local v = player:GetAttribute("RubisVictoires") or 0
	local maitre = player:GetAttribute("RubisMaitre") == true
	return {
		{ "MEILLEUR TEMPS", (r and r.temps) and C.Temps(r.temps) or "—", r ~= nil },
		{ "VIES À L'ARRIVÉE (RECORD)", (r and r.vies) and (r.vies .. " / " .. C.VIES) or "—" },
		{ "VICTOIRES", tostring(v) },
		{ "STATUT", maitre and "MAÎTRE RUBIS" or "À CONQUÉRIR", maitre },
	}
end

-- panneau du menu (a la place des etoiles) : regles et recompenses
C.MENU = {
	{ "3 PHASES ENCHAÎNÉES", "Ruby Pulse, Ruby Prism puis Crimson Code, sans retour au menu." },
	{ "3 VIES PARTAGÉES", "Une vie perdue dans une phase est perdue pour toute l'épreuve." },
	{ "ÉCHEC OU ABANDON", "L'épreuve recommence entièrement depuis la phase 1." },
	{ "PREMIÈRE RÉUSSITE", "Titre « Maître Rubis », Aura de Rubis, 10 000 crédits et 3 000 XP." },
	{ "ENSUITE", "Rejoue pour battre ton meilleur temps et grimper au classement mondial." },
}

return C
