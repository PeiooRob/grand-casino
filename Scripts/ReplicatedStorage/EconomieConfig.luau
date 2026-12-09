-- EconomieConfig : PARAMETRES ECONOMIQUES CENTRAUX du GRAND CASINO (Economie V2, installee le 01/12/2026).
-- Lu par le serveur ET par l'interface. CasinoConfig reprend ces valeurs (C.CREDITS_DEPART, C.LIMITES, C.ARCADE.categories,
-- C.ARCADE.XP_PAR_CREDIT, C.ARCADE.DEFI.multiplicateur, C.EVENEMENTS.HEURE_NEON) : il n'existe donc qu'UNE valeur par parametre.
-- Statuts : "actif" = installe et utilise ; "provisoire" = actif mais a revoir ; "propose" = documente, NON active.
-- Principes : aucune mise, aucun hasard dans les gains, aucun achat de Credits contre des Robux, aucun avantage paye,
-- Credits exclusivement virtuels et non convertibles. Tout est decide par le serveur.
local E = {}
E.VERSION = 2

-- ===== 1. Credits de depart (actif) =====
-- verses UNE seule fois : ils font partie du profil par defaut cree par Profils (jamais pour un profil existant)
E.CREDITS_DEPART = 1000

-- ===== 2. Gains par partie (actif, provisoire) =====
-- recompense = min + (max - min) x performance (0 a 1) ; performance nulle, partie invalide ou abandon = 0
E.GAINS_PARTIE = {
	arcade = { min = 100, max = 750 },
	memoire = { min = 100, max = 500 },
	cartes = { min = 100, max = 600 },
	quiz = { min = 100, max = 400 },
	defi = { min = 60, max = 600 },   -- Neon District (JeuxDefis) : 300 x performance x difficulte x serie, borne a ce maximum
}
E.DEFI_MULTIPLICATEUR = 2          -- mode Defi reussi : la recompense normale et le maximum de categorie sont doubles
E.XP_PAR_CREDIT = 0.2              -- XP des jeux d'arcade (JeuxDefis : DEFIS.XP_PAR_CREDIT = 0.4)

-- regles de validite communes (actif)
E.PARTIES = {
	ABANDON_RECOMPENSE = 0,          -- une partie interrompue par le joueur ne rapporte rien (arcade, defis, cartes)
	CARTES_SOLO_VICTOIRE_SEULEMENT = true,  -- Huit americain / Rami contre l'ordinateur : seules les victoires paient
	CARTES_MULTI_DUREE_MIN = 30,     -- secondes : partie plus courte = aucune recompense
	CARTES_MULTI_COUPS_MIN = 3,      -- coups joues soi-meme (hors coups automatiques) : sinon aucune recompense
	CARTES_MULTI_SEUL = 0.5,         -- moitie de la recompense sans deuxieme vrai joueur au depart
}

-- ===== 3. Rendement decroissant des gains repetables (actif ; plafond de securite PROVISOIRE) =====
-- Fenetre glissante de 60 min enregistree dans le PROFIL (d.Rendement) : reconnexion et changement de serveur sans effet.
-- Calcul par tranches MARGINALES sur le brut eligible des 60 dernieres minutes, puis plafond de securite (prioritaire).
-- Avec le plafond provisoire de 9 000, le verse atteint 9 000 pour 14 000 de brut : la fin de la tranche 25 %
-- (14 000 a 15 000) et toute la tranche 10 % (au-dela de 15 000) sont donc INACCESSIBLES tant que ce plafond reste en place.
E.RENDEMENT = {
	ACTIF = true,
	FENETRE = 3600,                  -- secondes (60 min glissantes)
	PRECISION = 60,                  -- les gains sont regroupes par minute (une entree expire 60 min apres sa minute)
	TRANCHES = {
		{ de = 0, a = 6000, taux = 1 },
		{ de = 6000, a = 10000, taux = 0.5 },
		{ de = 10000, a = 15000, taux = 0.25 },
		{ de = 15000, a = math.huge, taux = 0.10 },
	},
	PLAFOND_SECURITE = 9000,         -- verse maximum sur 60 min glissantes (PROVISOIRE)
	XP_PROPORTIONNELLE = true,       -- l'XP d'une recompense repetable suit le meme taux que les Credits
	ENTREES_MAX = 70,                -- taille maximale de la fenetre sauvegardee (securite)
}

-- verse cumule pour un brut cumule (tranches marginales, SANS le plafond de securite)
function E.VerseCumule(brut)
	brut = math.max(0, tonumber(brut) or 0)
	local total = 0
	for _, t in ipairs(E.RENDEMENT.TRANCHES) do
		if brut <= t.de then break end
		total += (math.min(brut, t.a) - t.de) * t.taux
	end
	return total
end
-- taux marginal applique au prochain credit brut
function E.TauxMarginal(brut)
	brut = math.max(0, tonumber(brut) or 0)
	for _, t in ipairs(E.RENDEMENT.TRANCHES) do
		if brut < t.a then return t.taux end
	end
	return 0
end
-- verse pour un nouveau gain brut g, la fenetre contenant deja brut B et verse V
function E.CalculerVersement(B, V, g)
	B, V, g = math.max(0, B or 0), math.max(0, V or 0), math.max(0, g or 0)
	local theorique = math.floor(E.VerseCumule(B + g) - E.VerseCumule(B) + 0.5)
	local verse = math.max(0, math.min(theorique, E.RENDEMENT.PLAFOND_SECURITE - V))
	return verse, theorique
end

-- ===== 4. Sources de revenus (actif) =====
E.SOURCES = {
	-- soumises au rendement decroissant : toute recompense dont la raison commence par "arcade:" (Recompenses.Donner)
	REPETABLES = { "Jeux d'arcade", "Jeux de cartes (solo et multijoueur)", "Defis du Neon District", "Memoire", "Quiz",
		"Activites repetables du jardin (lanternes, labyrinthe)", "Futurs jeux multijoueurs repetables" },
	PREFIXE_REPETABLE = "arcade:",
	-- distinctes (versement direct par Portefeuille.Gagner, hors rendement, toujours verifiees par le serveur)
	DISTINCTES = { "Missions quotidiennes et coffre du jour", "Missions hebdomadaires", "Succes uniques", "Calendrier de connexion",
		"Etoiles de l'Aile Prestige", "Epreuves finales des salons", "Tournoi de la semaine", "Defi communautaire",
		"Coffres quotidiens des zones (Vault, Lounge)" },
}

-- ===== 5. Coffres quotidiens des zones (actif, hors rendement) =====
-- marques "ouverts" SEULEMENT apres un versement reussi ; un par jour (minuit heure de Paris)
E.COFFRES = {
	vault = { credits = 300, xp = 120, niveau = 25, nom = "Coffre secret (Vault)" },
	lounge = { credits = 600, xp = 200, niveau = 50, nom = "Coffre doré (VIP Lounge)" },
}

-- ===== 6. Evenements (actif) =====
-- Heure neon : +25 % sur les jeux du Neon District (JeuxDefis), applique APRES le maximum de categorie (il a donc
-- toujours un effet) et AVANT le rendement decroissant et le plafond de securite (qu'il respecte).
E.HEURE_NEON = { debut = 20, fin = 21, mult = 1.25 }
E.BONUS_MAX = 1.25                  -- aucun bonus de Credits ne peut depasser ce multiplicateur

-- ===== 7. Limites et securite (actif) =====
E.LIMITES = {
	GAIN_MAX_PAR_OPERATION = 10000,  -- aucun versement isole ne depasse cette valeur (les epreuves des salons l'atteignent)
	SOLDE_MAX = 1000000000,
}
E.SECURITE = {
	XP_MAX_PAR_APPEL = 100000,
	-- operations qui n'augmentent PAS la fortune cumulee (remboursement, restauration administrative, test)
	TYPES_HORS_FORTUNE = { Test = true, Remboursement = true, Restauration = true, Admin = true },
	ETAT_RENDEMENT_INTERVALLE = 0.5,  -- secondes minimum entre deux demandes d'etat du rendement par le client
}

-- ===== 8. Compteurs economiques et classements (actif) =====
-- Credits = solde actuel ; FortuneCumulee = Credits reellement gagnes (hors types ci-dessus, jamais diminuee par un achat
-- ou un Rebirth) ; TotalDepense = Credits depenses depuis CompteursDepuis (compteur ajoute le 01/12/2026, non reconstitue
-- pour les profils existants) ; Prestige ; collection (score du classement).
E.COMPTEURS = { solde = "Credits", fortune = "FortuneCumulee", depenses = "TotalDepense", depuis = "CompteursDepuis", prestiges = "Prestige" }

-- ===== 9. Objectifs d'equilibrage (references, PAS des recompenses) =====
E.OBJECTIFS_HORAIRES = {   -- gains repetables par heure
	{ profil = "Debutant", min = 2000, max = 3000 }, { profil = "Occasionnel", min = 3000, max = 4000 },
	{ profil = "Regulier", min = 4000, max = 5000 }, { profil = "Experimente", min = 5000, max = 6500 },
	{ profil = "Expert", min = 6500, max = 8000 }, { profil = "Plafond de securite", min = 9000, max = 9000 },
}
E.OBJECTIFS_CUMULES = {    -- joueur regulier, credits de depart inclus, avant depenses et Rebirth
	{ heures = 0, credits = 1000 }, { heures = 1, credits = 5000 }, { heures = 5, credits = 25000 }, { heures = 10, credits = 55000 },
	{ heures = 25, credits = 150000 }, { heures = 50, credits = 325000 }, { heures = 100, credits = 700000 },
	{ heures = 200, credits = 1500000 }, { heures = 500, credits = 4000000 },
}

-- ===== 10. Recompenses uniques (actif) : SOURCES UNIQUES des valeurs (non recopiees ici) =====
E.UNIQUES = {
	SalonRubis = "ReplicatedStorage.AilePrestige : RubyPulseConfig, RubyPrismConfig, CrimsonCodeConfig (ETOILES 400/800/1500/2500/4000), EpreuveRubisConfig (10 000) = 37 600",
	SalonSaphir = "ReplicatedStorage.AilePrestige : SapphireTacticsConfig, AzureNetworkConfig, SapphireControlConfig (ETOILES 500/1000/1800/3000/4800), EpreuveSaphirConfig (10 000) = 43 300",
	Succes = "CasinoConfig.MISSIONS.SUCCES_PALIERS + SUCCES_PREMIERE_VICTOIRE (total 14 200)",
	Missions = "CasinoConfig.MISSIONS (quotidiennes, difficiles, coffre du jour, hebdomadaires)",
	Calendrier = "CasinoConfig.CALENDRIER_V2 (cycle de 7 jours)",
	Evenements = "CasinoConfig.EVENEMENTS (defi communautaire, tournoi de la semaine)",
}

-- ===== 11. Raretes et fourchettes de prix des futurs articles (cadre, PROPOSE : aucun article cree) =====
E.RARETES = {
	{ id = "commun", nom = "Commun", min = 1000, max = 5000 },
	{ id = "peu_commun", nom = "Peu commun", min = 5000, max = 15000 },
	{ id = "rare", nom = "Rare", min = 15000, max = 50000 },
	{ id = "epique", nom = "Épique", min = 50000, max = 150000 },
	{ id = "legendaire", nom = "Légendaire", min = 150000, max = 500000 },
	{ id = "mythique", nom = "Mythique", min = 500000, max = 1500000 },
	{ id = "divin", nom = "Divin", min = 1500000, max = 5000000 },
	{ id = "imperial", nom = "Impérial", min = 5000000, max = 10000000 },
}
-- rarete de reference d'un prix (aide a la conception des futurs articles)
function E.RaretePourPrix(prix)
	prix = tonumber(prix) or 0
	for i = #E.RARETES, 1, -1 do
		if prix >= E.RARETES[i].min then return E.RARETES[i] end
	end
	return nil
end
E.BOUTIQUE_CIBLE = {
	ARTICLES_MIN = 150, ARTICLES_MAX = 250,
	CATEGORIES = { "Vêtements", "Costumes", "Accessoires", "Montres", "Couronnes", "Auras", "Traînées lumineuses", "Animations",
		"Effets d'apparition", "Compagnons", "Titres", "Décorations de propriétés", "Collections exclusives" },
	OBTENTION = { "achat", "defi", "tournoi", "epreuve", "progression" },   -- certains articles ne s'achetent pas
	NOTE = "Les prix actuels de CasinoConfig.BOUTIQUE ne sont pas modifies.",
}

-- ===== 12. Biens immobiliers futurs (PROPOSE, non construits) =====
E.IMMOBILIER = {
	ACTIF = false,
	BIENS = {
		{ id = "chambre", nom = "Chambre personnelle", min = 15000, max = 30000 },
		{ id = "appartement", nom = "Appartement", min = 30000, max = 100000 },
		{ id = "appartement_luxe", nom = "Appartement de luxe", min = 100000, max = 250000 },
		{ id = "suite_presidentielle", nom = "Suite présidentielle", min = 250000, max = 500000 },
		{ id = "penthouse", nom = "Penthouse", min = 500000, max = 1500000 },
		{ id = "propriete_imperiale", nom = "Propriété impériale", min = 1500000, max = 5000000 },
	},
	NOTE = "Personnalisables (meubles, decorations, trophees, collections). Les articles Espace de CasinoConfig.BOUTIQUE restent indisponibles.",
}

-- ===== 13. Prestige V2 (PROPOSE, NON active : le Rebirth actuel garde 25 % des Credits, voir CasinoConfig.PRESTIGE) =====
E.PRESTIGE_V2 = {
	ACTIF = false,
	PALIERS = {
		{ niveau = 50, cout = 250000 }, { niveau = 75, cout = 750000 }, { niveau = 100, cout = 1500000 },
		{ niveau = 100, cout = 2000000 }, { niveau = 100, cout = 3000000 }, { niveau = 100, cout = 4000000 },
		{ niveau = 100, cout = 5000000 }, { niveau = 100, cout = 6500000 }, { niveau = 100, cout = 8000000 },
		{ niveau = 100, cout = 10000000 },
	},
	CONSERVE = { "solde restant apres paiement", "objets", "etoiles", "titres", "records", "acces permanents" },
	REMIS_A_ZERO = { "niveau", "XP" },
	COSMETIQUES = "une recompense cosmetique distincte par Prestige (a definir)",
}

return E
